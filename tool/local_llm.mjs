#!/usr/bin/env node
// Offload small, low-risk text jobs to the local Ollama model so the main
// assistant spends fewer tokens. Nothing leaves the laptop.
//
// Usage:
//   node tool/local_llm.mjs summarize  < build.log
//   node tool/local_llm.mjs errors     < build.log
//   node tool/local_llm.mjs commit     < diff.txt
//   node tool/local_llm.mjs ask "question" < context.txt
//   node tool/local_llm.mjs status
//
// Rules:
//  - Never run it while a Gradle or Flutter build is running (RAM, 8 GB).
//  - It is a 4B model: use it to shrink or draft text, never to decide
//    correctness. The caller must check the result.
//  - Only local models are used. The cloud model in `ollama list` is ignored on
//    purpose, so project text is never sent off the machine.
//  - On any failure it prints LOCAL_LLM_UNAVAILABLE and exits 2, so the caller
//    falls back to doing the job itself.

const HOST = process.env.OLLAMA_HOST_URL || 'http://127.0.0.1:11434';
const MODEL = process.env.LOCAL_LLM_MODEL || 'qwen3:4b-instruct-2507-q4_K_M';
const TIMEOUT_MS = Number(process.env.LOCAL_LLM_TIMEOUT_MS || 120000);
const MAX_INPUT_CHARS = 24000;

const TASKS = {
  summarize:
    'Summarize the text below in at most 8 short lines. Keep file names, numbers, version names and error codes exactly. Do not add anything that is not in the text. Do not use emoji or em dashes.',
  errors:
    'List only the error and failure lines in the text below, each with its file and line number if present, then one line stating the most likely cause. If there are no errors, answer exactly: no errors found. Do not use emoji or em dashes.',
  commit:
    'Write one git commit subject line (max 72 characters, imperative mood) and then a body of up to 5 short bullet lines for this diff. Describe only what the diff shows. Do not use emoji or em dashes.',
};

function fail(msg) {
  process.stdout.write('LOCAL_LLM_UNAVAILABLE' + (msg ? ': ' + msg : '') + '\n');
  process.exit(2);
}

async function readStdin() {
  if (process.stdin.isTTY) return '';
  const chunks = [];
  for await (const c of process.stdin) chunks.push(c);
  return Buffer.concat(chunks).toString('utf8');
}

async function post(path, body) {
  const ctl = new AbortController();
  const timer = setTimeout(() => ctl.abort(), TIMEOUT_MS);
  try {
    const res = await fetch(HOST + path, {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify(body),
      signal: ctl.signal,
    });
    if (!res.ok) throw new Error('HTTP ' + res.status);
    return await res.json();
  } finally {
    clearTimeout(timer);
  }
}

async function status() {
  try {
    const res = await fetch(HOST + '/api/tags', { signal: AbortSignal.timeout(4000) });
    const data = await res.json();
    const names = (data.models || []).map((m) => m.name);
    const ok = names.includes(MODEL);
    console.log((ok ? 'ready: ' : 'model missing: ') + MODEL);
    console.log('installed: ' + names.join(', '));
    process.exit(ok ? 0 : 2);
  } catch (e) {
    fail('Ollama not reachable at ' + HOST);
  }
}

async function main() {
  const [task, ...rest] = process.argv.slice(2);
  if (!task) fail('no task given');
  if (task === 'status') return status();

  let instruction = TASKS[task];
  if (task === 'ask') {
    instruction = rest.join(' ').trim();
    if (!instruction) fail('ask needs a question');
  }
  if (!instruction) fail('unknown task ' + task);

  let input = (await readStdin()).trim();
  if (input.length > MAX_INPUT_CHARS) {
    // Keep the start and the end: logs usually fail at the end.
    const half = Math.floor(MAX_INPUT_CHARS / 2);
    input = input.slice(0, half) + '\n[...cut...]\n' + input.slice(-half);
  }
  if (!input && task !== 'ask') fail('no input on stdin');

  const prompt = input ? instruction + '\n\nTEXT:\n' + input : instruction;
  try {
    const out = await post('/api/generate', {
      model: MODEL,
      prompt,
      stream: false,
      // Free the RAM right after the answer; this machine has 8 GB.
      keep_alive: 0,
      options: { temperature: 0.1, num_ctx: 8192 },
    });
    const text = String(out.response || '').trim();
    if (!text) fail('empty answer');
    process.stdout.write(text + '\n');
  } catch (e) {
    fail(e && e.name === 'AbortError' ? 'timed out' : String((e && e.message) || e));
  }
}

main();
