(() => {
  const root = document.documentElement;
  const themeToggle = document.querySelector('.theme-toggle');
  const themeInline = document.querySelector('.theme-inline');
  const showcaseImg = document.getElementById('showcase-img');
  const showcaseCaption = document.getElementById('showcase-caption');
  const moduleTabs = document.querySelectorAll('.module-tab');

  const modules = {
    type: {
      light: 'screenshots/cadence-paper-type.png',
      dark: 'screenshots/cadence-blackboard-type.png',
      alt: 'Cadence borderless typing stage with drafting progress ruler, rolling WPM counter, and 60fps Ghost Pace Caret',
      caption: 'Borderless drafting canvas with precision tick-mark progress ruler, 60fps Ghost Pace Caret, and focus-dimming chrome.'
    },
    results: {
      light: 'screenshots/cadence-paper-results.png',
      dark: 'screenshots/cadence-blackboard-results.png',
      alt: 'Cadence session summary with interactive WPM, Raw, and Errors curve, horological accuracy dial, and keystroke ruler',
      caption: 'Interactive per-second WPM / Raw / Errors drafting curve, accuracy dial, joined metric strip, and missed-word drills.'
    },
    history: {
      light: 'screenshots/cadence-paper-history.png',
      dark: 'screenshots/cadence-blackboard-history.png',
      alt: 'Cadence History ledger with Personal Best Time and Words matrices, pace trend sparkline, and recent sessions',
      caption: 'Personal Best matrices across Time and Words presets, pace sparkline, click-to-inspect curves, and reversible ⌘Z Undo.'
    },
    settings: {
      light: 'screenshots/cadence-paper-settings.png',
      dark: 'screenshots/cadence-blackboard-settings.png',
      alt: 'Cadence Preferences showing Paper and Blackboard surfaces, frosted translucency drafting slider, and switch acoustics',
      caption: 'Match macOS appearance with adjustable 0–100% frosted translucency, five procedural switch profiles, and ⌘K commands.'
    }
  };

  let activeModule = 'type';

  function renderShowcase() {
    const mod = modules[activeModule];
    if (!mod || !showcaseImg) return;
    const isDark = root.dataset.theme === 'dark';
    showcaseImg.dataset.light = mod.light;
    showcaseImg.dataset.dark = mod.dark;
    showcaseImg.src = isDark ? mod.dark : mod.light;
    showcaseImg.alt = mod.alt;
    if (showcaseCaption) showcaseCaption.textContent = mod.caption;
  }

  function setTheme(theme, persist = true) {
    root.dataset.theme = theme;
    if (persist) {
      try { localStorage.setItem('cadence-theme', theme); } catch {}
    }
    const isDark = theme === 'dark';
    const metaTheme = document.querySelector('meta[name="theme-color"]');
    if (metaTheme) metaTheme.setAttribute('content', isDark ? '#161918' : '#faf8f4');
    if (themeToggle) {
      themeToggle.setAttribute('aria-pressed', String(isDark));
      themeToggle.setAttribute('aria-label', `Switch to ${isDark ? 'Archival Paper light' : 'Matte Blackboard dark'} appearance`);
      const label = themeToggle.querySelector('.theme-label');
      if (label) label.textContent = isDark ? 'Paper' : 'Blackboard';
    }
    renderShowcase();
  }

  // Light-first Paper default, honoring explicit saved visitor preference
  try {
    const saved = localStorage.getItem('cadence-theme');
    if (saved === 'dark' || saved === 'light') {
      setTheme(saved, false);
    }
  } catch {}

  const toggleTheme = () => setTheme(root.dataset.theme === 'dark' ? 'light' : 'dark');
  if (themeToggle) themeToggle.addEventListener('click', toggleTheme);
  if (themeInline) themeInline.addEventListener('click', toggleTheme);

  moduleTabs.forEach((btn) => {
    btn.addEventListener('click', () => {
      const next = btn.dataset.module;
      if (!next || !modules[next]) return;
      activeModule = next;
      moduleTabs.forEach((tab) => {
        const selected = tab === btn;
        tab.classList.toggle('is-active', selected);
        tab.setAttribute('aria-selected', String(selected));
      });
      renderShowcase();
    });
  });

  document.querySelectorAll('[data-copy]').forEach((btn) => {
    btn.addEventListener('click', async () => {
      const text = btn.dataset.copy || '';
      const original = btn.textContent;
      const status = document.querySelector('.copy-status');
      try {
        await navigator.clipboard.writeText(text);
        btn.textContent = 'Copied';
        if (status && btn.classList.contains('copy-btn')) status.textContent = 'Copied to clipboard.';
        setTimeout(() => {
          btn.textContent = original;
          if (status) status.textContent = '';
        }, 1800);
      } catch {
        if (status) status.textContent = 'Select the command above to copy it.';
      }
    });
  });
})();
