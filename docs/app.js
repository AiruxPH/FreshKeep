(function () {
  var THEME_KEY = 'freshkeep_docs_theme';
  var TASKS_KEY = 'freshkeep_docs_tasks';
  var INTRO_SEEN_KEY = 'freshkeep_intro_seen_v1.1.0-20261213';

  var reducedMotion =
    window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)');

  // Real-time mobile viewport height sync (adapts to mobile browser bars)
  function syncViewportHeight() {
    var vh = window.visualViewport
      ? window.visualViewport.height
      : window.innerHeight;
    if (vh > 0) {
      document.documentElement.style.setProperty(
        '--app-vh',
        Math.round(vh) + 'px'
      );
    }
  }
  syncViewportHeight();
  window.addEventListener('resize', syncViewportHeight);
  window.addEventListener('orientationchange', syncViewportHeight);
  if (window.visualViewport) {
    window.visualViewport.addEventListener('resize', syncViewportHeight);
  }

  // Versioned, visibility-aware 1-second opening intro on index.html
  var introSplash = document.getElementById('intro-splash');
  if (introSplash) {
    var alreadySeen = false;
    try {
      alreadySeen = sessionStorage.getItem(INTRO_SEEN_KEY) === '1';
    } catch (_) {}

    function dismissIntro() {
      introSplash.classList.add('is-hidden');
      try {
        sessionStorage.setItem(INTRO_SEEN_KEY, '1');
      } catch (_) {}
    }

    function startIntroTimer() {
      window.requestAnimationFrame(function () {
        window.setTimeout(dismissIntro, 1000);
      });
    }

    if (alreadySeen || (reducedMotion && reducedMotion.matches)) {
      introSplash.classList.add('is-hidden');
    } else if (document.visibilityState === 'visible') {
      startIntroTimer();
    } else {
      document.addEventListener('visibilitychange', function onVisible() {
        if (document.visibilityState === 'visible') {
          document.removeEventListener('visibilitychange', onVisible);
          startIntroTimer();
        }
      });
    }
  }

  // Light / Dark theme controller
  var root = document.documentElement;
  var themeBtn = document.getElementById('theme-toggle');
  var themeIcon = themeBtn ? themeBtn.querySelector('.theme-icon') : null;

  function prefersDark() {
    return window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches;
  }

  function applyTheme(mode) {
    if (mode === 'dark' || mode === 'light') {
      root.dataset.theme = mode;
    } else {
      delete root.dataset.theme;
    }
    var isDark = mode === 'dark' || (mode !== 'light' && prefersDark());
    if (themeBtn) themeBtn.setAttribute('aria-pressed', String(isDark));
    if (themeIcon) themeIcon.textContent = isDark ? '☀️' : '🌙';
  }

  try {
    applyTheme(localStorage.getItem(THEME_KEY));
  } catch (_) {
    applyTheme(null);
  }

  if (themeBtn) {
    themeBtn.addEventListener('click', function () {
      var currentlyDark =
        root.dataset.theme === 'dark' || (!root.dataset.theme && prefersDark());
      var next = currentlyDark ? 'light' : 'dark';
      applyTheme(next);
      try {
        localStorage.setItem(THEME_KEY, next);
      } catch (_) {}
    });
  }

  // Interactive Mini Phone Preview switcher on Card 1
  var previewPills = document.querySelectorAll('.preview-pill');
  var previewScreens = document.querySelectorAll('.preview-screen');
  for (var mp = 0; mp < previewPills.length; mp++) {
    previewPills[mp].addEventListener('click', function () {
      var target = this.getAttribute('data-preview');
      for (var i = 0; i < previewPills.length; i++) {
        var active = previewPills[i].getAttribute('data-preview') === target;
        previewPills[i].classList.toggle('is-active', active);
        previewPills[i].setAttribute('aria-selected', String(active));
      }
      for (var j = 0; j < previewScreens.length; j++) {
        previewScreens[j].hidden =
          previewScreens[j].getAttribute('data-screen') !== target;
      }
    });
  }

  // Platform switcher on Card 2
  var platformTabs = document.querySelectorAll('.segment-btn');
  var panelAndroid = document.getElementById('panel-android');
  var panelWeb = document.getElementById('panel-web');

  function selectPlatform(platform) {
    var isWeb = platform === 'web';
    for (var i = 0; i < platformTabs.length; i++) {
      var tab = platformTabs[i];
      var active = tab.getAttribute('data-platform') === platform;
      tab.classList.toggle('is-active', active);
      tab.setAttribute('aria-selected', String(active));
    }
    if (panelAndroid) panelAndroid.hidden = isWeb;
    if (panelWeb) panelWeb.hidden = !isWeb;
  }

  if (platformTabs.length > 0) {
    for (var p = 0; p < platformTabs.length; p++) {
      platformTabs[p].addEventListener('click', function () {
        selectPlatform(this.getAttribute('data-platform'));
      });
    }
    if (/iPhone|iPad|iPod/i.test(navigator.userAgent || '')) {
      selectPlatform('web');
    }
  }

  // Horizontal scroll-snap 3D Coverflow card deck controller (index.html)
  var deck = document.getElementById('card-deck');
  var cards = deck ? deck.querySelectorAll('.deck-card') : [];
  var pills = document.querySelectorAll('.step-pill');
  var prevBtn = document.getElementById('prev-step');
  var nextBtn = document.getElementById('next-step');
  var deckStatus = document.getElementById('deck-status');
  var stepFill = document.getElementById('step-progress-fill');
  var activeStep = 0;

  function setStepUI(index) {
    if (cards.length === 0 || index < 0 || index >= cards.length) return;
    activeStep = index;
    for (var i = 0; i < pills.length; i++) {
      var isCurrent = i === index;
      pills[i].classList.toggle('is-active', isCurrent);
      pills[i].setAttribute('aria-selected', String(isCurrent));
    }
    if (prevBtn) prevBtn.disabled = index === 0;
    if (nextBtn) {
      nextBtn.disabled = index === cards.length - 1;
      nextBtn.textContent = index === cards.length - 1 ? 'Done ✓' : 'Next →';
    }
    if (deckStatus) deckStatus.textContent = 'Step ' + (index + 1) + ' of ' + cards.length;
    if (stepFill) stepFill.style.width = ((index + 1) / cards.length) * 100 + '%';
  }

  function goToStep(index) {
    if (!deck || index < 0 || index >= cards.length) return;
    setStepUI(index);
    cards[index].scrollIntoView({ behavior: 'smooth', inline: 'center', block: 'nearest' });
  }

  if (deck && cards.length > 0) {
    for (var s = 0; s < pills.length; s++) {
      pills[s].addEventListener('click', function () {
        goToStep(Number(this.getAttribute('data-step')));
      });
    }
    if (prevBtn) {
      prevBtn.addEventListener('click', function () {
        goToStep(activeStep - 1);
      });
    }
    if (nextBtn) {
      nextBtn.addEventListener('click', function () {
        goToStep(activeStep + 1);
      });
    }
    document.addEventListener('keydown', function (event) {
      var tag = (event.target && event.target.tagName) || '';
      if (tag === 'INPUT' || tag === 'TEXTAREA' || tag === 'SELECT') return;
      if (event.key === 'ArrowRight') {
        goToStep(activeStep + 1);
      } else if (event.key === 'ArrowLeft') {
        goToStep(activeStep - 1);
      }
    });

    var rafId = 0;
    function update3DCarousel() {
      rafId = 0;
      if (reducedMotion && reducedMotion.matches) {
        for (var r = 0; r < cards.length; r++) {
          cards[r].style.transform = '';
          cards[r].style.opacity = '';
          cards[r].classList.toggle('is-center', r === activeStep);
        }
        return;
      }

      var deckRect = deck.getBoundingClientRect();
      var deckCenter = deckRect.left + deckRect.width / 2;
      var stepSpan = cards[0].offsetWidth + 12;
      var closestIdx = activeStep;
      var minDistance = Infinity;

      for (var i = 0; i < cards.length; i++) {
        var rect = cards[i].getBoundingClientRect();
        var cardCenter = rect.left + rect.width / 2;
        var rawDelta = stepSpan > 0 ? (cardCenter - deckCenter) / stepSpan : 0;
        var delta = Math.max(-1.25, Math.min(1.25, rawDelta));
        var absDelta = Math.min(Math.abs(delta), 1);

        if (Math.abs(rawDelta) < minDistance) {
          minDistance = Math.abs(rawDelta);
          closestIdx = i;
        }

        var rotateY = -delta * 14;
        var scale = 1 - absDelta * 0.1;
        var translateZ = -absDelta * 40;
        var opacity = 1 - absDelta * 0.28;

        cards[i].style.transform =
          'perspective(1100px) translateZ(' +
          translateZ.toFixed(1) +
          'px) rotateY(' +
          rotateY.toFixed(2) +
          'deg) scale(' +
          scale.toFixed(3) +
          ')';
        cards[i].style.opacity = opacity.toFixed(3);
        cards[i].classList.toggle('is-center', Math.abs(rawDelta) < 0.35);
      }

      if (closestIdx !== activeStep) {
        setStepUI(closestIdx);
      }
    }

    function schedule3DUpdate() {
      if (rafId) return;
      rafId = window.requestAnimationFrame(update3DCarousel);
    }

    deck.addEventListener('scroll', schedule3DUpdate, { passive: true });
    window.addEventListener('resize', schedule3DUpdate);
    update3DCarousel();
    setStepUI(0);
  }

  // Task checklist with localStorage persistence (evaluate.html)
  var boxes = document.querySelectorAll('.task-box');
  var taskProgress = document.getElementById('task-progress');
  var taskFill = document.getElementById('task-progress-fill');
  var resetTasksBtn = document.getElementById('reset-tasks');

  function loadSavedTasks() {
    if (boxes.length === 0) return;
    try {
      var raw = localStorage.getItem(TASKS_KEY);
      if (!raw) return;
      var checkedIds = JSON.parse(raw);
      if (!Array.isArray(checkedIds)) return;
      for (var i = 0; i < boxes.length; i++) {
        var id = boxes[i].getAttribute('data-task-id');
        boxes[i].checked = checkedIds.indexOf(id) !== -1;
      }
    } catch (_) {}
  }

  function updateTasks() {
    if (boxes.length === 0) return;
    var done = 0;
    var checkedIds = [];
    for (var i = 0; i < boxes.length; i++) {
      if (boxes[i].checked) {
        done++;
        checkedIds.push(boxes[i].getAttribute('data-task-id'));
      }
    }
    if (taskProgress) {
      taskProgress.textContent = done + ' of ' + boxes.length + ' tasks checked';
    }
    if (taskFill) {
      taskFill.style.width = (done / boxes.length) * 100 + '%';
    }
    try {
      localStorage.setItem(TASKS_KEY, JSON.stringify(checkedIds));
    } catch (_) {}
  }

  if (boxes.length > 0) {
    for (var b = 0; b < boxes.length; b++) {
      boxes[b].addEventListener('change', updateTasks);
    }
    if (resetTasksBtn) {
      resetTasksBtn.addEventListener('click', function () {
        for (var i = 0; i < boxes.length; i++) {
          boxes[i].checked = false;
        }
        updateTasks();
      });
    }
    loadSavedTasks();
    updateTasks();
  }
})();
