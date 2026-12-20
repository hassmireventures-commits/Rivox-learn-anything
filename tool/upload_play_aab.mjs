#!/usr/bin/env node
/**
 * Zero-dependency Google Play Developer API uploader for Rivox and Pretwa.
 *
 * Usage:
 *   node tool/upload_play_aab.mjs \
 *     --aab build/app/outputs/bundle/release/app-release.aab \
 *     --package com.aiquiz.ai_quiz_app \
 *     --track production \
 *     --status draft \
 *     --release-name "37 (1.5.0)" \
 *     --notes-file docs/RELEASE_NOTES_1.5.0.md \
 *     --key tool/.play_service_account.json
 *
 * Flags:
 *   --aab <path>          Signed Android App Bundle (.aab) to upload (required)
 *   --package <id>        Play package name (default: com.aiquiz.ai_quiz_app)
 *   --track <name>        internal | alpha | beta | production (default: internal)
 *   --status <status>     draft | completed | inProgress | halted (default: draft)
 *   --release-name <str>  Optional release name (max 50 chars)
 *   --notes <text>        Optional release notes text (en-GB)
 *   --notes-file <path>   Optional plain text or markdown file containing release notes
 *   --lang <code>         Release notes BCP-47 language tag (default: en-GB)
 *   --fraction <0..1>     Staged rollout userFraction when --status inProgress
 *   --key <path>          Service-account JSON key (default: PLAY_SERVICE_ACCOUNT_KEY env or tool/.play_service_account.json)
 *   --access-token <tok>  Pre-minted OAuth2 access token (e.g. from Workload Identity Federation in CI; or PLAY_ACCESS_TOKEN env)
 *   --dry-run             Verify OAuth token and edit creation without uploading or committing
 */

import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';

const API_BASE = 'https://androidpublisher.googleapis.com/androidpublisher/v3';
const UPLOAD_BASE = 'https://androidpublisher.googleapis.com/upload/androidpublisher/v3';
const SCOPE = 'https://www.googleapis.com/auth/androidpublisher';

function parseArgs(argv) {
  const out = {};
  for (let i = 0; i < argv.length; i++) {
    const arg = argv[i];
    if (!arg.startsWith('--')) continue;
    const key = arg.slice(2);
    if (key === 'dry-run') {
      out.dryRun = true;
      continue;
    }
    const next = argv[i + 1];
    if (next === undefined || next.startsWith('--')) {
      throw new Error(`Missing value for --${key}`);
    }
    out[key] = next;
    i++;
  }
  return out;
}

function base64Url(input) {
  return Buffer.from(input)
    .toString('base64')
    .replace(/=+$/g, '')
    .replace(/\+/g, '-')
    .replace(/\//g, '_');
}

async function getAccessToken(serviceAccount) {
  const now = Math.floor(Date.now() / 1000);
  const header = base64Url(JSON.stringify({ alg: 'RS256', typ: 'JWT' }));
  const claim = base64Url(
    JSON.stringify({
      iss: serviceAccount.client_email,
      scope: SCOPE,
      aud: serviceAccount.token_uri || 'https://oauth2.googleapis.com/token',
      iat: now,
      exp: now + 3600,
    }),
  );
  const unsigned = `${header}.${claim}`;
  const signer = crypto.createSign('RSA-SHA256');
  signer.update(unsigned);
  signer.end();
  const signature = base64Url(signer.sign(serviceAccount.private_key));
  const assertion = `${unsigned}.${signature}`;

  const tokenUrl = serviceAccount.token_uri || 'https://oauth2.googleapis.com/token';
  const res = await fetch(tokenUrl, {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion,
    }),
  });
  const data = await res.json();
  if (!res.ok || !data.access_token) {
    throw new Error(`OAuth token exchange failed (${res.status}): ${JSON.stringify(data)}`);
  }
  return data.access_token;
}

async function apiJson(url, token, options = {}) {
  const res = await fetch(url, {
    ...options,
    headers: {
      Authorization: `Bearer ${token}`,
      'Content-Type': 'application/json',
      ...(options.headers || {}),
    },
  });
  const text = await res.text();
  let json = {};
  try {
    json = text ? JSON.parse(text) : {};
  } catch {
    json = { raw: text };
  }
  if (!res.ok) {
    throw new Error(`API ${options.method || 'GET'} ${url} failed (${res.status}): ${JSON.stringify(json)}`);
  }
  return json;
}

async function uploadAab(packageName, editId, aabPath, token) {
  const stat = fs.statSync(aabPath);
  const initUrl = `${UPLOAD_BASE}/applications/${packageName}/edits/${editId}/bundles?uploadType=resumable`;
  const initRes = await fetch(initUrl, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${token}`,
      'X-Upload-Content-Type': 'application/octet-stream',
      'X-Upload-Content-Length': String(stat.size),
    },
  });
  if (!initRes.ok) {
    const errText = await initRes.text();
    throw new Error(`Resumable upload init failed (${initRes.status}): ${errText}`);
  }
  const uploadUrl = initRes.headers.get('location');
  if (!uploadUrl) {
    throw new Error('Resumable upload response missing Location header.');
  }

  console.log(`Uploading ${path.basename(aabPath)} (${(stat.size / (1024 * 1024)).toFixed(1)} MB)...`);
  const body = fs.readFileSync(aabPath);
  const putRes = await fetch(uploadUrl, {
    method: 'PUT',
    headers: {
      'Content-Type': 'application/octet-stream',
      'Content-Length': String(stat.size),
    },
    body,
  });
  const text = await putRes.text();
  if (!putRes.ok) {
    throw new Error(`AAB upload failed (${putRes.status}): ${text}`);
  }
  return JSON.parse(text);
}

function readNotesText(args) {
  if (args.notes) return args.notes.trim();
  if (!args['notes-file']) return '';
  const content = fs.readFileSync(args['notes-file'], 'utf8');
  // If reading a markdown release notes doc, extract the Play Console fenced text block if present.
  const match = content.match(/## Play Console, What's new[\s\S]*?```text\r?\n([\s\S]*?)\r?\n```/i);
  return (match ? match[1] : content).trim();
}

async function main() {
  const args = parseArgs(process.argv.slice(2));
  const packageName = args.package || 'com.aiquiz.ai_quiz_app';
  const track = args.track || 'internal';
  const status = args.status || 'draft';
  const lang = args.lang || 'en-GB';
  let token = args['access-token'] || process.env.PLAY_ACCESS_TOKEN || '';
  if (token) {
    console.log('Using pre-minted OAuth2 access token (keyless/WIF mode)...');
  } else {
    const keyPath =
      args.key ||
      process.env.PLAY_SERVICE_ACCOUNT_KEY ||
      path.join('tool', '.play_service_account.json');

    if (!fs.existsSync(keyPath)) {
      throw new Error(`Service account JSON key not found at: ${keyPath} (and no --access-token / PLAY_ACCESS_TOKEN set).`);
    }
    const sa = JSON.parse(fs.readFileSync(keyPath, 'utf8'));
    if (!sa.client_email || !sa.private_key) {
      throw new Error('Invalid service account JSON key (missing client_email or private_key).');
    }

    console.log(`Authenticating as ${sa.client_email}...`);
    token = await getAccessToken(sa);
  }

  const edit = await apiJson(`${API_BASE}/applications/${packageName}/edits`, token, {
    method: 'POST',
    body: JSON.stringify({}),
  });
  const editId = edit.id;
  console.log(`Opened Play edit ${editId} for ${packageName}.`);

  if (args.dryRun) {
    const tracks = await apiJson(`${API_BASE}/applications/${packageName}/edits/${editId}/tracks`, token);
    console.log('Dry run OK. Tracks:', (tracks.tracks || []).map((t) => t.track).join(', '));
    await fetch(`${API_BASE}/applications/${packageName}/edits/${editId}`, {
      method: 'DELETE',
      headers: { Authorization: `Bearer ${token}` },
    });
    return;
  }

  const aabPath = args.aab;
  if (!aabPath || !fs.existsSync(aabPath)) {
    throw new Error(`AAB file not found: ${aabPath || '(missing --aab)'}`);
  }

  const bundle = await uploadAab(packageName, editId, aabPath, token);
  const versionCode = String(bundle.versionCode);
  console.log(`Uploaded bundle versionCode=${versionCode} (sha256=${bundle.sha256}).`);

  const notesText = readNotesText(args);
  if (notesText.length > 500) {
    throw new Error(`Release notes exceed 500 characters (${notesText.length}).`);
  }

  const release = {
    versionCodes: [versionCode],
    status,
  };
  if (args['release-name']) release.name = args['release-name'].slice(0, 50);
  if (notesText) {
    release.releaseNotes = [{ language: lang, text: notesText }];
  }
  if (status === 'inProgress' && args.fraction) {
    release.userFraction = Number(args.fraction);
  }

  await apiJson(`${API_BASE}/applications/${packageName}/edits/${editId}/tracks/${track}`, token, {
    method: 'PUT',
    body: JSON.stringify({ track, releases: [release] }),
  });
  console.log(`Assigned versionCode=${versionCode} to track="${track}" with status="${status}".`);

  const committed = await apiJson(`${API_BASE}/applications/${packageName}/edits/${editId}:commit`, token, {
    method: 'POST',
  });
  console.log(`Committed Play edit ${committed.id} successfully.`);
}

main().catch((err) => {
  console.error(err.message || err);
  process.exit(1);
});
