// ============================================================================
// CONFIGURACIÓN DE ENTORNO CLIENTE - ASISTENTE COMERCIAL (PRODUCCIÓN)
// Archivo: config.js
// ============================================================================
// Cargado en <head> en index.html y login.html antes de inicializar clientes.
// En producción, contiene las variables públicas del proyecto bxgdtdzlijeaetlekbub.
// CERO secretos de servidor ni claves administrativas (Service Role) incluidas aquí.
// ============================================================================
window.APP_CONFIG = window.APP_CONFIG || {
  SUPABASE_URL: "https://bxgdtdzlijeaetlekbub.supabase.co",
  SUPABASE_ANON_KEY: "sb_publishable_DlLT2Rz1npEXSuxpM9__tQ_WF-Q0-Ap",
  ENVIRONMENT: "production"
};
(function () {
  try {
    if (typeof document !== 'undefined' && document.head && window.APP_CONFIG && window.APP_CONFIG.SUPABASE_URL) {
      var l = document.createElement('link');
      l.rel = 'preconnect';
      l.href = window.APP_CONFIG.SUPABASE_URL;
      l.crossOrigin = 'anonymous';
      document.head.appendChild(l);
    }
  } catch (_) {}
})();
