/* ============================================================================
   SISTEMA CENTRALIZADO DE TEMATIZACIÓN ESTACIONAL — ASISTENTE COMERCIAL
   Campaña exclusiva Navidad 2026–2027 (no recurrente).
   Inicio:        2026-12-04T00:00:00+01:00 (Europe/Madrid)
   Fin exclusivo: 2027-01-07T00:00:00+01:00 (Europe/Madrid)
   Desactivación automática en vivo sin recarga, sin despliegue ni cambios en BD.
   ============================================================================ */
(function (global) {
  'use strict';

  const SEASONAL_THEME_CONFIG = Object.freeze({
    id: 'christmas-2026-2027',
    name: 'Navidad 2026–2027',
    enabled: true, // Interruptor único para desactivar anticipadamente toda la campaña
    startIso: '2026-12-04T00:00:00+01:00',
    endExclusiveIso: '2027-01-07T00:00:00+01:00',
    timezone: 'Europe/Madrid',
    animationsEnabledByDefault: true,
    recheckIntervalMs: 30000,
    storageAnimKey: 'asistente_seasonal_xmas_anim_2026'
  });

  // Marcas de tiempo UTC exactas (diciembre y enero en Europe/Madrid son CET = UTC+1)
  const START_UTC_MS = Date.parse(SEASONAL_THEME_CONFIG.startIso);
  const END_EXCLUSIVE_UTC_MS = Date.parse(SEASONAL_THEME_CONFIG.endExclusiveIso);

  const state = {
    mounted: false,
    simulatedNowMs: null,
    userAnimEnabled: true,
    prefersReducedMotion: false,
    intervalId: null,
    boundaryTimeoutId: null,
    mediaQuery: null,
    resizeTimerId: null
  };

  function getNowMs() {
    return typeof state.simulatedNowMs === 'number' ? state.simulatedNowMs : Date.now();
  }

  function parseReferenceTime(ref) {
    if (ref === undefined || ref === null) return getNowMs();
    if (typeof ref === 'number') return ref;
    if (ref instanceof Date) return ref.getTime();
    return Date.parse(String(ref));
  }

  /**
   * Evalúa si la temática navideña 2026–2027 está activa en el instante indicado.
   * No depende de la zona horaria del navegador y NO es anual recurrente.
   */
  function isActiveAt(referenceDate) {
    if (!SEASONAL_THEME_CONFIG.enabled) return false;
    const ms = parseReferenceTime(referenceDate);
    if (!Number.isFinite(ms)) return false;
    return ms >= START_UTC_MS && ms < END_EXCLUSIVE_UTC_MS;
  }

  function readUserAnimationPreference() {
    try {
      const saved = global.localStorage ? global.localStorage.getItem(SEASONAL_THEME_CONFIG.storageAnimKey) : null;
      if (saved === 'off') return false;
      if (saved === 'on') return true;
    } catch (_) {}
    return SEASONAL_THEME_CONFIG.animationsEnabledByDefault;
  }

  function writeUserAnimationPreference(enabled) {
    try {
      if (global.localStorage) {
        global.localStorage.setItem(SEASONAL_THEME_CONFIG.storageAnimKey, enabled ? 'on' : 'off');
      }
    } catch (_) {}
  }

  function detectReducedMotion() {
    if (typeof global.matchMedia !== 'function') return false;
    return global.matchMedia('(prefers-reduced-motion: reduce)').matches;
  }

  function areAnimationsEffectivelyOn() {
    return state.userAnimEnabled && !state.prefersReducedMotion;
  }

  // ── COMPONENTES SVG PROPIOS (LIGEROS, ELEGANTES, SIN DEPENDENCIAS EXTERNAS) ──

  function buildGarlandSvg(compact) {
    const height = compact ? 28 : 24;
    return `
      <svg viewBox="0 0 1200 ${height}" preserveAspectRatio="none" aria-hidden="true" focusable="false">
        <defs>
          <linearGradient id="xmasGoldLine" x1="0%" y1="0%" x2="100%" y2="0%">
            <stop offset="0%" stop-color="#c99a3b" stop-opacity="0.25"/>
            <stop offset="20%" stop-color="#e8cb7a" stop-opacity="0.88"/>
            <stop offset="50%" stop-color="#c99a3b" stop-opacity="0.95"/>
            <stop offset="80%" stop-color="#e8cb7a" stop-opacity="0.88"/>
            <stop offset="100%" stop-color="#c99a3b" stop-opacity="0.25"/>
          </linearGradient>
          <linearGradient id="xmasPineLine" x1="0%" y1="0%" x2="100%" y2="0%">
            <stop offset="0%" stop-color="#1f5a43" stop-opacity="0.15"/>
            <stop offset="50%" stop-color="#2e775a" stop-opacity="0.72"/>
            <stop offset="100%" stop-color="#1f5a43" stop-opacity="0.15"/>
          </linearGradient>
        </defs>
        <!-- Guirnalda curva de ramas de abeto y cordón dorado -->
        <path d="M0,2 Q100,16 200,4 T400,4 T600,4 T800,4 T1000,4 T1200,2" fill="none" stroke="url(#xmasPineLine)" stroke-width="3.2" stroke-linecap="round"/>
        <path d="M0,4 Q100,19 200,6 T400,6 T600,6 T800,6 T1000,6 T1200,4" fill="none" stroke="url(#xmasGoldLine)" stroke-width="1.3" stroke-linecap="round"/>
        <!-- Pequeñas ramas sutiles -->
        <g stroke="#2e775a" stroke-opacity="0.58" stroke-width="1.15" stroke-linecap="round">
          <path d="M88,10 l-6,5 M112,10 l6,5 M288,10 l-6,5 M312,10 l6,5 M488,10 l-6,5 M512,10 l6,5 M688,10 l-6,5 M712,10 l6,5 M888,10 l-6,5 M912,10 l6,5 M1088,10 l-6,5 M1112,10 l6,5"/>
        </g>
        <!-- Luces cálidas navideñas -->
        <g>
          <circle class="xmas-bulb" style="--bulb-dur:2.9s;--bulb-delay:0.1s" cx="100" cy="14" r="3.1" fill="#f7d774"/>
          <circle class="xmas-bulb" style="--bulb-dur:3.6s;--bulb-delay:0.7s" cx="200" cy="7" r="2.3" fill="#fff2c2"/>
          <circle class="xmas-bulb" style="--bulb-dur:3.1s;--bulb-delay:1.2s" cx="300" cy="14" r="3.1" fill="#e8b84b"/>
          <circle class="xmas-bulb" style="--bulb-dur:3.8s;--bulb-delay:0.4s" cx="400" cy="7" r="2.3" fill="#fff2c2"/>
          <circle class="xmas-bulb" style="--bulb-dur:2.8s;--bulb-delay:1.5s" cx="500" cy="14" r="3.2" fill="#f7d774"/>
          <circle class="xmas-bulb" style="--bulb-dur:3.4s;--bulb-delay:0.2s" cx="600" cy="8" r="2.6" fill="#c99a3b"/>
          <circle class="xmas-bulb" style="--bulb-dur:3.0s;--bulb-delay:0.9s" cx="700" cy="14" r="3.2" fill="#f7d774"/>
          <circle class="xmas-bulb" style="--bulb-dur:3.7s;--bulb-delay:1.4s" cx="800" cy="7" r="2.3" fill="#fff2c2"/>
          <circle class="xmas-bulb" style="--bulb-dur:3.2s;--bulb-delay:0.5s" cx="900" cy="14" r="3.1" fill="#e8b84b"/>
          <circle class="xmas-bulb" style="--bulb-dur:3.5s;--bulb-delay:1.1s" cx="1000" cy="7" r="2.3" fill="#fff2c2"/>
          <circle class="xmas-bulb" style="--bulb-dur:2.9s;--bulb-delay:0.3s" cx="1100" cy="14" r="3.1" fill="#f7d774"/>
        </g>
        <!-- Pequeñas bayas doradas / borgoña en los nodos -->
        <g fill="#9b2c3b" opacity="0.72">
          <circle cx="204" cy="9" r="1.4"/>
          <circle cx="604" cy="10" r="1.5"/>
          <circle cx="996" cy="9" r="1.4"/>
        </g>
      </svg>`;
  }

  function buildLogoOrnamentSvg() {
    return `
      <svg viewBox="0 0 24 24" aria-hidden="true" focusable="false">
        <g class="xmas-star-twinkle">
          <path d="M12 2.2 L13.9 8.6 L20.5 10.5 L13.9 12.4 L12 18.8 L10.1 12.4 L3.5 10.5 L10.1 8.6 Z" fill="#e8cb7a" stroke="#c99a3b" stroke-width="0.9"/>
          <circle cx="12" cy="10.5" r="1.7" fill="#fffdf5"/>
        </g>
        <path d="M16.5 18.5 Q18.5 16 21 15.5" fill="none" stroke="#2e775a" stroke-width="1.3" stroke-linecap="round"/>
        <circle cx="19.5" cy="18.2" r="1.3" fill="#b43b49"/>
      </svg>`;
  }

  function buildCornerSprigSvg() {
    return `
      <svg viewBox="0 0 80 42" aria-hidden="true" focusable="false">
        <path d="M78,4 Q54,10 34,26" fill="none" stroke="#2e775a" stroke-width="1.6" stroke-linecap="round"/>
        <path d="M68,7 l-7,8 M60,11 l-4,10 M52,15 l-9,4 M45,19 l-2,9" stroke="#2e775a" stroke-width="1.15" stroke-linecap="round"/>
        <circle class="xmas-bulb" style="--bulb-dur:3.4s;--bulb-delay:0.4s" cx="62" cy="14" r="2.6" fill="#e8cb7a"/>
        <circle cx="48" cy="21" r="2.1" fill="#c99a3b"/>
        <circle cx="55" cy="16" r="1.4" fill="#9b2c3b"/>
        <path class="xmas-star-twinkle" d="M22,12 L23.3,16 L27.2,17.2 L23.3,18.4 L22,22.4 L20.7,18.4 L16.8,17.2 L20.7,16 Z" fill="#e8cb7a"/>
      </svg>`;
  }

  function buildSnowflakeSvg() {
    return `
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.45" stroke-linecap="round" aria-hidden="true" focusable="false">
        <line x1="12" y1="2.5" x2="12" y2="21.5"/>
        <line x1="2.5" y1="12" x2="21.5" y2="12"/>
        <line x1="5.3" y1="5.3" x2="18.7" y2="18.7"/>
        <line x1="18.7" y1="5.3" x2="5.3" y2="18.7"/>
        <circle cx="12" cy="12" r="1.6" fill="currentColor" stroke="none"/>
      </svg>`;
  }

  function buildBannerIconSvg() {
    return `
      <svg width="20" height="20" viewBox="0 0 24 24" fill="none" aria-hidden="true" focusable="false">
        <path d="M12 2.5 L14.1 9.1 L20.8 11.2 L14.1 13.3 L12 19.9 L9.9 13.3 L3.2 11.2 L9.9 9.1 Z" fill="#fffdf6" stroke="#8f6617" stroke-width="1.3" stroke-linejoin="round"/>
        <circle cx="18.5" cy="5.5" r="1.4" fill="#8f6617"/>
        <circle cx="5.5" cy="17.5" r="1.2" fill="#1f5a43"/>
      </svg>`;
  }

  function createSeasonalEl(tag, className, html, extraAttrs) {
    const el = document.createElement(tag);
    el.setAttribute('data-seasonal-el', 'christmas');
    if (className) el.className = className;
    if (html) el.innerHTML = html;
    if (extraAttrs) {
      Object.keys(extraAttrs).forEach((k) => el.setAttribute(k, extraAttrs[k]));
    }
    return el;
  }

  // ── MONTAJE DE COMPONENTES DECORATIVOS ──

  function mountSnowfall() {
    const existing = document.querySelector('.xmas-snow-layer[data-seasonal-el="christmas"]');
    if (existing) existing.remove();

    const isMobile = global.innerWidth <= 768;
    const count = isMobile ? 10 : 22;
    const layer = createSeasonalEl('div', 'xmas-snow-layer', '', { 'aria-hidden': 'true' });
    const palette = ['#d8b25a', '#e8cb7a', '#cbd5e1', '#e2c478'];
    const flakeSvg = buildSnowflakeSvg();

    for (let i = 0; i < count; i++) {
      const flake = document.createElement('span');
      flake.className = 'xmas-flake';
      flake.setAttribute('aria-hidden', 'true');
      const leftPct = ((i * (100 / count)) + ((i % 3) * 2.4)) % 98 + 1;
      const sizePx = isMobile ? (9 + (i % 4) * 2) : (10 + (i % 5) * 2.5);
      const durSec = (11 + (i % 7) * 2.3).toFixed(1);
      const delaySec = (-((i * 1.7) % 14)).toFixed(1);
      const swaySec = (3.8 + (i % 4) * 1.1).toFixed(1);
      const driftPx = 10 + (i % 4) * 6;
      const opacity = (0.34 + (i % 4) * 0.12).toFixed(2);
      const color = palette[i % palette.length];

      flake.style.cssText =
        `--xmas-x:${leftPct.toFixed(1)}%;--xmas-size:${sizePx}px;--xmas-dur:${durSec}s;` +
        `--xmas-delay:${delaySec}s;--xmas-sway:${swaySec}s;--xmas-drift:${driftPx}px;` +
        `--xmas-opacity:${opacity};--xmas-color:${color};`;
      flake.innerHTML = flakeSvg;
      layer.appendChild(flake);
    }

    document.body.appendChild(layer);
  }

  function updateToggleButtonsUi() {
    const active = areAnimationsEffectivelyOn();
    const reduced = state.prefersReducedMotion;
    document.querySelectorAll('.xmas-anim-toggle[data-seasonal-el="christmas"]').forEach((btn) => {
      btn.setAttribute('aria-pressed', active ? 'true' : 'false');
      btn.title = reduced
        ? 'Animaciones navideñas pausadas (preferencia de movimiento reducido del sistema)'
        : (active ? 'Desactivar animaciones navideñas' : 'Activar animaciones navideñas');
      const label = btn.querySelector('.xmas-toggle-label');
      if (label) {
        label.textContent = active ? 'Navidad' : 'Navidad (fija)';
      }
    });
  }

  function applyAnimationClass() {
    const root = document.documentElement;
    if (areAnimationsEffectivelyOn()) {
      root.classList.remove('theme-christmas-no-anim');
    } else {
      root.classList.add('theme-christmas-no-anim');
    }
    updateToggleButtonsUi();
  }

  function toggleAnimations() {
    state.userAnimEnabled = !state.userAnimEnabled;
    writeUserAnimationPreference(state.userAnimEnabled);
    applyAnimationClass();
  }

  function createAnimToggleButton(isLoginPage) {
    const btn = createSeasonalEl(
      'button',
      isLoginPage ? 'xmas-anim-toggle xmas-anim-toggle-login' : 'xmas-anim-toggle',
      `<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><line x1="12" y1="2" x2="12" y2="22"/><line x1="2" y1="12" x2="22" y2="12"/><line x1="5" y1="5" x2="19" y2="19"/><line x1="19" y1="5" x2="5" y2="19"/></svg><span class="xmas-toggle-label">Navidad</span>`,
      {
        type: 'button',
        'aria-label': 'Activar o desactivar animaciones navideñas'
      }
    );
    btn.addEventListener('click', toggleAnimations);
    return btn;
  }

  function mountAppDecorations() {
    // 1. Guirnalda en cabecera principal (.topbar)
    const topbar = document.querySelector('.topbar');
    if (topbar && !topbar.querySelector('.xmas-topbar-garland')) {
      topbar.prepend(createSeasonalEl('div', 'xmas-topbar-garland', buildGarlandSvg(false), { 'aria-hidden': 'true' }));
    }

    // 2. Adorno sutil junto a logotipos (sin tocar archivos originales)
    ['.topbar-logo-wrap', '#sidebar .logo-area'].forEach((sel) => {
      const host = document.querySelector(sel);
      if (host && !host.querySelector('.xmas-logo-ornament')) {
        host.appendChild(createSeasonalEl('span', 'xmas-logo-ornament', buildLogoOrnamentSvg(), { 'aria-hidden': 'true' }));
      }
    });

    // 3. Control discreto de animaciones en la barra superior
    const topbarRight = document.querySelector('.topbar-right');
    if (topbarRight && !topbarRight.querySelector('.xmas-anim-toggle')) {
      topbarRight.insertBefore(createAnimToggleButton(false), topbarRight.firstChild);
    }

    // 4. Saludo festivo discreto en pie de sidebar
    const sidebarFooter = document.getElementById('today-date');
    if (sidebarFooter && sidebarFooter.parentElement && !sidebarFooter.parentElement.querySelector('.xmas-sidebar-footer-badge')) {
      const badge = createSeasonalEl(
        'div',
        'xmas-sidebar-footer-badge',
        `<span aria-hidden="true">✦</span><span>Felices Fiestas · 2026–2027</span>`,
        { 'aria-hidden': 'true' }
      );
      sidebarFooter.parentElement.insertBefore(badge, sidebarFooter);
    }

    // 5. Mensaje navideño integrado en Dashboard (#panel-dashboard)
    const dashboard = document.getElementById('panel-dashboard');
    const dbHeader = dashboard ? dashboard.querySelector('.db-header') : null;
    if (dashboard && dbHeader && !dashboard.querySelector('.xmas-greeting-banner')) {
      const banner = createSeasonalEl(
        'div',
        'xmas-greeting-banner',
        `<div class="xmas-greeting-left">
           <div class="xmas-greeting-icon" aria-hidden="true">${buildBannerIconSvg()}</div>
           <div class="xmas-greeting-text">
             <div class="xmas-greeting-title">¡Felices fiestas! Que esta Navidad sea una oportunidad para cerrar el año con ilusión y comenzar una nueva etapa.</div>
             <div class="xmas-greeting-sub">Felices fiestas de parte de todo el equipo · Edición temporal hasta el 6 de enero.</div>
           </div>
         </div>
         <div class="xmas-greeting-tag" aria-hidden="true">✦ Navidad 2026–2027</div>
         <div class="xmas-corner-sprig top-right" aria-hidden="true">${buildCornerSprigSvg()}</div>`
      );
      dbHeader.insertAdjacentElement('afterend', banner);
    }

    // 6. Detalle ejecutivo discreto en Panel de Gerencia (#panel-gerenteHub)
    const gerentePanel = document.getElementById('panel-gerenteHub');
    if (gerentePanel && !gerentePanel.querySelector('.xmas-gerente-pill')) {
      const pill = createSeasonalEl(
        'div',
        'xmas-gerente-pill',
        `<span aria-hidden="true">✦</span><span>Felices Fiestas · Panel de Gerencia</span>`
      );
      gerentePanel.prepend(pill);
    }
  }

  function mountLoginDecorations() {
    document.documentElement.classList.add('xmas-page-login');

    const card = document.querySelector('.login-card');
    if (card && !card.querySelector('.xmas-login-garland')) {
      card.prepend(createSeasonalEl('div', 'xmas-login-garland', buildGarlandSvg(true), { 'aria-hidden': 'true' }));
    }

    const logo = document.querySelector('.login-logo');
    if (logo && !logo.querySelector('.xmas-logo-ornament')) {
      logo.appendChild(createSeasonalEl('span', 'xmas-logo-ornament', buildLogoOrnamentSvg(), { 'aria-hidden': 'true' }));
    }

    if (card && !card.querySelector('.xmas-login-greeting')) {
      const greeting = createSeasonalEl(
        'div',
        'xmas-login-greeting',
        `✦ <strong>¡Felices fiestas!</strong> Te deseamos una feliz Navidad y un próspero Año Nuevo de parte de todo el equipo.`
      );
      card.appendChild(greeting);
    }

    if (!document.querySelector('.xmas-anim-toggle-login')) {
      document.body.appendChild(createAnimToggleButton(true));
    }
  }

  function mount() {
    if (state.mounted) {
      applyAnimationClass();
      return;
    }
    document.documentElement.classList.add('theme-christmas');
    mountSnowfall();

    const isLogin = !!document.getElementById('login-container');
    if (isLogin) {
      mountLoginDecorations();
    } else {
      mountAppDecorations();
    }

    state.mounted = true;
    applyAnimationClass();
  }

  function unmount() {
    document.documentElement.classList.remove('theme-christmas', 'theme-christmas-no-anim', 'xmas-page-login');
    document.querySelectorAll('[data-seasonal-el="christmas"]').forEach((el) => el.remove());
    state.mounted = false;
  }

  function clearBoundaryTimer() {
    if (state.boundaryTimeoutId !== null) {
      clearTimeout(state.boundaryTimeoutId);
      state.boundaryTimeoutId = null;
    }
  }

  /**
   * Programa un disparo exacto al milisegundo si el inicio o fin está dentro de las próximas 24h,
   * garantizando la desactivación exacta a las 00:00:00 del 07/01/2027 sin recargar.
   */
  function scheduleExactBoundaryCheck() {
    clearBoundaryTimer();
    const now = getNowMs();
    const nextBoundary = now < START_UTC_MS
      ? START_UTC_MS
      : (now < END_EXCLUSIVE_UTC_MS ? END_EXCLUSIVE_UTC_MS : null);
    if (nextBoundary === null) return;

    const delta = nextBoundary - now;
    const maxTimeout = 86400000; // 24h
    if (delta > 0 && delta <= maxTimeout) {
      state.boundaryTimeoutId = setTimeout(() => {
        evaluateAndSync();
      }, delta + 50);
    }
  }

  function evaluateAndSync() {
    const shouldBeActive = isActiveAt(getNowMs());
    if (shouldBeActive) {
      mount();
    } else if (state.mounted || document.documentElement.classList.contains('theme-christmas')) {
      unmount();
    }
    scheduleExactBoundaryCheck();
    return shouldBeActive;
  }

  function handleVisibilityOrFocus() {
    evaluateAndSync();
  }

  function handleResize() {
    if (!state.mounted) return;
    if (state.resizeTimerId) clearTimeout(state.resizeTimerId);
    state.resizeTimerId = setTimeout(() => {
      if (state.mounted) mountSnowfall();
    }, 250);
  }

  function init() {
    state.userAnimEnabled = readUserAnimationPreference();
    state.prefersReducedMotion = detectReducedMotion();

    if (typeof global.matchMedia === 'function') {
      state.mediaQuery = global.matchMedia('(prefers-reduced-motion: reduce)');
      const onMotionChange = (e) => {
        state.prefersReducedMotion = !!e.matches;
        if (state.mounted) applyAnimationClass();
      };
      if (typeof state.mediaQuery.addEventListener === 'function') {
        state.mediaQuery.addEventListener('change', onMotionChange);
      } else if (typeof state.mediaQuery.addListener === 'function') {
        state.mediaQuery.addListener(onMotionChange);
      }
    }

    evaluateAndSync();

    if (state.intervalId === null) {
      state.intervalId = setInterval(evaluateAndSync, SEASONAL_THEME_CONFIG.recheckIntervalMs);
    }
    document.addEventListener('visibilitychange', handleVisibilityOrFocus);
    global.addEventListener('focus', handleVisibilityOrFocus);
    global.addEventListener('resize', handleResize, { passive: true });
  }

  function destroy() {
    unmount();
    clearBoundaryTimer();
    if (state.intervalId !== null) {
      clearInterval(state.intervalId);
      state.intervalId = null;
    }
    if (state.resizeTimerId !== null) {
      clearTimeout(state.resizeTimerId);
      state.resizeTimerId = null;
    }
    document.removeEventListener('visibilitychange', handleVisibilityOrFocus);
    global.removeEventListener('focus', handleVisibilityOrFocus);
    global.removeEventListener('resize', handleResize);
  }

  // API pública centralizada (incluye utilidades de prueba temporal sin alterar persistencia)
  global.SeasonalTheme = Object.freeze({
    config: SEASONAL_THEME_CONFIG,
    startUtcMs: START_UTC_MS,
    endExclusiveUtcMs: END_EXCLUSIVE_UTC_MS,
    isActiveAt,
    isCurrentlyActive: () => isActiveAt(getNowMs()),
    evaluateAndSync,
    toggleAnimations,
    areAnimationsOn: areAnimationsEffectivelyOn,
    setSimulatedDate(dateOrIsoOrNull) {
      state.simulatedNowMs = dateOrIsoOrNull === null || dateOrIsoOrNull === undefined
        ? null
        : parseReferenceTime(dateOrIsoOrNull);
      return evaluateAndSync();
    },
    getState: () => ({
      mounted: state.mounted,
      active: isActiveAt(getNowMs()),
      animationsOn: areAnimationsEffectivelyOn(),
      prefersReducedMotion: state.prefersReducedMotion,
      simulatedNowMs: state.simulatedNowMs
    }),
    destroy
  });

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init, { once: true });
  } else {
    init();
  }
})(window);
