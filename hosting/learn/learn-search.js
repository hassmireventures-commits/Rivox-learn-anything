(function () {
  var INDEX = [
    { title: "Rivox AI tutor app", url: "/rivox/", tags: "ai education tutor quiz learning", kind: "App" },
    { title: "AI voice interview practice", url: "/blog/voice-interview-practice-with-ai", tags: "voice interview hr technical mock career", kind: "Blog" },
    { title: "Camera to quiz: scan notes to flashcards", url: "/blog/camera-to-quiz-scan-notes-to-flashcards", tags: "camera ocr scan textbook flashcards quiz", kind: "Blog" },
    { title: "Adaptive learner knowledge graph AI tutor", url: "/blog/adaptive-knowledge-graph-ai-tutor", tags: "knowledge graph mastery adaptive ai tutor", kind: "Blog" },
    { title: "Browser mini games hub", url: "/games/", tags: "games quiz break", kind: "Games" },
    { title: "Quiz Sprint game", url: "/games/quiz-sprint/", tags: "quiz trivia education", kind: "Game" },
    { title: "Math Blitz game", url: "/games/math-blitz/", tags: "math exam warm up", kind: "Game" },
    { title: "Memory Match game", url: "/games/memory-match/", tags: "memory brain", kind: "Game" },
    { title: "Word Scramble game", url: "/games/word-scramble/", tags: "vocabulary words", kind: "Game" },
    { title: "Typing Sprint game", url: "/games/typing-sprint/", tags: "typing speed recall", kind: "Game" },
    { title: "Flashcard Flip game", url: "/games/flashcard-flip/", tags: "flashcards spaced repetition", kind: "Game" },
    { title: "What is an agentic AI tutor?", url: "/blog/what-is-an-agentic-ai-tutor", tags: "agentic ai education tutor", kind: "Blog" },
    { title: "AI tutor vs ChatGPT for studying", url: "/blog/ai-tutor-vs-chatgpt-for-studying", tags: "ai chatgpt study", kind: "Blog" },
    { title: "Agentic AI apps: what agentic should mean", url: "/blog/agentic-ai-apps-what-agentic-should-mean", tags: "agentic ai apps", kind: "Blog" },
    { title: "Learn any skill with an AI study plan", url: "/blog/learn-any-skill-with-an-ai-study-plan", tags: "learn anything skill plan", kind: "Blog" },
    { title: "Study streaks that forgive a bad day", url: "/blog/study-streaks-that-forgive-a-bad-day", tags: "streak habit", kind: "Blog" },
    { title: "IELTS practice the paper", url: "/blog/ielts-practice-the-paper", tags: "ielts exam english", kind: "Blog" },
    { title: "NEET UG syllabus practice", url: "/blog/neet-ug-syllabus-practice", tags: "neet exam medical", kind: "Blog" },
    { title: "JEE Main paper practice", url: "/blog/jee-main-paper-practice", tags: "jee exam", kind: "Blog" },
    { title: "UPSC prelims from the syllabus", url: "/blog/upsc-prelims-from-the-syllabus", tags: "upsc exam", kind: "Blog" },
    { title: "Mock exam mistakes", url: "/blog/mock-exam-mistakes", tags: "mock exam test", kind: "Blog" },
    { title: "AI quiz competitive exam prep", url: "/blog/ai-quiz-competitive-exam-prep", tags: "quiz exam ai", kind: "Blog" },
    { title: "Job description to study list", url: "/blog/job-description-to-study-list", tags: "career new role job", kind: "Blog" },
    { title: "Active recall vs rereading", url: "/blog/active-recall-vs-rereading", tags: "recall quiz notes", kind: "Blog" },
    { title: "Fifteen minute study sessions", url: "/blog/fifteen-minute-study-sessions", tags: "study habit time", kind: "Blog" },
    { title: "Local-first flashcards spaced repetition", url: "/blog/local-first-flashcards-spaced-repetition", tags: "flashcards spaced repetition", kind: "Blog" },
    { title: "BYOK AI quiz generation", url: "/blog/byok-ai-quiz-generation", tags: "byok api quiz", kind: "Blog" }
  ];

  function norm(s) {
    return (s || "").toLowerCase().trim();
  }

  function scoreItem(item, q) {
    if (!q) return 0;
    var blob = norm(item.title + " " + item.tags + " " + item.kind);
    var parts = q.split(/\s+/).filter(Boolean);
    var score = 0;
    parts.forEach(function (p) {
      if (blob.indexOf(p) >= 0) score += 2;
      if (norm(item.title).indexOf(p) >= 0) score += 3;
    });
    return score;
  }

  function render(listEl, items) {
    listEl.innerHTML = "";
    if (!items.length) {
      var empty = document.createElement("li");
      empty.textContent = "No matches. Try quiz, exam, NEET, career, or AI tutor.";
      listEl.appendChild(empty);
      return;
    }
    items.slice(0, 12).forEach(function (item) {
      var li = document.createElement("li");
      var a = document.createElement("a");
      a.href = item.url;
      a.textContent = item.title;
      var meta = document.createElement("span");
      meta.className = "hit-meta";
      meta.textContent = item.kind + " · " + item.tags;
      a.appendChild(meta);
      li.appendChild(a);
      listEl.appendChild(li);
    });
  }

  function runSearch(input, listEl) {
    var q = norm(input.value);
    if (!q) {
      listEl.innerHTML = "";
      return;
    }
    var ranked = INDEX.map(function (item) {
      return { item: item, score: scoreItem(item, q) };
    }).filter(function (x) {
      return x.score > 0;
    }).sort(function (a, b) {
      return b.score - a.score;
    }).map(function (x) {
      return x.item;
    });
    render(listEl, ranked);
  }

  document.addEventListener("DOMContentLoaded", function () {
    var form = document.getElementById("learnSearchForm");
    var input = document.getElementById("learnSearchInput");
    var listEl = document.getElementById("learnSearchResults");
    if (!form || !input || !listEl) return;

    var params = new URLSearchParams(window.location.search);
    var initial = params.get("q");
    if (initial) {
      input.value = initial;
      runSearch(input, listEl);
    }

    form.addEventListener("submit", function (e) {
      e.preventDefault();
      var q = norm(input.value);
      if (q) {
        var u = new URL(window.location.href);
        u.searchParams.set("q", input.value.trim());
        window.history.replaceState({}, "", u.pathname + u.search);
      }
      runSearch(input, listEl);
    });

    input.addEventListener("input", function () {
      runSearch(input, listEl);
    });
  });
})();
