/* ============================================================================
   SISTEMA CENTRALIZADO DE TEMATIZACIÓN ESTACIONAL — ASISTENTE COMERCIAL
   Edición Festiva Navidad 2026–2027 (no recurrente):
   - Árboles de Navidad iluminados, Regalos, Guirnaldas con bolas y luces,
     Copos de nieve dinámicos variados, Papá Noel en trineo con renos,
     y Los Reyes Magos siguiendo la Estrella de Belén.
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
    userAnimPref: null, // 'on' | 'off' | null (auto)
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
      if (saved === 'off' || saved === 'on') return saved;
    } catch (_) {}
    return null;
  }

  function writeUserAnimationPreference(pref) {
    try {
      if (global.localStorage) {
        global.localStorage.setItem(SEASONAL_THEME_CONFIG.storageAnimKey, pref);
      }
    } catch (_) {}
  }

  function detectReducedMotion() {
    if (typeof global.matchMedia !== 'function') return false;
    return global.matchMedia('(prefers-reduced-motion: reduce)').matches;
  }

  function areAnimationsEffectivelyOn() {
    if (state.userAnimPref === 'off') return false;
    if (state.userAnimPref === 'on') return true;
    return SEASONAL_THEME_CONFIG.animationsEnabledByDefault;
  }

  // ============================================================================
  // ILUSTRACIONES SVG PROPIAS (100% ORIGINALES, LIGERAS, SIN ASSETS EXTERNOS)
  // ============================================================================

  // 1. Guirnalda rica con ramas de abeto, bolas colgantes rojas/doradas y luces cálidas
  function buildGarlandSvg() {
    return `
      <svg viewBox="0 0 1200 36" preserveAspectRatio="none" aria-hidden="true" focusable="false">
        <defs>
          <linearGradient id="xmasPineGrad" x1="0%" y1="0%" x2="100%" y2="0%">
            <stop offset="0%" stop-color="#19563c" stop-opacity="0.35"/>
            <stop offset="25%" stop-color="#226e4e" stop-opacity="0.92"/>
            <stop offset="50%" stop-color="#19563c" stop-opacity="0.96"/>
            <stop offset="75%" stop-color="#226e4e" stop-opacity="0.92"/>
            <stop offset="100%" stop-color="#19563c" stop-opacity="0.35"/>
          </linearGradient>
          <linearGradient id="xmasGoldCord" x1="0%" y1="0%" x2="100%" y2="0%">
            <stop offset="0%" stop-color="#c99a3b" stop-opacity="0.4"/>
            <stop offset="50%" stop-color="#f2c94c" stop-opacity="0.98"/>
            <stop offset="100%" stop-color="#c99a3b" stop-opacity="0.4"/>
          </linearGradient>
        </defs>
        <!-- Rama principal de abeto en festón -->
        <path d="M0,3 Q100,22 200,5 T400,5 T600,5 T800,5 T1000,5 T1200,3" fill="none" stroke="url(#xmasPineGrad)" stroke-width="5.2" stroke-linecap="round"/>
        <path d="M0,6 Q100,25 200,8 T400,8 T600,8 T800,8 T1000,8 T1200,6" fill="none" stroke="url(#xmasGoldCord)" stroke-width="1.6" stroke-linecap="round"/>
        <!-- Agujas de abeto -->
        <g stroke="#277856" stroke-opacity="0.72" stroke-width="1.3" stroke-linecap="round">
          <path d="M55,11 l-6,6 M95,14 l-4,7 M110,14 l5,7 M155,11 l6,6 M255,11 l-6,6 M295,14 l-4,7 M310,14 l5,7 M355,11 l6,6 M455,11 l-6,6 M495,14 l-4,7 M510,14 l5,7 M555,11 l6,6 M655,11 l-6,6 M695,14 l-4,7 M710,14 l5,7 M755,11 l6,6 M855,11 l-6,6 M895,14 l-4,7 M910,14 l5,7 M955,11 l6,6 M1055,11 l-6,6 M1095,14 l-4,7 M1110,14 l5,7 M1155,11 l6,6"/>
        </g>
        <!-- Bolas navideñas colgantes -->
        <g class="xmas-bauble-swing">
          <line x1="100" y1="15" x2="100" y2="23" stroke="#c99a3b" stroke-width="1.1"/>
          <circle cx="100" cy="27" r="4.6" fill="#b92b3a"/>
          <circle cx="98.6" cy="25.5" r="1.4" fill="#ffccd2" opacity="0.8"/>
        </g>
        <g class="xmas-bauble-swing" style="animation-delay:0.8s">
          <line x1="300" y1="15" x2="300" y2="23" stroke="#c99a3b" stroke-width="1.1"/>
          <circle cx="300" cy="27" r="4.6" fill="#e5b84b"/>
          <circle cx="298.6" cy="25.5" r="1.4" fill="#fff9e6" opacity="0.85"/>
        </g>
        <g class="xmas-bauble-swing" style="animation-delay:1.5s">
          <line x1="500" y1="15" x2="500" y2="23" stroke="#c99a3b" stroke-width="1.1"/>
          <circle cx="500" cy="27" r="4.8" fill="#b92b3a"/>
          <circle cx="498.5" cy="25.4" r="1.5" fill="#ffccd2" opacity="0.8"/>
        </g>
        <g class="xmas-bauble-swing" style="animation-delay:0.4s">
          <line x1="700" y1="15" x2="700" y2="23" stroke="#c99a3b" stroke-width="1.1"/>
          <circle cx="700" cy="27" r="4.8" fill="#e5b84b"/>
          <circle cx="698.5" cy="25.4" r="1.5" fill="#fff9e6" opacity="0.85"/>
        </g>
        <g class="xmas-bauble-swing" style="animation-delay:1.1s">
          <line x1="900" y1="15" x2="900" y2="23" stroke="#c99a3b" stroke-width="1.1"/>
          <circle cx="900" cy="27" r="4.6" fill="#b92b3a"/>
          <circle cx="898.6" cy="25.5" r="1.4" fill="#ffccd2" opacity="0.8"/>
        </g>
        <g class="xmas-bauble-swing" style="animation-delay:1.9s">
          <line x1="1100" y1="15" x2="1100" y2="23" stroke="#c99a3b" stroke-width="1.1"/>
          <circle cx="1100" cy="27" r="4.6" fill="#e5b84b"/>
          <circle cx="1098.6" cy="25.5" r="1.4" fill="#fff9e6" opacity="0.85"/>
        </g>
        <!-- Luces navideñas cálidas parpadeantes -->
        <g>
          <circle class="xmas-bulb" style="--bulb-dur:2.6s;--bulb-delay:0.0s" cx="50" cy="12" r="3.2" fill="#ffe484"/>
          <circle class="xmas-bulb" style="--bulb-dur:3.2s;--bulb-delay:0.5s" cx="150" cy="12" r="3.2" fill="#fff3c4"/>
          <circle class="xmas-bulb" style="--bulb-dur:2.9s;--bulb-delay:1.0s" cx="200" cy="9" r="3.0" fill="#f2c94c"/>
          <circle class="xmas-bulb" style="--bulb-dur:3.4s;--bulb-delay:0.3s" cx="250" cy="12" r="3.2" fill="#ffe484"/>
          <circle class="xmas-bulb" style="--bulb-dur:2.7s;--bulb-delay:1.3s" cx="350" cy="12" r="3.2" fill="#fff3c4"/>
          <circle class="xmas-bulb" style="--bulb-dur:3.1s;--bulb-delay:0.7s" cx="400" cy="9" r="3.0" fill="#f2c94c"/>
          <circle class="xmas-bulb" style="--bulb-dur:2.8s;--bulb-delay:1.6s" cx="450" cy="12" r="3.2" fill="#ffe484"/>
          <circle class="xmas-bulb" style="--bulb-dur:3.5s;--bulb-delay:0.2s" cx="550" cy="12" r="3.2" fill="#fff3c4"/>
          <circle class="xmas-bulb" style="--bulb-dur:2.5s;--bulb-delay:0.9s" cx="600" cy="10" r="3.6" fill="#f2c94c"/>
          <circle class="xmas-bulb" style="--bulb-dur:3.2s;--bulb-delay:1.4s" cx="650" cy="12" r="3.2" fill="#ffe484"/>
          <circle class="xmas-bulb" style="--bulb-dur:2.9s;--bulb-delay:0.6s" cx="750" cy="12" r="3.2" fill="#fff3c4"/>
          <circle class="xmas-bulb" style="--bulb-dur:3.3s;--bulb-delay:1.1s" cx="800" cy="9" r="3.0" fill="#f2c94c"/>
          <circle class="xmas-bulb" style="--bulb-dur:2.7s;--bulb-delay:0.4s" cx="850" cy="12" r="3.2" fill="#ffe484"/>
          <circle class="xmas-bulb" style="--bulb-dur:3.0s;--bulb-delay:1.5s" cx="950" cy="12" r="3.2" fill="#fff3c4"/>
          <circle class="xmas-bulb" style="--bulb-dur:2.8s;--bulb-delay:0.8s" cx="1000" cy="9" r="3.0" fill="#f2c94c"/>
          <circle class="xmas-bulb" style="--bulb-dur:3.4s;--bulb-delay:1.2s" cx="1050" cy="12" r="3.2" fill="#ffe484"/>
          <circle class="xmas-bulb" style="--bulb-dur:2.9s;--bulb-delay:0.1s" cx="1150" cy="12" r="3.2" fill="#fff3c4"/>
        </g>
      </svg>`;
  }

  // 2. Gorrito de Papá Noel elegante con estrella dorada junto al logotipo
  function buildSantaHatOrnamentSvg() {
    return `
      <svg viewBox="0 0 36 36" aria-hidden="true" focusable="false">
        <!-- Gorro rojo con caída suave -->
        <path d="M7,23 C9,11 19,6 28,12 C25,13 24,16 25,21 Z" fill="#c62839" stroke="#8e1a27" stroke-width="0.9" stroke-linejoin="round"/>
        <path d="M12,18 C14,12 20,9 25,12" fill="none" stroke="#ea5464" stroke-width="1.4" stroke-linecap="round" opacity="0.65"/>
        <!-- Pompón blanco -->
        <circle cx="29.2" cy="13.5" r="3.5" fill="#ffffff" stroke="#e2e8f0" stroke-width="0.8"/>
        <!-- Borde peluche blanco -->
        <rect x="4.5" y="20.5" width="21.5" height="5.2" rx="2.6" fill="#ffffff" stroke="#e2e8f0" stroke-width="0.9" transform="rotate(-7 15 23)"/>
        <!-- Estrella dorada brillante -->
        <path class="xmas-star-twinkle" d="M7,6 L8.1,9.2 L11.2,10.2 L8.1,11.2 L7,14.4 L5.9,11.2 L2.8,10.2 L5.9,9.2 Z" fill="#f2c94c"/>
      </svg>`;
  }

  // 3. Árbol de Navidad ilustrado con estrella, guirnalda, luces y cajas de regalo
  function buildChristmasTreeWithGiftsSvg() {
    return `
      <svg viewBox="0 0 96 106" aria-hidden="true" focusable="false">
        <!-- Sombra nieve base -->
        <ellipse cx="48" cy="98" rx="38" ry="6" fill="#e2efe9" opacity="0.9"/>
        <!-- Tronco -->
        <rect x="42" y="80" width="12" height="16" rx="2" fill="#7c4a25"/>
        <!-- Capas de abeto -->
        <polygon points="48,14 23,46 73,46" fill="#1e6647"/>
        <polygon points="48,28 17,64 79,64" fill="#19563c"/>
        <polygon points="48,44 11,84 85,84" fill="#144932"/>
        <!-- Guirnaldas doradas sobre el árbol -->
        <path d="M31,38 Q48,47 65,38" fill="none" stroke="#f2c94c" stroke-width="2" stroke-linecap="round"/>
        <path d="M24,57 Q48,68 72,57" fill="none" stroke="#f2c94c" stroke-width="2.2" stroke-linecap="round"/>
        <path d="M18,76 Q48,88 78,76" fill="none" stroke="#f2c94c" stroke-width="2.4" stroke-linecap="round"/>
        <!-- Bolas y luces del árbol -->
        <circle cx="40" cy="37" r="3" fill="#d63447"/>
        <circle cx="56" cy="40" r="2.8" fill="#f6d365"/>
        <circle cx="33" cy="56" r="3.2" fill="#f6d365"/>
        <circle cx="49" cy="54" r="3.4" fill="#d63447"/>
        <circle cx="64" cy="58" r="3" fill="#ffffff"/>
        <circle cx="27" cy="74" r="3.4" fill="#d63447"/>
        <circle cx="44" cy="72" r="3.2" fill="#f6d365"/>
        <circle cx="60" cy="75" r="3.5" fill="#d63447"/>
        <circle cx="71" cy="72" r="2.8" fill="#f6d365"/>
        <!-- Luces parpadeantes -->
        <circle class="xmas-bulb" style="--bulb-dur:2.4s;--bulb-delay:0.1s" cx="48" cy="31" r="2.2" fill="#fff6cc"/>
        <circle class="xmas-bulb" style="--bulb-dur:3.1s;--bulb-delay:0.7s" cx="41" cy="62" r="2.3" fill="#fff6cc"/>
        <circle class="xmas-bulb" style="--bulb-dur:2.7s;--bulb-delay:1.3s" cx="56" cy="64" r="2.3" fill="#ffe07d"/>
        <circle class="xmas-bulb" style="--bulb-dur:3.3s;--bulb-delay:0.4s" cx="35" cy="80" r="2.3" fill="#fff6cc"/>
        <!-- Estrella dorada en la cima -->
        <path class="xmas-star-twinkle" d="M48,2 L50.7,9.2 L58.4,9.6 L52.3,14.3 L54.4,21.6 L48,17.4 L41.6,21.6 L43.7,14.3 L37.6,9.6 L45.3,9.2 Z" fill="#f2c94c" stroke="#c99a3b" stroke-width="0.8"/>
        <!-- Regalo rojo izquierda -->
        <g>
          <rect x="14" y="82" width="18" height="15" rx="2" fill="#c62839"/>
          <rect x="21.5" y="82" width="3" height="15" fill="#f2c94c"/>
          <rect x="14" y="87.5" width="18" height="2.8" fill="#f2c94c"/>
          <path d="M23,82 C19,77 16,80 21,82 M23,82 C27,77 30,80 25,82" fill="none" stroke="#f2c94c" stroke-width="1.6" stroke-linecap="round"/>
        </g>
        <!-- Regalo dorado derecha -->
        <g>
          <rect x="63" y="84" width="20" height="13" rx="2" fill="#e5b84b"/>
          <rect x="71.5" y="84" width="3" height="13" fill="#b92b3a"/>
          <rect x="63" y="89" width="20" height="2.6" fill="#b92b3a"/>
          <path d="M73,84 C69,79 66,82 71,84 M73,84 C77,79 80,82 75,84" fill="none" stroke="#b92b3a" stroke-width="1.6" stroke-linecap="round"/>
        </g>
        <!-- Regalo verde pequeño centro -->
        <g>
          <rect x="46" y="87" width="14" height="11" rx="2" fill="#277856"/>
          <rect x="51.8" y="87" width="2.4" height="11" fill="#fff3c4"/>
          <rect x="46" y="91.2" width="14" height="2.2" fill="#fff3c4"/>
        </g>
      </svg>`;
  }

  // 4. Pila de regalos navideños con lazos
  function buildGiftStackSvg() {
    return `
      <svg viewBox="0 0 92 64" aria-hidden="true" focusable="false">
        <ellipse cx="46" cy="58" rx="40" ry="5" fill="#d9e7e0" opacity="0.8"/>
        <!-- Caja grande azul Renosur con lazo dorado -->
        <rect x="10" y="28" width="30" height="28" rx="3" fill="#2e6da4"/>
        <rect x="8" y="24" width="34" height="7" rx="2" fill="#3b82be"/>
        <rect x="22.5" y="24" width="5" height="32" fill="#f2c94c"/>
        <rect x="10" y="39" width="30" height="4.5" fill="#f2c94c"/>
        <path d="M25,24 C18,15 13,21 22,24 M25,24 C32,15 37,21 28,24" fill="none" stroke="#f2c94c" stroke-width="2.4" stroke-linecap="round"/>
        <!-- Caja mediana roja con lazo crema -->
        <rect x="42" y="34" width="26" height="22" rx="3" fill="#c62839"/>
        <rect x="40" y="30" width="30" height="6" rx="2" fill="#d93849"/>
        <rect x="53" y="30" width="4.2" height="26" fill="#fff3c4"/>
        <rect x="42" y="42" width="26" height="3.8" fill="#fff3c4"/>
        <path d="M55,30 C49,22 45,27 53,30 M55,30 C61,22 65,27 57,30" fill="none" stroke="#fff3c4" stroke-width="2" stroke-linecap="round"/>
        <!-- Caja pequeña dorada encima -->
        <rect x="64" y="42" width="18" height="14" rx="2.5" fill="#e5b84b"/>
        <rect x="71.5" y="42" width="3" height="14" fill="#19563c"/>
        <rect x="64" y="47.5" width="18" height="2.6" fill="#19563c"/>
        <path d="M73,42 C69,36 66,40 71,42 M73,42 C77,36 80,40 75,42" fill="none" stroke="#19563c" stroke-width="1.6" stroke-linecap="round"/>
      </svg>`;
  }

  // 5. Los Tres Reyes Magos en camellos siguiendo la Estrella de Belén
  function buildThreeWiseMenSvg() {
    return `
      <svg viewBox="0 0 260 88" aria-hidden="true" focusable="false">
        <defs>
          <linearGradient id="magiGold" x1="0%" y1="0%" x2="100%" y2="100%">
            <stop offset="0%" stop-color="#9a6b19"/>
            <stop offset="50%" stop-color="#c99a3b"/>
            <stop offset="100%" stop-color="#6e4b12"/>
          </linearGradient>
          <linearGradient id="starTail" x1="0%" y1="50%" x2="100%" y2="50%">
            <stop offset="0%" stop-color="#f2c94c" stop-opacity="0"/>
            <stop offset="100%" stop-color="#f2c94c" stop-opacity="0.88"/>
          </linearGradient>
        </defs>
        <!-- Estela y Estrella de Oriente -->
        <path d="M128,22 Q180,14 228,17" fill="none" stroke="url(#starTail)" stroke-width="2.4" stroke-linecap="round"/>
        <path d="M156,27 Q195,20 228,17" fill="none" stroke="url(#starTail)" stroke-width="1.2" stroke-linecap="round" opacity="0.7"/>
        <g class="xmas-star-twinkle">
          <path d="M234,4 L236.8,13.6 L246.4,16.4 L236.8,19.2 L234,28.8 L231.2,19.2 L221.6,16.4 L231.2,13.6 Z" fill="#f2c94c" stroke="#c99a3b" stroke-width="0.7"/>
          <circle cx="234" cy="16.4" r="2.2" fill="#fffdf4"/>
        </g>
        <!-- Duna dorada suave -->
        <path d="M4,80 Q70,69 135,76 T256,74 L256,86 L4,86 Z" fill="#edd89f" opacity="0.48"/>
        <!-- Rey Mago 1 (Melchor) -->
        <g fill="url(#magiGold)" transform="translate(14, 24)">
          <!-- Camello -->
          <path d="M10,36 C12,28 19,26 23,29 C26,24 34,25 38,31 L43,27 C45,25 48,25 50,27 L52,29 C50,31 47,31 45,30 L42,36 L43,51 L39,51 L38,40 L33,40 L32,51 L28,51 L29,40 L20,40 L18,51 L14,51 L15,40 L11,51 L7,51 L10,36 Z"/>
          <!-- Jinete con corona y capa -->
          <path d="M20,28 L23,16 L31,17 L34,27 Z"/>
          <circle cx="27" cy="12.5" r="3.4"/>
          <path d="M24,9.5 L25,6 L27,8.2 L29,6 L30,9.5 Z" fill="#f2c94c"/>
          <path d="M21,18 Q13,22 10,29 L20,28 Z" opacity="0.82"/>
        </g>
        <!-- Rey Mago 2 (Gaspar) -->
        <g fill="#7d5318" transform="translate(80, 20)">
          <path d="M10,38 C12,30 19,28 24,31 C27,25 36,26 40,32 L45,28 C48,26 51,26 53,28 L55,30 C53,32 50,32 47,31 L44,38 L45,54 L41,54 L40,42 L34,42 L33,54 L29,54 L30,42 L20,42 L18,54 L14,54 L15,42 L11,54 L7,54 L10,38 Z"/>
          <path d="M21,30 L24,17 L33,18 L36,29 Z"/>
          <circle cx="28.5" cy="13.5" r="3.6"/>
          <path d="M25.2,10.2 L26.3,6.5 L28.5,8.8 L30.7,6.5 L31.8,10.2 Z" fill="#f2c94c"/>
          <path d="M22,19 Q14,24 11,31 L21,30 Z" opacity="0.82"/>
        </g>
        <!-- Rey Mago 3 (Baltasar) -->
        <g fill="url(#magiGold)" transform="translate(148, 25)">
          <path d="M10,35 C12,27 19,25 23,28 C26,23 34,24 38,30 L43,26 C45,24 48,24 50,26 L52,28 C50,30 47,30 45,29 L42,35 L43,50 L39,50 L38,39 L33,39 L32,50 L28,50 L29,39 L20,39 L18,50 L14,50 L15,39 L11,50 L7,50 L10,35 Z"/>
          <path d="M20,27 L23,15 L31,16 L34,26 Z"/>
          <circle cx="27" cy="12" r="3.4"/>
          <path d="M24,9 L25,5.5 L27,7.8 L29,5.5 L30,9 Z" fill="#f2c94c"/>
          <path d="M21,17 Q13,21 10,28 L20,27 Z" opacity="0.82"/>
        </g>
        <!-- Pequeños destellos -->
        <circle class="xmas-bulb" style="--bulb-dur:2.5s;--bulb-delay:0.2s" cx="55" cy="16" r="1.7" fill="#f2c94c"/>
        <circle class="xmas-bulb" style="--bulb-dur:3.1s;--bulb-delay:0.9s" cx="122" cy="12" r="1.9" fill="#e5b84b"/>
        <circle class="xmas-bulb" style="--bulb-dur:2.8s;--bulb-delay:0.5s" cx="192" cy="24" r="1.6" fill="#f2c94c"/>
      </svg>`;
  }

  // 6. Papá Noel en trineo tirado por dos renos (con nariz roja de Rudolph y estela dorada)
  function buildSantaSleighSvg() {
    return `
      <svg viewBox="0 0 260 72" aria-hidden="true" focusable="false">
        <defs>
          <linearGradient id="santaTrail" x1="0%" y1="50%" x2="100%" y2="50%">
            <stop offset="0%" stop-color="#f2c94c" stop-opacity="0"/>
            <stop offset="100%" stop-color="#f2c94c" stop-opacity="0.75"/>
          </linearGradient>
        </defs>
        <!-- Estela mágica dorada -->
        <path d="M2,48 Q26,42 52,46" fill="none" stroke="url(#santaTrail)" stroke-width="2.6" stroke-linecap="round" stroke-dasharray="4 4"/>
        <circle class="xmas-bulb" style="--bulb-dur:2.0s" cx="16" cy="40" r="2" fill="#f2c94c"/>
        <circle class="xmas-bulb" style="--bulb-dur:2.4s;--bulb-delay:0.5s" cx="30" cy="52" r="1.8" fill="#ffe484"/>
        <!-- Saco de regalos en el trineo -->
        <ellipse cx="64" cy="36" rx="12" ry="11" fill="#19563c"/>
        <rect x="57" y="25" width="9" height="8" rx="1.5" fill="#f2c94c"/>
        <rect x="65" y="27" width="8" height="7" rx="1.5" fill="#357fbf"/>
        <!-- Papá Noel -->
        <circle cx="84" cy="24" r="6" fill="#fde0c8"/>
        <path d="M78,22 C79,14 88,13 91,19 L78,22 Z" fill="#c62839"/>
        <circle cx="77.5" cy="18" r="2.2" fill="#ffffff"/>
        <rect x="78" y="20" width="12.5" height="2.6" rx="1.3" fill="#ffffff"/>
        <path d="M80,26 Q85,33 90,26 Z" fill="#ffffff"/>
        <path d="M76,30 Q84,28 92,32 L90,44 L75,44 Z" fill="#c62839"/>
        <!-- Trineo rojo y dorado -->
        <path d="M52,37 Q56,48 64,49 L98,49 C104,49 109,43 111,36 L104,36 C102,41 99,43 94,43 L68,43 Q62,43 58,36 Z" fill="#b92b3a" stroke="#7d1522" stroke-width="1"/>
        <path d="M46,55 L108,55 C115,55 119,49 116,44" fill="none" stroke="#c99a3b" stroke-width="2.6" stroke-linecap="round"/>
        <line x1="65" y1="49" x2="65" y2="55" stroke="#c99a3b" stroke-width="2"/>
        <line x1="94" y1="49" x2="94" y2="55" stroke="#c99a3b" stroke-width="2"/>
        <!-- Riendas doradas -->
        <path d="M90,34 Q125,38 156,33 M90,35 Q150,40 212,30" fill="none" stroke="#c99a3b" stroke-width="1.2"/>
        <!-- Reno 1 -->
        <g transform="translate(132, 22)" fill="#8b5a2b">
          <ellipse cx="22" cy="18" rx="13" ry="6.5"/>
          <path d="M31,15 L37,7 L42,8 L39,14 L34,19 Z"/>
          <path d="M37,7 L35,1 M37,7 L40,2 M38,4 L42,4" stroke="#5d3a1a" stroke-width="1.4" stroke-linecap="round"/>
          <path d="M12,22 L7,33 M17,23 L15,34 M28,23 L32,33 M32,21 L38,30" stroke="#7a4c22" stroke-width="2.4" stroke-linecap="round"/>
          <circle cx="42" cy="10" r="1.4" fill="#202854"/>
        </g>
        <!-- Reno 2 (Rudolph, guía con nariz roja brillante) -->
        <g transform="translate(194, 18)" fill="#9c6633">
          <ellipse cx="22" cy="18" rx="13.5" ry="6.5"/>
          <path d="M31,15 L38,6 L43,8 L40,14 L34,19 Z"/>
          <path d="M37,7 L35,0 M38,7 L41,1 M39,4 L43,4" stroke="#5d3a1a" stroke-width="1.4" stroke-linecap="round"/>
          <path d="M12,22 L6,33 M17,23 L14,34 M28,23 L33,33 M32,21 L39,29" stroke="#7a4c22" stroke-width="2.4" stroke-linecap="round"/>
          <circle class="xmas-bulb" style="--bulb-dur:1.5s" cx="43.5" cy="9.5" r="2.4" fill="#ef4444"/>
        </g>
      </svg>`;
  }

  // 7. Escena lateral compacta (árbol + regalos para sidebar)
  function buildSidebarMiniSceneSvg() {
    return `
      <svg viewBox="0 0 130 70" aria-hidden="true" focusable="false">
        <!-- Nieve -->
        <ellipse cx="65" cy="64" rx="56" ry="5" fill="#ffffff" opacity="0.22"/>
        <!-- Árbol izquierdo -->
        <polygon points="34,10 16,38 52,38" fill="#277856"/>
        <polygon points="34,22 12,54 56,54" fill="#1c6144"/>
        <rect x="30" y="54" width="8" height="9" fill="#8b5a2b"/>
        <path class="xmas-star-twinkle" d="M34,3 L35.8,8 L41,8.3 L36.8,11.4 L38.2,16.2 L34,13.4 L29.8,16.2 L31.2,11.4 L27,8.3 L32.2,8 Z" fill="#f2c94c"/>
        <circle class="xmas-bulb" style="--bulb-dur:2.4s" cx="28" cy="34" r="2.2" fill="#ffe484"/>
        <circle class="xmas-bulb" style="--bulb-dur:3.1s;--bulb-delay:0.6s" cx="40" cy="38" r="2.2" fill="#ef4444"/>
        <circle class="xmas-bulb" style="--bulb-dur:2.8s;--bulb-delay:1.1s" cx="24" cy="48" r="2.2" fill="#f2c94c"/>
        <circle class="xmas-bulb" style="--bulb-dur:2.6s;--bulb-delay:0.3s" cx="44" cy="48" r="2.2" fill="#fff3c4"/>
        <!-- Regalos en el centro y derecha -->
        <rect x="64" y="42" width="22" height="20" rx="2" fill="#c62839"/>
        <rect x="73" y="42" width="3.5" height="20" fill="#f2c94c"/>
        <rect x="64" y="50" width="22" height="3.2" fill="#f2c94c"/>
        <path d="M75,42 C71,36 68,40 73,42 M75,42 C79,36 82,40 77,42" fill="none" stroke="#f2c94c" stroke-width="1.6"/>
        <rect x="90" y="47" width="18" height="15" rx="2" fill="#e5b84b"/>
        <rect x="97.5" y="47" width="3" height="15" fill="#19563c"/>
        <rect x="90" y="53" width="18" height="2.6" fill="#19563c"/>
        <!-- Estrellitas -->
        <circle class="xmas-bulb" style="--bulb-dur:2.2s" cx="88" cy="18" r="2" fill="#f2c94c"/>
        <circle class="xmas-bulb" style="--bulb-dur:3.0s;--bulb-delay:0.8s" cx="106" cy="28" r="1.6" fill="#fff3c4"/>
      </svg>`;
  }

  // 8. Rama de acebo (muérdago) para esquinas de tarjetas
  function buildHollyCornerSvg() {
    return `
      <svg viewBox="0 0 42 34" aria-hidden="true" focusable="false">
        <path d="M12,14 C4,10 2,20 10,24 C14,22 16,18 12,14 Z" fill="#1e6647"/>
        <path d="M16,12 C18,4 28,4 28,12 C24,15 19,16 16,12 Z" fill="#277856"/>
        <circle cx="14" cy="14" r="3" fill="#c62839"/>
        <circle cx="18.5" cy="16.5" r="2.7" fill="#d93849"/>
        <circle cx="12.5" cy="18.5" r="2.5" fill="#b92b3a"/>
        <circle cx="13.2" cy="13.2" r="0.9" fill="#ffd6dc"/>
      </svg>`;
  }

  // 9. Paisaje invernal inferior para Login (árboles, regalos y Reyes Magos)
  function buildLoginSkylineSvg() {
    return `
      <svg viewBox="0 0 1440 145" preserveAspectRatio="xMidYMax slice" aria-hidden="true" focusable="false">
        <!-- Colinas nevadas -->
        <path d="M0,104 Q240,66 520,96 T1040,92 T1440,86 L1440,145 L0,145 Z" fill="#e8f1ec" opacity="0.9"/>
        <path d="M0,118 Q360,84 740,112 T1440,104 L1440,145 L0,145 Z" fill="#ffffff" opacity="0.96"/>
        <!-- Bosque de abetos a la izquierda con regalos -->
        <g transform="translate(42, 26)">
          <polygon points="44,12 16,66 72,66" fill="#1e6647"/>
          <polygon points="44,32 8,92 80,92" fill="#144932"/>
          <rect x="38" y="92" width="12" height="16" fill="#7c4a25"/>
          <path class="xmas-star-twinkle" d="M44,0 L46.5,7 L54,7.4 L48,12 L50,19 L44,15 L38,19 L40,12 L34,7.4 L41.5,7 Z" fill="#f2c94c"/>
          <circle class="xmas-bulb" style="--bulb-dur:2.5s" cx="35" cy="48" r="3" fill="#ffe484"/>
          <circle class="xmas-bulb" style="--bulb-dur:3.1s;--bulb-delay:0.5s" cx="53" cy="56" r="3" fill="#d63447"/>
          <circle class="xmas-bulb" style="--bulb-dur:2.8s;--bulb-delay:1.0s" cx="30" cy="76" r="3.2" fill="#f2c94c"/>
          <circle class="xmas-bulb" style="--bulb-dur:2.6s;--bulb-delay:0.3s" cx="56" cy="78" r="3.2" fill="#fff3c4"/>
          <!-- Regalos al pie del árbol -->
          <rect x="68" y="88" width="24" height="20" rx="2.5" fill="#c62839"/>
          <rect x="78" y="88" width="4" height="20" fill="#f2c94c"/>
          <rect x="68" y="96" width="24" height="3.6" fill="#f2c94c"/>
          <rect x="96" y="93" width="18" height="15" rx="2" fill="#e5b84b"/>
          <rect x="103.5" y="93" width="3" height="15" fill="#19563c"/>
        </g>
        <!-- Segundo árbol más pequeño -->
        <g transform="translate(154, 48)">
          <polygon points="28,10 8,54 48,54" fill="#277856"/>
          <polygon points="28,28 2,74 54,74" fill="#19563c"/>
          <rect x="24" y="74" width="8" height="12" fill="#7c4a25"/>
          <circle class="xmas-bulb" style="--bulb-dur:3.0s;--bulb-delay:0.4s" cx="22" cy="44" r="2.4" fill="#ffe484"/>
          <circle class="xmas-bulb" style="--bulb-dur:2.7s;--bulb-delay:1.1s" cx="34" cy="58" r="2.4" fill="#d63447"/>
        </g>
        <!-- Los Tres Reyes Magos a la derecha siguiendo la estrella -->
        <g transform="translate(1070, 32) scale(1.22)">
          ${buildThreeWiseMenSvg().replace(/<svg[^>]*>/, '').replace(/<\/svg>/, '')}
        </g>
      </svg>`;
  }

  // 10. Variantes de copos de nieve dinámicos (3 formas diferentes)
  function buildSnowflakeSvg(variant) {
    if (variant === 0) {
      // Copo cristalino clásico con ramitas
      return `
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" aria-hidden="true" focusable="false">
          <line x1="12" y1="2" x2="12" y2="22"/>
          <line x1="2" y1="12" x2="22" y2="12"/>
          <line x1="4.9" y1="4.9" x2="19.1" y2="19.1"/>
          <line x1="19.1" y1="4.9" x2="4.9" y2="19.1"/>
          <path d="M9.5,4.5 L12,7 L14.5,4.5 M9.5,19.5 L12,17 L14.5,19.5 M4.5,9.5 L7,12 L4.5,14.5 M19.5,9.5 L17,12 L19.5,14.5"/>
          <circle cx="12" cy="12" r="2" fill="currentColor" stroke="none"/>
        </svg>`;
    }
    if (variant === 1) {
      // Estrella navideña dorada brillante
      return `
        <svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true" focusable="false">
          <path d="M12 2 L14.2 9.4 L21.6 11.6 L14.2 13.8 L12 21.2 L9.8 13.8 L2.4 11.6 L9.8 9.4 Z"/>
        </svg>`;
    }
    // Copo delicado de 6 puntas
    return `
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" aria-hidden="true" focusable="false">
        <line x1="12" y1="3" x2="12" y2="21"/>
        <line x1="4.2" y1="7.5" x2="19.8" y2="16.5"/>
        <line x1="19.8" y1="7.5" x2="4.2" y2="16.5"/>
        <circle cx="12" cy="12" r="2.2" fill="currentColor" stroke="none"/>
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
    const count = isMobile ? 12 : 24;
    const layer = createSeasonalEl('div', 'xmas-snow-layer', '', { 'aria-hidden': 'true' });
    const frag = document.createDocumentFragment();
    const palette = ['#7ab6e8', '#e5b84b', '#94b8d7', '#f2c94c', '#b7d7f0', '#d4a33b'];
    const svgs = [buildSnowflakeSvg(0), buildSnowflakeSvg(1), buildSnowflakeSvg(2)];

    for (let i = 0; i < count; i++) {
      const flake = document.createElement('span');
      flake.className = 'xmas-flake';
      flake.setAttribute('aria-hidden', 'true');
      const leftPct = ((i * (100 / count)) + ((i % 4) * 1.9)) % 97 + 1.5;
      const sizePx = isMobile ? (11 + (i % 4) * 2.5) : (12 + (i % 5) * 3.5);
      const durSec = (9.5 + (i % 8) * 1.9).toFixed(1);
      const delaySec = (-((i * 1.35) % 15)).toFixed(1);
      const driftPx = 14 + (i % 5) * 6;
      const opacity = (0.48 + (i % 4) * 0.14).toFixed(2);
      const color = palette[i % palette.length];

      flake.style.cssText =
        `--xmas-x:${leftPct.toFixed(1)}%;--xmas-size:${sizePx}px;--xmas-dur:${durSec}s;` +
        `--xmas-delay:${delaySec}s;--xmas-drift:${driftPx}px;` +
        `--xmas-opacity:${opacity};--xmas-color:${color};`;
      flake.innerHTML = svgs[i % 3];
      frag.appendChild(flake);
    }

    layer.appendChild(frag);
    document.body.appendChild(layer);
  }

  function mountSantaSleigh() {
    if (document.querySelector('.xmas-santa-layer[data-seasonal-el="christmas"]')) return;
    const layer = createSeasonalEl(
      'div',
      'xmas-santa-layer',
      `<div class="xmas-santa-sleigh" aria-hidden="true">${buildSantaSleighSvg()}</div>`,
      { 'aria-hidden': 'true' }
    );
    document.body.appendChild(layer);
  }

  function updateToggleButtonsUi() {
    const active = areAnimationsEffectivelyOn();
    document.querySelectorAll('.xmas-anim-toggle[data-seasonal-el="christmas"]').forEach((btn) => {
      btn.setAttribute('aria-pressed', active ? 'true' : 'false');
      btn.title = active
        ? 'Desactivar nieve y animaciones navideñas'
        : 'Activar nieve, Papá Noel y animaciones navideñas';
      const label = btn.querySelector('.xmas-toggle-label');
      if (label) {
        label.textContent = active ? 'Navidad ❄' : 'Activar nieve';
      }
    });
  }

  function applyAnimationClass() {
    const root = document.documentElement;
    const active = areAnimationsEffectivelyOn();
    if (active) {
      root.classList.remove('theme-christmas-no-anim');
      root.classList.add('theme-christmas-force-anim');
    } else {
      root.classList.add('theme-christmas-no-anim');
      root.classList.remove('theme-christmas-force-anim');
    }
    updateToggleButtonsUi();
  }

  function toggleAnimations() {
    const next = !areAnimationsEffectivelyOn();
    state.userAnimPref = next ? 'on' : 'off';
    writeUserAnimationPreference(state.userAnimPref);
    applyAnimationClass();
  }

  function createAnimToggleButton(isLoginPage) {
    const btn = createSeasonalEl(
      'button',
      isLoginPage ? 'xmas-anim-toggle xmas-anim-toggle-login' : 'xmas-anim-toggle',
      `<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><line x1="12" y1="2" x2="12" y2="22"/><line x1="2" y1="12" x2="22" y2="12"/><line x1="5" y1="5" x2="19" y2="19"/><line x1="19" y1="5" x2="5" y2="19"/></svg><span class="xmas-toggle-label">Navidad ❄</span>`,
      {
        type: 'button',
        'aria-label': 'Activar o desactivar animaciones navideñas'
      }
    );
    btn.addEventListener('click', toggleAnimations);
    return btn;
  }

  function mountAppDecorations() {
    // 1. Guirnalda completa con bolas y luces en cabecera (.topbar)
    const topbar = document.querySelector('.topbar');
    if (topbar && !topbar.querySelector('.xmas-topbar-garland')) {
      topbar.prepend(createSeasonalEl('div', 'xmas-topbar-garland', buildGarlandSvg(), { 'aria-hidden': 'true' }));
    }

    // 2. Gorro de Papá Noel y estrella junto a los logotipos (sin modificar archivos originales)
    ['.topbar-logo-wrap', '#sidebar .logo-area'].forEach((sel) => {
      const host = document.querySelector(sel);
      if (host && !host.querySelector('.xmas-logo-ornament')) {
        host.appendChild(createSeasonalEl('span', 'xmas-logo-ornament', buildSantaHatOrnamentSvg(), { 'aria-hidden': 'true' }));
      }
    });

    // 3. Control discreto de animaciones en barra superior
    const topbarRight = document.querySelector('.topbar-right');
    if (topbarRight && !topbarRight.querySelector('.xmas-anim-toggle')) {
      topbarRight.insertBefore(createAnimToggleButton(false), topbarRight.firstChild);
    }

    // 4. Escena con árbol de Navidad y regalos en el pie del menú lateral
    const sidebarFooter = document.getElementById('today-date');
    if (sidebarFooter && sidebarFooter.parentElement && !sidebarFooter.parentElement.querySelector('.xmas-sidebar-scene')) {
      const scene = createSeasonalEl(
        'div',
        'xmas-sidebar-scene',
        `${buildSidebarMiniSceneSvg()}<div class="xmas-sidebar-scene-text">✦ ¡Felices Fiestas! 2026–2027 ✦</div>`,
        { 'aria-hidden': 'true' }
      );
      sidebarFooter.parentElement.insertBefore(scene, sidebarFooter);
    }

    // 5. Gran Banner Escénico en Dashboard (Árbol + Regalos + Mensaje + Los Reyes Magos)
    const dashboard = document.getElementById('panel-dashboard');
    const dbHeader = dashboard ? dashboard.querySelector('.db-header') : null;
    if (dashboard && dbHeader && !dashboard.querySelector('.xmas-greeting-banner')) {
      const banner = createSeasonalEl(
        'div',
        'xmas-greeting-banner',
        `<div class="xmas-greeting-left">
           <div class="xmas-banner-tree-wrap" aria-hidden="true">${buildChristmasTreeWithGiftsSvg()}</div>
           <div class="xmas-greeting-text">
             <div class="xmas-greeting-kicker">✦ Especial Navidad y Reyes · 2026–2027</div>
             <div class="xmas-greeting-title">¡Felices fiestas! Que esta Navidad llegue cargada de ilusión, éxitos y un gran comienzo de año.</div>
             <div class="xmas-greeting-sub">Felices fiestas de parte de todo el equipo · Ambientación activa hasta el 6 de enero.</div>
           </div>
         </div>
         <div class="xmas-banner-magi-wrap" aria-hidden="true">${buildThreeWiseMenSvg()}</div>`
      );
      dbHeader.insertAdjacentElement('afterend', banner);
    }

    // 6. Acebo navideño en la esquina superior izquierda de los widgets principales del Dashboard
    document.querySelectorAll('#panel-dashboard .db-widget-card, #comp-client-selector .client-type-card, #cond-client-selector .client-type-card').forEach((card) => {
      if (!card.querySelector('.xmas-card-corner-holly')) {
        card.appendChild(createSeasonalEl('span', 'xmas-card-corner-holly', buildHollyCornerSvg(), { 'aria-hidden': 'true' }));
      }
    });

    // 7. Detalle festivo profesional en Panel de Gerencia
    const gerentePanel = document.getElementById('panel-gerenteHub');
    if (gerentePanel && !gerentePanel.querySelector('.xmas-gerente-pill')) {
      const pill = createSeasonalEl(
        'div',
        'xmas-gerente-pill',
        `<span aria-hidden="true">🎄</span><span>¡Felices Fiestas! · Panel de Gerencia · Edición Navidad y Reyes</span>`
      );
      gerentePanel.prepend(pill);
    }
  }

  function mountLoginDecorations() {
    document.documentElement.classList.add('xmas-page-login');

    const card = document.querySelector('.login-card');
    if (card && !card.querySelector('.xmas-login-garland')) {
      card.prepend(createSeasonalEl('div', 'xmas-login-garland', buildGarlandSvg(), { 'aria-hidden': 'true' }));
    }
    if (card && !card.querySelector('.xmas-login-gifts-corner')) {
      card.appendChild(createSeasonalEl('div', 'xmas-login-gifts-corner', buildGiftStackSvg(), { 'aria-hidden': 'true' }));
    }
    if (card && !card.querySelector('.xmas-login-tree-corner')) {
      card.appendChild(createSeasonalEl('div', 'xmas-login-tree-corner', buildChristmasTreeWithGiftsSvg(), { 'aria-hidden': 'true' }));
    }

    const logo = document.querySelector('.login-logo');
    if (logo && !logo.querySelector('.xmas-logo-ornament')) {
      logo.appendChild(createSeasonalEl('span', 'xmas-logo-ornament', buildSantaHatOrnamentSvg(), { 'aria-hidden': 'true' }));
    }

    if (card && !card.querySelector('.xmas-login-greeting')) {
      const greeting = createSeasonalEl(
        'div',
        'xmas-login-greeting',
        `🎄 <strong>¡Feliz Navidad y Próspero Año Nuevo!</strong> Te deseamos unas felices fiestas de parte de todo el equipo.`
      );
      card.appendChild(greeting);
    }

    if (!document.querySelector('.xmas-login-skyline')) {
      document.body.appendChild(createSeasonalEl('div', 'xmas-login-skyline', buildLoginSkylineSvg(), { 'aria-hidden': 'true' }));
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
    mountSantaSleigh();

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
    document.documentElement.classList.remove(
      'theme-christmas',
      'theme-christmas-no-anim',
      'theme-christmas-force-anim',
      'xmas-page-login'
    );
    document.querySelectorAll('[data-seasonal-el="christmas"]').forEach((el) => el.remove());
    state.mounted = false;
  }

  function clearBoundaryTimer() {
    if (state.boundaryTimeoutId !== null) {
      clearTimeout(state.boundaryTimeoutId);
      state.boundaryTimeoutId = null;
    }
  }

  function scheduleExactBoundaryCheck() {
    clearBoundaryTimer();
    const now = getNowMs();
    const nextBoundary = now < START_UTC_MS
      ? START_UTC_MS
      : (now < END_EXCLUSIVE_UTC_MS ? END_EXCLUSIVE_UTC_MS : null);
    if (nextBoundary === null) return;

    const delta = nextBoundary - now;
    const maxTimeout = 86400000;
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
    if (document.hidden) {
      document.documentElement.classList.add('xmas-page-hidden');
      return;
    }
    document.documentElement.classList.remove('xmas-page-hidden');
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
    state.userAnimPref = readUserAnimationPreference();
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
