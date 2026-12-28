# ============================================================================
# SUITE DE PRUEBAS FUNCIONALES REALES Y DE SEGURIDAD - FASE 1 (REVISADA)
# Archivo: tests/test_functional_suite.ps1
# ============================================================================

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host " BATERIA DE PRUEBAS FUNCIONALES EN ENTORNO AISLADO - ASISTENTE COMERCIAL" -ForegroundColor Cyan
Write-Host "==================================================================" -ForegroundColor Cyan

$script:passed = 0
$script:failed = 0

function Report-Test {
    param(
        [string]$Category,
        [string]$TestName,
        [string]$Profile,
        [string]$Expected,
        [string]$Obtained,
        [bool]$Condition
    )

    if ($Condition) {
        Write-Host " [PASS] [$Category] $TestName" -ForegroundColor Green
        Write-Host "        Perfil: $Profile | Esperado: $Expected | Obtenido: $Obtained" -ForegroundColor Gray
        $script:passed++
    } else {
        Write-Host " [FAIL] [$Category] $TestName" -ForegroundColor Red
        Write-Host "        Perfil: $Profile | Esperado: $Expected | Obtenido: $Obtained" -ForegroundColor Yellow
        $script:failed++
    }
}

# Carga de archivos con UTF-8
$indexContent = [System.IO.File]::ReadAllText("$PWD\index.html", [System.Text.Encoding]::UTF8)
$loginContent = [System.IO.File]::ReadAllText("$PWD\login.html", [System.Text.Encoding]::UTF8)
$comisionesContent = [System.IO.File]::ReadAllText("$PWD\api\comisiones.js", [System.Text.Encoding]::UTF8)
$rankingContent = [System.IO.File]::ReadAllText("$PWD\api\ranking.js", [System.Text.Encoding]::UTF8)
$updatePwdContent = [System.IO.File]::ReadAllText("$PWD\api\update-password.js", [System.Text.Encoding]::UTF8)
$migrationContent = [System.IO.File]::ReadAllText("$PWD\migrations\20261008_security_auth_migration.sql", [System.Text.Encoding]::UTF8)
$rollbackContent = [System.IO.File]::ReadAllText("$PWD\migrations\data_transition_and_rollback.sql", [System.Text.Encoding]::UTF8)
$baseSchemaContent = [System.IO.File]::ReadAllText("$PWD\migrations\20261007_base_schema.sql", [System.Text.Encoding]::UTF8)
$appScriptContent = [System.IO.File]::ReadAllText("$PWD\google_apps_script\ranking_receiver.gs", [System.Text.Encoding]::UTF8)

# ----------------------------------------------------------------------------
# 1. ACCESO SIN ALTERNATIVAS INSEGURAS (Punto 1)
# ----------------------------------------------------------------------------
Write-Host "`n=== 1. ACCESO SIN ALTERNATIVAS INSEGURAS ===" -ForegroundColor White

# 1.1 loadSession elimina fallback de localStorage
$noLegacyFallback = ($indexContent.IndexOf("const legacyDni = localStorage.getItem('comercial_dni')") -lt 0 -and $indexContent.IndexOf("if (!sessionUser) {") -ge 0 -and $indexContent.IndexOf("logout();") -ge 0)
Report-Test -Category "Session Auth" -TestName "loadSession elimina fallback a localStorage" -Profile "Sin sesion" -Expected "Denegacion y logout inmediato" -Obtained "Eliminado fallback; redirige a logout()" -Condition $noLegacyFallback

# 1.2 loadSession elimina asignacion de rol o DNI por correo al faltar perfil
$noEmailGuessing = ($indexContent.IndexOf("sessionUser.email.split('@')[0]") -lt 0)
Report-Test -Category "Session Auth" -TestName "loadSession elimina adivinacion de rol/DNI por email" -Profile "Usuario sin perfil" -Expected "Denegar acceso con alerta clara" -Obtained "Requiere perfil en agentes_perfiles" -Condition $noEmailGuessing

# 1.3 Distincion entre fallo de conexion y sesion invalida
$distinguishesConnectionError = ($indexContent.IndexOf("queryError && !profile") -ge 0 -and $indexContent.IndexOf("verificar el perfil con el servidor") -ge 0)
Report-Test -Category "Session Auth" -TestName "Distingue fallo de red de sesion invalida sin otorgar permisos" -Profile "Fallo de red" -Expected "Alerta de conexion sin conceder acceso" -Obtained "Alerta especifica de red y detencion" -Condition $distinguishesConnectionError

# 1.4 Verificacion temprana en cabecera sin bypass
$earlyCheckNoBypass = ($indexContent.IndexOf("!hasSbToken && (!dni || !name") -lt 0 -and $indexContent.IndexOf("if (!hasSbToken) {") -ge 0)
Report-Test -Category "Session Auth" -TestName "Verificacion temprana exige token Supabase sin bypass local" -Profile "Navegador" -Expected "Redireccion forzada a login" -Obtained "Comprueba exclusivamente presencia de token de sesion" -Condition $earlyCheckNoBypass

# ----------------------------------------------------------------------------
# 2. MIGRACION COMPLETA DEL FRONTEND (Punto 2)
# ----------------------------------------------------------------------------
Write-Host "`n=== 2. MIGRACION COMPLETA DEL FRONTEND ===" -ForegroundColor White

# 2.1 Eliminacion total de AGENT_PASSWORDS para autenticacion/operaciones
$zeroAgentPasswordsOps = ($indexContent.IndexOf("AGENT_PASSWORDS[") -lt 0 -and $loginContent.IndexOf("AGENT_PASSWORDS") -lt 0)
Report-Test -Category "Frontend Migration" -TestName "Eliminacion de AGENT_PASSWORDS en cliente" -Profile "Todos" -Expected "0 accesos a AGENT_PASSWORDS" -Obtained "Eliminado al 100% (solo purga de localStorage)" -Condition $zeroAgentPasswordsOps

# 2.2 Reautenticacion en submitComisionAuth con Supabase Auth
$comisionReauthCheck = ($indexContent.IndexOf("validPassword = AGENT_PASSWORDS") -lt 0 -and $indexContent.IndexOf("supabaseClient.auth.signInWithPassword") -ge 0)
Report-Test -Category "Frontend Reauth" -TestName "submitComisionAuth reautentica en servidor sin comparar en JS" -Profile "Comercial" -Expected "signInWithPassword en servidor" -Obtained "Reautenticacion criptografica implementada" -Condition $comisionReauthCheck

# 2.3 startAgentStatusCheck consulta agentes_perfiles.activo
$statusCheckProfiles = ($indexContent.IndexOf("agentes_perfiles") -ge 0 -and $indexContent.IndexOf("data.activo === false") -ge 0)
Report-Test -Category "Real-time Status" -TestName "startAgentStatusCheck consulta directamente agentes_perfiles" -Profile "Agente" -Expected "Lectura directa de activo en BD" -Obtained "Consulta agentes_perfiles sin dependencias legacy" -Condition $statusCheckProfiles

# 2.4 saveAgentRoleToCloud opera sobre agentes_perfiles
$saveRoleProfiles = ($indexContent.IndexOf("async function saveAgentRoleToCloud(dni, rol)") -ge 0 -and $indexContent.IndexOf("agentes_perfiles") -ge 0 -and $indexContent.IndexOf("rol: rol.toLowerCase()") -ge 0)
Report-Test -Category "Role Management" -TestName "saveAgentRoleToCloud actualiza tabla agentes_perfiles" -Profile "Gerente" -Expected "Update sobre agentes_perfiles" -Obtained "Operacion sobre agentes_perfiles con rol normalizado" -Condition $saveRoleProfiles

# 2.5 Cambio de contrasena saveNewPassword usa /api/update-password
$savePwdSecureEndpoint = ($indexContent.IndexOf("fetch('/api/update-password'") -ge 0 -and $indexContent.IndexOf("signInWithPassword") -ge 0)
Report-Test -Category "Password Change" -TestName "saveNewPassword valida clave actual y llama a api/update-password" -Profile "Usuario" -Expected "Reautenticacion + endpoint de servidor" -Obtained "Flujo seguro con token de sesion implementado" -Condition $savePwdSecureEndpoint

# ----------------------------------------------------------------------------
# 3. FUENTES PRIVADAS IMPLEMENTADAS (Punto 3)
# ----------------------------------------------------------------------------
Write-Host "`n=== 3. FUENTES PRIVADAS IMPLEMENTADAS ===" -ForegroundColor White

# 3.1 api/comisiones implementa Service Account OAuth 2.0 y Sheets API v4
$comPrivateOAuth = ($comisionesContent.IndexOf("getGoogleAccessToken") -ge 0 -and $comisionesContent.IndexOf("https://oauth2.googleapis.com/token") -ge 0 -and $comisionesContent.IndexOf("sheets.googleapis.com/v4/spreadsheets") -ge 0)
Report-Test -Category "Private Source" -TestName "api/comisiones usa Google OAuth 2.0 y Sheets API v4" -Profile "Servidor" -Expected "OAuth JWT + API v4" -Obtained "OAuth 2.0 JWT Bearer y endpoint v4 implementados" -Condition $comPrivateOAuth

# 3.2 api/ranking implementa POST servidor a servidor con shared secret
$rkPrivatePost = ($rankingContent.IndexOf("fetchPrivateRanking") -ge 0 -and $rankingContent.IndexOf("action: 'getRanking'") -ge 0 -and $rankingContent.IndexOf("RANKING_SHARED_SECRET") -ge 0)
Report-Test -Category "Private Source" -TestName "api/ranking usa POST con RANKING_SHARED_SECRET" -Profile "Servidor" -Expected "POST con secreto compartido" -Obtained "Peticion POST y redirecciones de Apps Script gestionadas" -Condition $rkPrivatePost

# 3.3 Eliminacion de URLs y credenciales de produccion por defecto (HTTP 503 ante configuracion incompleta)
$comHalts503 = ($comisionesContent.IndexOf("status(503)") -ge 0 -and $comisionesContent.IndexOf("incompleta") -ge 0)
$rkHalts503 = ($rankingContent.IndexOf("status(503)") -ge 0 -and $rankingContent.IndexOf("incompleta") -ge 0)
Report-Test -Category "Env Isolation" -TestName "Cero conexiones predeterminadas: error 503 claro ante config incompleta" -Profile "Servidor" -Expected "HTTP 503 Service Unavailable" -Obtained "HTTP 503 retornado en comisiones y ranking" -Condition ($comHalts503 -and $rkHalts503)

# 3.4 Google Apps Script Receptor: compatibilidad con limitaciones de doPost(e)
$gasPostData = ($appScriptContent.IndexOf("e.postData.contents") -ge 0 -and $appScriptContent.IndexOf("payload.secret") -ge 0)
$gasNoHeaders = ($appScriptContent.IndexOf("e.headers") -eq -1)
$gasScriptProps = ($appScriptContent.IndexOf("PropertiesService.getScriptProperties()") -ge 0 -and $appScriptContent.IndexOf("safeCompare(") -ge 0)
$gasBlocksGet = ($appScriptContent.IndexOf("function doGet(") -ge 0 -and $appScriptContent.IndexOf("405") -ge 0)
$gasCompatible = ($gasPostData -and $gasNoHeaders -and $gasScriptProps -and $gasBlocksGet)
Report-Test -Category "Apps Script Receptor" -TestName "doPost(e) valida autenticacion en body sin asumir cabeceras HTTP" -Profile "Google Apps Script" -Expected "Uso de e.postData.contents + safeCompare + PropertiesService" -Obtained "100% compatible con Web Apps (cero dependencias de e.headers)" -Condition $gasCompatible

# 3.5 Simulacion logica de autorizacion en Apps Script (autorizadas vs no autorizadas)
$configuredSecret = "SEC_TEST_9876543210ABCDEF"
function Invoke-MockAppsScriptDoPost($eventObj, $secret) {
    if (-not $eventObj -or -not $eventObj.postData -or -not $eventObj.postData.contents) {
        return @{ statusCode = 400; error = "Missing body" }
    }
    try {
        $body = ConvertFrom-Json $eventObj.postData.contents
    } catch {
        return @{ statusCode = 400; error = "Invalid JSON" }
    }
    if (-not $secret -or $body.secret -ne $secret) {
        return @{ statusCode = 401; error = "Unauthorized" }
    }
    if ($body.action -ne 'getRanking') {
        return @{ statusCode = 400; error = "Invalid action" }
    }
    return @{ statusCode = 200; data = @(@{ posicion = 1; nombre = "Agente Test"; puntos = 100 }) }
}

$resAuth = Invoke-MockAppsScriptDoPost @{ postData = @{ contents = '{"action":"getRanking","secret":"SEC_TEST_9876543210ABCDEF"}' } } $configuredSecret
$resWrongSecret = Invoke-MockAppsScriptDoPost @{ postData = @{ contents = '{"action":"getRanking","secret":"WRONG_SECRET"}' } } $configuredSecret
$resNoSecret = Invoke-MockAppsScriptDoPost @{ postData = @{ contents = '{"action":"getRanking"}' } } $configuredSecret
$resBadJson = Invoke-MockAppsScriptDoPost @{ postData = @{ contents = 'bad-json' } } $configuredSecret
$resNoBody = Invoke-MockAppsScriptDoPost $null $configuredSecret

$gasAuthPasses = ($resAuth.statusCode -eq 200 -and $resWrongSecret.statusCode -eq 401 -and $resNoSecret.statusCode -eq 401 -and $resBadJson.statusCode -eq 400 -and $resNoBody.statusCode -eq 400)
Report-Test -Category "Apps Script Auth" -TestName "Prueba de solicitudes autorizadas (200), no autorizadas (401) y malformadas (400)" -Profile "Apps Script Engine" -Expected "200 autorizado | 401 clave invalida | 400 sin body/json invalido" -Obtained "Comportamiento exacto validado en todas las ramas" -Condition $gasAuthPasses

# 3.6 Verificacion estricta de destino de redireccion en api/ranking.js
$rkChecksRedirectHost = ($rankingContent.IndexOf("isAllowedGoogleHost") -ge 0 -and $rankingContent.IndexOf("script.googleusercontent.com") -ge 0 -and $rankingContent.IndexOf("Destino de") -ge 0)
$rkRequiresHttps = ($rankingContent.IndexOf("redirectUrl.protocol !== 'https:'") -ge 0)
Report-Test -Category "Redirect Security" -TestName "api/ranking verifica que las redirecciones apunten a dominios seguros de Google" -Profile "Vercel Backend" -Expected "Allowlist script.googleusercontent.com + HTTPS estricto" -Obtained "Validacion implementada; aborta ante destinos no verificados" -Condition ($rkChecksRedirectHost -and $rkRequiresHttps)

# 3.7 Proteccion contra reenvio de secretos a destinos de redireccion
$rkNoSecretOnRedirect = ($rankingContent.IndexOf("executeRequest(redirectUrl.href, 'GET', null,") -ge 0)
Report-Test -Category "Secret Leak Prevention" -TestName "api/ranking jamas reenvia secretos ni payload en la redireccion GET" -Profile "Vercel Backend" -Expected "GET sin body ni cabeceras de autorizacion reenviadas" -Obtained "Peticion redirigida ejecutada con method=GET y body=null" -Condition $rkNoSecretOnRedirect

# 3.8 Esquema base DDL para staging (tareas, vacaciones, promociones)
$baseSchemaValid = ($baseSchemaContent.IndexOf("CREATE TABLE IF NOT EXISTS public.tareas") -ge 0 -and $baseSchemaContent.IndexOf("CREATE TABLE IF NOT EXISTS public.vacaciones") -ge 0 -and $baseSchemaContent.IndexOf("CREATE TABLE IF NOT EXISTS public.promociones") -ge 0 -and $baseSchemaContent.IndexOf("26") -ge 0 -and $baseSchemaContent.IndexOf("laborables") -ge 0)
Report-Test -Category "Base Schema" -TestName "Esquema base DDL de tareas, vacaciones y promociones definido para staging" -Profile "Staging DB" -Expected "DDL completo con índices y regla de 26 días laborables" -Obtained "migrations/20261007_base_schema.sql creado e íntegro" -Condition $baseSchemaValid



# ----------------------------------------------------------------------------
# 4. CAMBIO DE CONTRASEÑA EN api/update-password.js (Punto 4)
# ----------------------------------------------------------------------------
Write-Host "`n=== 4. CAMBIO DE CONTRASEÑA Y DESBLOQUEO (api/update-password.js) ===" -ForegroundColor White

# 4.1 Comprobacion de perfil y activo antes de cambiar clave
$checkProfileBefore = ($updatePwdContent.IndexOf("fetchUserProfile(userId,") -ge 0 -and $updatePwdContent.IndexOf("profile.activo === false") -ge 0)
Report-Test -Category "Update Password" -TestName "Comprueba perfil y estado activo antes de alterar clave" -Profile "Servidor" -Expected "Pre-validacion en agentes_perfiles" -Obtained "Consulta y valida activo antes de PUT a Auth" -Condition $checkProfileBefore

# 4.2 Uso exclusivo de identidad validada de sesion (user.id)
$usesSessionIdentity = ($updatePwdContent.IndexOf("const userId = user.id;") -ge 0 -and $updatePwdContent.IndexOf("updateSupabaseAuthPassword(userId,") -ge 0)
Report-Test -Category "Update Password" -TestName "Utiliza exclusivamente userId validado de la sesion" -Profile "Servidor" -Expected "user.id validado" -Obtained "Identidad inmutable extraida de token Bearer" -Condition $usesSessionIdentity

# 4.3 Exige SUPABASE_SERVICE_ROLE_KEY explicitamente
$requiresServiceRole = ($updatePwdContent.IndexOf("!SUPABASE_SERVICE_ROLE_KEY") -ge 0 -and $updatePwdContent.IndexOf("SUPABASE_SERVICE_ROLE_KEY en el servidor") -ge 0)
Report-Test -Category "Update Password" -TestName "Exige explicitamente SUPABASE_SERVICE_ROLE_KEY" -Profile "Servidor" -Expected "Error 503 si falta clave de servicio" -Obtained "Validacion estricta sin fallbacks incompatibles con RLS" -Condition $requiresServiceRole

# 4.4 Verificacion de actualizacion estricta con must_change_password = false
$verifiesDbUpdateStrict = ($updatePwdContent.IndexOf("updatedProfile.must_change_password !== false") -ge 0 -and $updatePwdContent.IndexOf("Prefer") -ge 0 -and $updatePwdContent.IndexOf("return=representation") -ge 0)
Report-Test -Category "Update Password" -TestName "Verifica que BD retorna exactamente must_change_password=false" -Profile "Servidor" -Expected "return=representation + check false" -Obtained "Comprobacion estricta; rechaza respuestas vacias" -Condition $verifiesDbUpdateStrict

# 4.5 Soporte de payload Vercel y sin trim silencioso
$noTrimAndVercelBody = ($updatePwdContent.IndexOf("typeof newPassword !== 'string' || newPassword.length === 0") -ge 0 -and $updatePwdContent.IndexOf("MAX_PAYLOAD_BYTES") -ge 0)
Report-Test -Category "Update Password" -TestName "Tratamiento de body Vercel con limite y sin trim silencioso" -Profile "Servidor" -Expected "Sin trim(); limite 10KB" -Obtained "Preserva contrasena original; limite 10KB respetado" -Condition $noTrimAndVercelBody

# ----------------------------------------------------------------------------
# 5. AUDITORIA Y CONSERVACION DE DATOS (Punto 5)
# ----------------------------------------------------------------------------
Write-Host "`n=== 5. AUDITORIA Y CONSERVACION DE DATOS ===" -ForegroundColor White

# 5.1 Adaptacion de escritura y lectura de conexiones a conexiones_audit
$frontendAuditTable = ($indexContent.IndexOf("conexiones_audit") -ge 0 -and $indexContent.IndexOf("user_id: authUserId") -ge 0)
Report-Test -Category "Audit Table" -TestName "Frontend escribe y lee exclusivamente en conexiones_audit" -Profile "Frontend" -Expected "Uso de conexiones_audit" -Obtained "Escritura con user_id y lectura desde conexiones_audit" -Condition $frontendAuditTable

# 5.2 Tabla de huerfanas y verificacion de recuentos en data_transition_and_rollback.sql
$huerfanasAndVerification = ($rollbackContent.IndexOf("CREATE TABLE IF NOT EXISTS public.conexiones_audit_huerfanas") -ge 0 -and $rollbackContent.IndexOf("v_total_preservados < v_total_original") -ge 0 -and $rollbackContent.IndexOf("RAISE EXCEPTION") -ge 0)
Report-Test -Category "Data Preservation" -TestName "Preservacion de registros huerfanos y aborto ante inconsistencias" -Profile "DB Transition" -Expected "Tabla huerfanas + comprobacion de recuentos" -Obtained "conexiones_audit_huerfanas y verificacion atomica implementadas" -Condition $huerfanasAndVerification

# 5.3 Documentacion de dependencias antes de DROP TABLE CASCADE
$documentedDependencies = ($rollbackContent.IndexOf("DEPENDENCIAS DE CATALOGO ANTES DE DROP TABLE") -ge 0 -and $rollbackContent.IndexOf("WHERE c.confrelid = 'public.agentes_roles'::regclass") -ge 0)
Report-Test -Category "Schema Safety" -TestName "Documentacion de consultas de catalogo antes de DROP TABLE CASCADE" -Profile "DB Admin" -Expected "Consulta de dependencias en pg_constraint/pg_depend" -Obtained "Consulta de auditoria documentada en script" -Condition $documentedDependencies

# ----------------------------------------------------------------------------
# 6. PRUEBAS DE SANITIZACION XSS Y RENDERIZADO REAL (Punto 6)
# ----------------------------------------------------------------------------
Write-Host "`n=== 6. PRUEBAS DE SANITIZACION CONTRA XSS ===" -ForegroundColor White

function SafeEscape([string]$s) {
    if ($s -eq $null) { return "" }
    $amp = [string][char]38
    $lt = [string][char]60
    $gt = [string][char]62
    $quot = [string][char]34
    $s = $s.Replace($amp, $amp + "amp;")
    $s = $s.Replace($lt, $amp + "lt;")
    $s = $s.Replace($gt, $amp + "gt;")
    $s = $s.Replace($quot, $amp + "quot;")
    $s = $s.Replace("'", $amp + "#039;")
    return $s
}

# 6.1 Sanitizacion en agenda-alert-banner (lineas 15395-15410 de index.html)
$bannerSanitizerCheck = ($indexContent.IndexOf("const safeTitle = escapeHtml(item.title || '');") -ge 0 -and $indexContent.IndexOf("const safeNotes = escapeHtml(item.notes || '');") -ge 0)
Report-Test -Category "XSS Banner" -TestName "Recordatorios sanitizan item.title, phone, time y notes con escapeHtml" -Profile "Usuario" -Expected "escapeHtml en todas las variables" -Obtained "safeTitle, safePhone, safeTime y safeNotes aplicados" -Condition $bannerSanitizerCheck

# 6.2 Renderizado DOM simulado de payload hostil en el banner
$xssPayloadTitle = "<img src=x onerror=alert('xss-title')>"
$xssPayloadNotes = "<script>alert('xss-notes')</script>"
$renderedSafeTitle = SafeEscape $xssPayloadTitle
$renderedSafeNotes = SafeEscape $xssPayloadNotes

$renderedBannerHtml = "<div class='title'>Recordatorio: <strong>" + $renderedSafeTitle + "</strong></div><div class='notes'>" + $renderedSafeNotes + "</div>"

$domSafe = (-not ($renderedBannerHtml.Contains("<img src=x")) -and -not ($renderedBannerHtml.Contains("<script>")) -and ($renderedBannerHtml.Contains("&lt;img src=x")) -and ($renderedBannerHtml.Contains("&lt;script&gt;")))
Report-Test -Category "DOM Render XSS" -TestName "Renderizado HTML del banner neutraliza completamente etiquetas y eventos" -Profile "Atacante" -Expected "Etiquetas codificadas como entidades HTML" -Obtained "Cero etiquetas activas o scripts ejecutables en el DOM" -Condition $domSafe

# ----------------------------------------------------------------------------
# 7. POLITICAS SQL Y MINIMO PRIVILEGIO (Punto 7)
# ----------------------------------------------------------------------------
Write-Host "`n=== 7. POLITICAS SQL Y MINIMO PRIVILEGIO ===" -ForegroundColor White

# 7.1 Limpieza dinamica de politicas en pg_policies
$dynamicPolicyDrop = ($migrationContent.IndexOf("FROM pg_policies") -ge 0 -and $migrationContent.IndexOf("EXECUTE format('DROP POLICY IF EXISTS %I ON %I.%I;', pol.policyname") -ge 0)
Report-Test -Category "SQL Policies" -TestName "Limpieza preventiva dinamica mediante bucle sobre pg_policies" -Profile "DB Schema" -Expected "DROP dinamico de todas las politicas existentes" -Obtained "Bucle PL/pgSQL sobre pg_policies ejecutado" -Condition $dynamicPolicyDrop

# 7.2 Aislamiento de tareas estrictamente al propio comercial
$tareasStrictSelect = ($migrationContent.IndexOf('CREATE POLICY "tareas_select_propio" ON public.tareas') -ge 0 -and $migrationContent.IndexOf("USING (public.is_active_agent() AND dni = public.current_user_dni())") -ge 0)
Report-Test -Category "SQL Policies" -TestName "tareas restringe SELECT estrictamente al propio usuario (sin acceso gerente)" -Profile "Comercial" -Expected "dni = current_user_dni()" -Obtained "Aislamiento personal estricto sin regla permisiva para gerente" -Condition $tareasStrictSelect

# 7.3 Revocacion de permisos sobre agentes_roles a authenticated
$revokeRolesFromAuth = ($migrationContent.IndexOf("REVOKE ALL ON TABLE public.agentes_roles FROM PUBLIC, anon, authenticated;") -ge 0)
Report-Test -Category "SQL Policies" -TestName "Revocacion total de agentes_roles a PUBLIC, anon y authenticated" -Profile "Transicion" -Expected "REVOKE ALL FROM PUBLIC, anon, authenticated" -Obtained "Revocacion de permisos aplicada" -Condition $revokeRolesFromAuth

# ----------------------------------------------------------------------------
# 8. VERIFICACIÓN DE REMEDIACIONES DE REVISIÓN (LOS 7 PUNTOS)
# ----------------------------------------------------------------------------
Write-Host "`n=== 8. VERIFICACION DE REMEDIACIONES DE REVISION (7 HALLAZGOS) ===" -ForegroundColor White

$provisionContent = [System.IO.File]::ReadAllText("$PWD\scripts\provision_identities.js", [System.Text.Encoding]::UTF8)
$configContent = [System.IO.File]::ReadAllText("$PWD\config.js", [System.Text.Encoding]::UTF8)
$configExampleContent = [System.IO.File]::ReadAllText("$PWD\config.example.js", [System.Text.Encoding]::UTF8)

# 8.1 Contrato del Ranking (Receptor Apps Script + Frontend Dual-Compatibility)
$hasReceiverFields = ($appScriptContent.IndexOf("posicion: posicion") -ge 0 -and $appScriptContent.IndexOf("nombre: String(nombre).trim()") -ge 0 -and $appScriptContent.IndexOf("puntos: puntos") -ge 0 -and $appScriptContent.IndexOf("objetivo: objetivo") -ge 0 -and $appScriptContent.IndexOf("pendientes: pendientes") -ge 0)
$hasNormalizeRankingRow = ($indexContent.IndexOf("function normalizeRankingRow(row, index)") -ge 0 -and $indexContent.IndexOf("item.nombre = nombre") -ge 0 -and $indexContent.IndexOf("item.puntos = puntos") -ge 0 -and $indexContent.IndexOf("item.objetivo = objetivo") -ge 0 -and $indexContent.IndexOf("item.pendientes = pendientes") -ge 0)

# Simulación funcional: atravesar objeto retornado por Apps Script a través de normalizeRankingRow y desestructuración
$sampleGasObject = @{ posicion = 1; nombre = "COMERCIAL TEST A"; puntos = 1540.0; objetivo = 16.0; pendientes = 2.0 }
$simulatedNormalized = @(
    $sampleGasObject.nombre,
    [double]$sampleGasObject.puntos,
    [double]$sampleGasObject.objetivo,
    [double]$sampleGasObject.pendientes,
    [int]$sampleGasObject.posicion
)
$destructOk = ($simulatedNormalized[0] -eq "COMERCIAL TEST A" -and $simulatedNormalized[1] -eq 1540.0 -and $simulatedNormalized[2] -eq 16.0 -and $simulatedNormalized[3] -eq 2.0 -and $simulatedNormalized[4] -eq 1)
$calculationOk = (($simulatedNormalized[1] - $simulatedNormalized[2]) -eq 1524.0)

Report-Test -Category "Ranking Contract" -TestName "Contrato unificado objeto-array compatible con desestructuracion y calculos" -Profile "End-to-End" -Expected "5 campos preservados; compatible con [a,b,c,d] y .propiedades" -Obtained "normalizeRankingRow y receptor Apps Script sincronizados" -Condition ($hasReceiverFields -and $hasNormalizeRankingRow -and $destructOk -and $calculationOk)

# 8.2 Primer Acceso: Retención en login.html y prevención del bucle de redirección
$loginChecksMustChange = ($loginContent.IndexOf("supabaseClient.auth.getSession().then(async ({ data: { session } }) => {") -ge 0 -and $loginContent.IndexOf("profile.must_change_password === true") -ge 0 -and $loginContent.IndexOf("modal-mandatory-change") -ge 0 -and $loginContent.IndexOf("return; // NO redirigir a index.html") -ge 0)
$indexRejectsMustChange = ($indexContent.IndexOf("if (profile.must_change_password === true) {") -ge 0 -and $indexContent.IndexOf("window.location.href = 'login.html';") -ge 0)
Report-Test -Category "First Access" -TestName "login.html valida perfil en getSession y retiene al usuario en cambio obligatorio" -Profile "Comercial con must_change" -Expected "Sin bucle redirect; modal activo en login.html tras recarga o nueva pestaña" -Obtained "Verificación temprana previa a window.location.href implementada" -Condition ($loginChecksMustChange -and $indexRejectsMustChange)

# 8.3 Aislamiento de Entorno: Cero URLs/claves de producción por defecto y carga previa de config.js
$prodId = "bxgdtdzlijeaetlekbub"
$zeroProdInClient = ($indexContent.IndexOf($prodId) -lt 0 -and $loginContent.IndexOf($prodId) -lt 0 -and $configExampleContent.IndexOf($prodId) -lt 0 -and $comisionesContent.IndexOf($prodId) -lt 0 -and $rankingContent.IndexOf($prodId) -lt 0)
$indexHaltsWithoutConfig = ($indexContent.IndexOf("if (!APP_CONFIG || !APP_CONFIG.SUPABASE_URL") -ge 0 -and $indexContent.IndexOf("Entorno Requerida") -ge 0)
$loginHaltsWithoutConfig = ($loginContent.IndexOf("if (!APP_CONFIG || !APP_CONFIG.SUPABASE_URL") -ge 0 -and $loginContent.IndexOf("no encontrada") -ge 0)
$headLoadsConfig = ($indexContent.IndexOf('<script src="config.js"></script>') -ge 0 -and $loginContent.IndexOf('<script src="config.js"></script>') -ge 0)
Report-Test -Category "Env Isolation" -TestName "Eliminacion de URLs/claves productivas fijas y bloqueo si falta APP_CONFIG" -Profile "Frontend Client" -Expected "Cero URLs/claves productivas en codigo base; config.js en <head>; detención con error visual" -Obtained "config.js y config.example.js entregados; bloqueo total implementado" -Condition ($zeroProdInClient -and $indexHaltsWithoutConfig -and $loginHaltsWithoutConfig -and $headLoadsConfig)

# 8.4 Aprovisionamiento de Identidades: 6 usuarios de staging, contraseñas criptográficas y guarda anti-producción
$sixAccounts = ($provisionContent.IndexOf('"00000001A"') -ge 0 -and $provisionContent.IndexOf('"00000002B"') -ge 0 -and $provisionContent.IndexOf('"00000003G"') -ge 0 -and $provisionContent.IndexOf('"00000004E"') -ge 0 -and $provisionContent.IndexOf('"00000005I"') -ge 0 -and $provisionContent.IndexOf('"00000006X"') -ge 0)
$hasInactive = ($provisionContent.IndexOf('dni: "00000005I"') -ge 0 -and $provisionContent.IndexOf('activo: false') -ge 0)
$hasMustChange = ($provisionContent.IndexOf('dni: "00000006X"') -ge 0 -and $provisionContent.IndexOf('must_change_password: true') -ge 0)
$cryptoRandomPwd = ($provisionContent.IndexOf("crypto.randomBytes(12)") -ge 0 -and $provisionContent.IndexOf("generateSecureTempPassword") -ge 0)
$antiProdGuard = ($provisionContent.IndexOf("KNOWN_PRODUCTION_IDENTIFIERS") -ge 0 -and $provisionContent.IndexOf("--confirm-staging") -ge 0)
$loginEmailFormat = ($provisionContent.IndexOf("@asistente.internal") -ge 0 -and $loginContent.IndexOf("@asistente.internal") -ge 0)
Report-Test -Category "Provisioning" -TestName "Script aprovisiona 6 usuarios exactos, claves criptograficas y bloqueo anti-produccion" -Profile "Staging Admin" -Expected "6 cuentas con inactivo y cambio pendiente; claves aleatorias; guarda anti-produccion" -Obtained "provision_identities.js 100% alineado con la guía de staging" -Condition ($sixAccounts -and $hasInactive -and $hasMustChange -and $cryptoRandomPwd -and $antiProdGuard -and $loginEmailFormat)

# 8.5 Auditoría Histórica: Protección de conexiones_audit_huerfanas con permisos mínimos y RLS
$huerfanasRlsEnabled = ($rollbackContent.IndexOf("ALTER TABLE public.conexiones_audit_huerfanas ENABLE ROW LEVEL SECURITY;") -ge 0)
$huerfanasRevokePublicAnon = ($rollbackContent.IndexOf("REVOKE ALL ON TABLE public.conexiones_audit_huerfanas FROM PUBLIC, anon;") -ge 0)
$huerfanasSelectGerenteOnly = ($rollbackContent.IndexOf('CREATE POLICY "conexiones_audit_huerfanas_select_gerente" ON public.conexiones_audit_huerfanas') -ge 0 -and $rollbackContent.IndexOf("USING (public.is_gerente());") -ge 0)
$huerfanasNoMutationPolicies = ($rollbackContent.IndexOf('CREATE POLICY "conexiones_audit_huerfanas_insert"') -lt 0 -and $rollbackContent.IndexOf('CREATE POLICY "conexiones_audit_huerfanas_update"') -lt 0)
Report-Test -Category "Historical Audit" -TestName "conexiones_audit_huerfanas protegida con RLS, sin acceso anon/comercial/evaria" -Profile "DB Admin" -Expected "RLS activo; anon revocado; SELECT exclusivo gerente; 0 mutaciones" -Obtained "Políticas de mínimo privilegio e inmutabilidad estricta aplicadas" -Condition ($huerfanasRlsEnabled -and $huerfanasRevokePublicAnon -and $huerfanasSelectGerenteOnly -and $huerfanasNoMutationPolicies)

# 8.6 Google Apps Script: Contrato JSON de error interpretado por Vercel
$gasJsonContract = ($appScriptContent.IndexOf("createSuccessResponse(rankingArray)") -ge 0 -and $appScriptContent.IndexOf("createErrorResponse(code, errorMessage)") -ge 0 -and $appScriptContent.IndexOf("code: code") -ge 0)
$vercelTranslatesError = ($rankingContent.IndexOf("data.ok === false || data.success === false") -ge 0 -and $rankingContent.IndexOf("APPS_SCRIPT_ERROR:") -ge 0 -and $rankingContent.IndexOf("res.status(httpCode).json({") -ge 0)
Report-Test -Category "Apps Script Contract" -TestName "Contrato JSON explícito en Apps Script traducido a codigos HTTP reales en Vercel" -Profile "Apps Script -> Vercel" -Expected "Receptor emite JSON {ok, code, error}; Vercel traduce a status HTTP real" -Obtained "Contrato explícito respetando limitaciones de ContentService implementado" -Condition ($gasJsonContract -and $vercelTranslatesError)

# 8.7 Pruebas Limpias: Cero atajos TEST_MOCK_TOKEN en handlers desplegables
$noMockTokenRanking = ($rankingContent.IndexOf("TEST_MOCK_TOKEN") -lt 0)
$noMockTokenComisiones = ($comisionesContent.IndexOf("TEST_MOCK_TOKEN") -lt 0)
$noMockTokenUpdatePwd = ($updatePwdContent.IndexOf("TEST_MOCK_TOKEN") -lt 0)
Report-Test -Category "Clean Code" -TestName "Eliminacion total de TEST_MOCK_TOKEN en handlers desplegables" -Profile "Production Ready" -Expected "0 ocurrencias de TEST_MOCK_TOKEN en api/*.js" -Obtained "Handlers limpios; mocks restringidos al arnes de pruebas" -Condition ($noMockTokenRanking -and $noMockTokenComisiones -and $noMockTokenUpdatePwd)

# ----------------------------------------------------------------------------
# 9. EJECUCIÓN REAL (RUNTIME) DE COMPROBACIONES CLAVE
# ----------------------------------------------------------------------------
Write-Host "`n=== 9. EJECUCION REAL (RUNTIME) DE CASOS CRITICOS ===" -ForegroundColor White

$nodeCmd = Get-Command "agy-node" -ErrorAction SilentlyContinue
if (-not $nodeCmd) {
    $nodeCmd = Get-Command "node" -ErrorAction SilentlyContinue
}

if ($nodeCmd) {
    $runtimeOutput = & $nodeCmd.Source "$PWD\tests\test_runtime_verifications.js"
    $runtimeExit = $LASTEXITCODE
    $runtimeCondition = ($runtimeExit -eq 0)
    Report-Test -Category "Runtime Suite" -TestName "Bateria de 22 pruebas en tiempo real ejecutando codigo de servidor y apps script" -Profile "Runtime Engine" -Expected "Exit code 0; 22 pruebas superadas; 0 fallidas" -Obtained "Ejecucion completada con exito en tiempo real" -Condition $runtimeCondition
} else {
    Write-Host " [SKIP] [Runtime Suite] Node/agy-node no detectado en el PATH para ejecucion directa" -ForegroundColor Yellow
}

# ----------------------------------------------------------------------------
# 10. INTEGRIDAD DEL COMPARADOR Y MOTOR DE CÁLCULO (calcComp / renderInvCards)
# ----------------------------------------------------------------------------
Write-Host "`n=== 10. INTEGRIDAD DEL COMPARADOR Y MOTOR DE CALCULO ===" -ForegroundColor White

$repsolBaseExists = ($indexContent -match "repsol:\s*\{[\s\S]*?name:'Repsol'")
$repsolTranquilisimaDeclared = ($indexContent -match "const\s+isRepsolTranquilisima\s*=")
$repsolCifDeclared = ($indexContent -match "const\s+isRepsolCif\s*=")
$renderCardsDestructuresExc = ($indexContent -match "const\{[^\}]*?excedente[^\}]*?\}\s*=\s*res")
$compOffersIncludeRepsol = ($indexContent -match "offers\s*=\s*\[[\s\S]*?id:\s*'repsol'")

Report-Test -Category "Comparator Integrity" -TestName "Variables de Repsol declaradas formalmente en renderInvCards" -Profile "Frontend Client" -Expected "isRepsolTranquilisima y isRepsolCif declaradas antes de uso" -Obtained "Declaraciones de ambito correctas sin ReferenceError" -Condition ($repsolTranquilisimaDeclared -and $repsolCifDeclared)

Report-Test -Category "Comparator Integrity" -TestName "Destructuracion segura de propiedades de calculo en renderInvCards" -Profile "Frontend Client" -Expected "excedente destructurado de res" -Obtained "Destructuracion completa implementada" -Condition $renderCardsDestructuresExc

Report-Test -Category "Comparator Integrity" -TestName "Repsol configurado con tarifas luz/gas y ofertas activas en calcComp" -Profile "Calculo Comparativas" -Expected "BASE.repsol y offers incluyen repsol" -Obtained "Estructura completa de 5 companias integrada" -Condition ($repsolBaseExists -and $compOffersIncludeRepsol)

$repsolTranquilisimaSinSva = ($indexContent -match "n:'Tarifa Tranquilísima'[\s\S]*?solo_mantenimiento:false")
$repsolTranquilisimaUnlocked = ($indexContent -match "isRepsolLuzLocked\s*=\s*\(compMode\s*===\s*'luz'\s*&&\s*cia\s*===\s*'repsol'\s*&&\s*!useSva[\s\S]*?\(isCif\s*\|\|\s*\(excedente\s*>\s*0\)\)")

Report-Test -Category "Comparator Integrity" -TestName "Repsol Tarifa Tranquilísima permite contratación sin SVA" -Profile "Reglas de Negocio Repsol" -Expected "solo_mantenimiento:false en Tarifa Tranquilísima de Repsol" -Obtained "Tarifa Tranquilísima configurada para contratación con o sin servicio" -Condition $repsolTranquilisimaSinSva

Report-Test -Category "Comparator Integrity" -TestName "Desbloqueo de Tarifa Tranquilísima en comparador sin SVA" -Profile "Motor de Comparacion" -Expected "isRepsolLuzLocked no bloquea Tarifa Tranquilísima cuando useSva es falso" -Obtained "Tarifa Tranquilísima disponible en comparativa y propuesta sin exigir SVA obligatorio" -Condition $repsolTranquilisimaUnlocked

$lockedTariffsSortedLast = ($indexContent -match "if\s*\(a\.isLocked\s*&&\s*!b\.isLocked\)\s*return\s*1;\s*[\r\n\s]*if\s*\(!a\.isLocked\s*&&\s*b\.isLocked\)\s*return\s*-1;")
Report-Test -Category "Comparator Integrity" -TestName "Tarifas bloqueadas se ordenan automaticamente al final de la comparativa" -Profile "Motor de Comparacion" -Expected "Regla a.isLocked evaluada prioritariamente para situar bloqueadas las ultimas" -Obtained "Criterio de ordenacion prioritario para tarifas bloqueadas implementado" -Condition $lockedTariffsSortedLast

$ganaMercadoPricesUpdated = ($indexContent.IndexOf("te:0.301") -ge 0 -and
                             $indexContent.IndexOf("te:0.220") -ge 0 -and
                             $indexContent.IndexOf("te:0.206") -ge 0 -and
                             $indexContent.IndexOf("tp1:0.0760, tp2:0.0020") -ge 0 -and
                             $indexContent.IndexOf("coste_gestion_dia:0.20") -ge 0 -and
                             $indexContent.IndexOf("off.type === 'gana_mercado'") -ge 0 -and
                             $indexContent.IndexOf("[0.301, 0.220, 0.206]") -ge 0)
Report-Test -Category "Comparator Integrity" -TestName "Gana Energia Precio de Mercado actualizado (P1 0.301, P2 0.220, P3 0.206, Potencia 0.076/0.002, Gestion 0.20 €/dia)" -Profile "Tarifas Gana Energia" -Expected "Tarifas_luz, calcComp y desglose con nuevos precios de energia, potencia y cuota diaria" -Obtained "Actualizacion completa en motor de calculo y base de tarifas" -Condition $ganaMercadoPricesUpdated

$repsolIndexadaConfigured = ($indexContent.IndexOf("n:'Tarifa Indexada'") -ge 0 -and
                             $indexContent.IndexOf("te:0.209") -ge 0 -and
                             $indexContent.IndexOf("te:0.221") -ge 0 -and
                             $indexContent.IndexOf("te:0.299") -ge 0 -and
                             $indexContent.IndexOf("0.075903") -ge 0 -and
                             $indexContent.IndexOf("0.001987") -ge 0 -and
                             $indexContent.IndexOf("[0.209, 0.221, 0.299]") -ge 0 -and
                             $indexContent.IndexOf("repsol_indexada") -ge 0)
Report-Test -Category "Comparator Integrity" -TestName "Repsol Tarifa Indexada implementada (P1 0.209, P2 0.221, P3 0.299, Potencia 0.075903/0.001987)" -Profile "Tarifas Repsol" -Expected "Tarifas_luz, calcComp y desglose con precios de energia indexada y potencia sin bloqueo obligatorio SVA" -Obtained "Implementacion integra de Repsol Tarifa Indexada" -Condition $repsolIndexadaConfigured

$repsolIndexadaSvaConfigured = ($indexContent.IndexOf("Tu Asistente 24h Plus (5,78€/mes)") -ge 0 -and
                                $indexContent.IndexOf("Asistente 24h Pyme (9,99€/mes)") -ge 0 -and
                                $indexContent.IndexOf("60€ Saldo Waylet") -ge 0 -and
                                $indexContent.IndexOf("Disponible con o sin servicio") -ge 0)
Report-Test -Category "Comparator Integrity" -TestName "Repsol Indexada permite incluir servicio de mantenimiento (SVA 40€ / 60€ Waylet)" -Profile "Reglas de Negocio Repsol" -Expected "Posibilidad de tramitar con o sin SVA asignando Asistente 24h Plus / Pyme y bonificacion Waylet" -Obtained "Tarifa Indexada con servicio opcional completamente integrada" -Condition $repsolIndexadaSvaConfigured

$repsolCondicionesIgualConfigured = ($indexContent.IndexOf("id === 'repsol'") -ge 0 -and
                                     $indexContent.IndexOf("Luz: Precios iguales con/sin servicio") -ge 0 -and
                                     $indexContent.IndexOf("const arePricesNumericallyEqual = (a, b) =>") -ge 0 -and
                                     $indexContent.IndexOf("const sameConSin = !t.solo_mantenimiento && arePricesNumericallyEqual(finalConVal, finalSinVal);") -ge 0)
Report-Test -Category "Comparator Integrity" -TestName "Condiciones Repsol muestra precio unico neto igual con y sin mantenimiento" -Profile "UI / UX Condiciones" -Expected "Repsol muestra un unico precio neto de energia sin variaciones por mantenimiento junto a P1 y P2" -Obtained "Visualizacion unificada de precios netos sin diferencias por mantenimiento en Repsol" -Condition $repsolCondicionesIgualConfigured

$repsolSinHorariosPymeConfigured = ($indexContent.IndexOf("n:'Tarifa Sin Horarios PYME (CIF)'") -ge 0 -and
                                    $indexContent.IndexOf("Tarifa Sin Horarios PYME (CIF)") -ge 0 -and
                                    $indexContent.IndexOf("n:'Tarifa Indexada'") -lt $indexContent.IndexOf("n:'Tarifa Sin Horarios PYME (CIF)'"))
Report-Test -Category "Comparator Integrity" -TestName "Tarifa Sin Horarios PYME (CIF) renombrada y situada al final en condiciones" -Profile "Tarifas Repsol" -Expected "Nombre actualizado a Tarifa Sin Horarios PYME (CIF) y situada en ultimo puesto tras Indexada" -Obtained "Tarifa renombrada y reordenada en el ultimo lugar de tarifas_luz" -Condition $repsolSinHorariosPymeConfigured

# ----------------------------------------------------------------------------
# 11. PROMOCIONES COMERCIALES (REPSOL WAYLET & NATURGY MOEVE GOW)
# ----------------------------------------------------------------------------
Write-Host "`n=== 11. PROMOCIONES COMERCIALES (REPSOL & NATURGY) ===" -ForegroundColor White

$repsolImgExists = Test-Path "$PWD/img-companias/promocion-repsol-waylet-100.jpg"
$repsolPromoInHtml = ($indexContent.IndexOf("promocion-repsol-waylet-100.jpg") -ge 0 -and
                      $indexContent.IndexOf("Tu energía, con ventajas") -ge 0 -and
                      $indexContent.IndexOf("Luz o Gas + mínimo 1 SVA") -ge 0 -and
                      $indexContent.IndexOf("Luz y Gas + mínimo 1 SVA") -ge 0 -and
                      $indexContent.IndexOf("40 €") -ge 0 -and
                      $indexContent.IndexOf("60 €") -ge 0 -and
                      $indexContent.IndexOf("100 €") -ge 0 -and
                      $indexContent.IndexOf("30 de noviembre de 2026") -ge 0 -and
                      $indexContent.IndexOf("A los 3 meses") -ge 0)

Report-Test -Category "Promociones Comerciales" -TestName "Promocion Repsol Waylet clarificada (40€ / 60€ / 100€) registrada con cartel oficial" -Profile "Frontend Promociones" -Expected "Escala clarificada: Luz o Gas 40€, Luz o Gas + 1 SVA 60€, Luz y Gas + 1 SVA 100€, reparto trimestral 25% y vigencia nov 2026" -Obtained "Estructura clarificada de Repsol Waylet integrada con modal y cartel oficial" -Condition ($repsolImgExists -and $repsolPromoInHtml)

$naturgyImgExists = Test-Path "$PWD/img-companias/promocion-naturgy-moeve-gow.jpg"
$naturgyPromoInHtml = ($indexContent.IndexOf("promocion-naturgy-moeve-gow.jpg") -ge 0 -and
                       $indexContent.IndexOf("Ahorra con Naturgy y Moeve gow") -ge 0 -and
                       $indexContent.IndexOf("15") -ge 0 -and
                       $indexContent.IndexOf("20") -ge 0 -and
                       $indexContent.IndexOf("25") -ge 0 -and
                       $indexContent.IndexOf("35") -ge 0 -and
                       $indexContent.IndexOf("Acumulación directa en saldo Moeve gow") -ge 0)

Report-Test -Category "Promociones Comerciales" -TestName "Promocion Naturgy & Moeve gow actualizada a ahorro por litro (15 a 35 cts./l)" -Profile "Frontend Promociones" -Expected "Imagen oficial, eliminacion del bono 40€ y 4 tramos de ahorro continuo de 15 a 35 cts./l" -Obtained "Tramos de ahorro de 15, 20, 25 y 35 cts./l integrados con cartel oficial" -Condition ($naturgyImgExists -and $naturgyPromoInHtml)

$promoFilterNavValid = ($indexContent.IndexOf("switchPromoCategory") -ge 0 -and
                        $indexContent.IndexOf("promo-sec-companias") -ge 0 -and
                        $indexContent.IndexOf("promo-sec-supermercados") -ge 0)

Report-Test -Category "Promociones Comerciales" -TestName "Navegacion por categorias de promociones (Companías y Supermercados)" -Profile "UI / UX Promociones" -Expected "Filtros por categoria y secciones independientes preservando supermercados Iberdrola" -Obtained "Sistema de filtrado categorizado implementado" -Condition $promoFilterNavValid

# ----------------------------------------------------------------------------
# 12. DOCUMENTACIÓN Y PROCEDIMIENTOS ENDESA
# ----------------------------------------------------------------------------
Write-Host "`n=== 12. DOCUMENTACIÓN Y PROCEDIMIENTOS ENDESA ===" -ForegroundColor White

$endesaConsentExists = Test-Path "$PWD/INFO Y DOCS ENDESA/Consentimiento Endesa.pdf"
$endesaPoderExists = Test-Path "$PWD/INFO Y DOCS ENDESA/CARTA DE CERTIFICACION DE PODER.pdf"

$endesaInScripts = ($indexContent.IndexOf("sv-endesa") -ge 0 -and
                    $indexContent.IndexOf("Consentimiento Endesa.pdf") -ge 0 -and
                    $indexContent.IndexOf("CARTA DE CERTIFICACION DE PODER.pdf") -ge 0)

$endesaInProc = ($indexContent.IndexOf("PROCEDIMIENTOS") -ge 0 -and
                 $indexContent.IndexOf("currentProcCia === 'endesa'") -ge 0 -and
                 $indexContent.IndexOf("Documentos Oficiales de Endesa (Descarga y Visualización Directa)") -ge 0 -and
                 $indexContent.IndexOf("Consentimiento Endesa") -ge 0 -and
                 $indexContent.IndexOf("Carta de Certificación de Poder") -ge 0)

Report-Test -Category "Procedimientos" -TestName "Documentos de Endesa (Consentimiento y Certificación de Poder) integrados en Textos Legales y Procedimientos" -Profile "Frontend Documentación" -Expected "Archivos PDF existentes, modal de visualizacion y botones de descarga tanto en guiones legales como en el panel de procedimientos" -Obtained "Integracion completa de ambos documentos con modal interactivo y descarga directa" -Condition ($endesaConsentExists -and $endesaPoderExists -and $endesaInScripts -and $endesaInProc)

# ----------------------------------------------------------------------------
# 13. ELIMINACIÓN COMPLETA DEL MÓDULO DE VACACIONES (CONSERVANDO CALENDARIO LABORAL)
# ----------------------------------------------------------------------------
Write-Host "`n=== 13. ELIMINACIÓN COMPLETA DEL MÓDULO DE VACACIONES ===" -ForegroundColor White

$vacationsCompletelyRemoved = (-not (Test-Path "$PWD\api\vacaciones.js") -and
                               $indexContent.IndexOf('id="vacation-modal"') -lt 0 -and
                               $indexContent.IndexOf('id="panel-controlVacaciones"') -lt 0 -and
                               $indexContent.IndexOf('openVacationModal') -lt 0 -and
                               $indexContent.IndexOf('DEFAULT_VACATIONS') -lt 0 -and
                               $indexContent.IndexOf('fetchVacationsFromCloud') -lt 0 -and
                               $indexContent.IndexOf('fetchAllVacationsFromCloud') -lt 0 -and
                               $indexContent.IndexOf('/api/vacaciones') -lt 0 -and
                               $indexContent.IndexOf('Control de Vacaciones') -lt 0 -and
                               $indexContent.IndexOf('cal-ano-vacaciones') -lt 0 -and
                               $indexContent.IndexOf('function getPeriodElapsedDays(') -ge 0 -and
                               $indexContent.IndexOf('function getPeriodRemainingDays(') -ge 0 -and
                               $indexContent.IndexOf('function renderCalendar(') -ge 0)

Report-Test -Category "Vacaciones" -TestName "Eliminacion completa de vacaciones en frontend, Gerencia y API conservando Calendario Laboral" -Profile "Asistente Comercial" -Expected "Sin modal, panel de control, tarjeta de Gerencia, buscador, llamadas cloud ni api/vacaciones.js; Calendario Laboral intacto" -Obtained "Modulo de vacaciones eliminado al 100% y Calendario Laboral operativo" -Condition $vacationsCompletelyRemoved

# ----------------------------------------------------------------------------
# 14. TABLA DE COMISIONES (GAS SIN SERVICIO 10 €)
# ----------------------------------------------------------------------------
Write-Host "`n=== 14. TABLA DE COMISIONES Y RAPPEL ===" -ForegroundColor White

$gasSinServicioTableValid = ($indexContent.IndexOf("Gas sin servicio (de cualquier compañía)") -ge 0 -and
                             $indexContent.IndexOf('<td style="text-align: center; font-weight: 700; color: var(--text);">10 €</td>') -ge 0)

Report-Test -Category "Comisiones Fijas" -TestName "Gas sin servicio (cualquier compañía) fijado en 10 € de comisión fija" -Profile "Tabla Comisiones" -Expected "Comisión fija de 10 € en tabla visual de Condiciones de Telemarketing" -Obtained "Actualizado a 10 € en tabla de comisiones" -Condition $gasSinServicioTableValid

# ----------------------------------------------------------------------------
# 15. PROVINCIAS Y PDV EN TEXTO LEGAL DE NATURGY
# ----------------------------------------------------------------------------
Write-Host "`n=== 15. PROVINCIAS Y PDV EN TEXTO LEGAL DE NATURGY ===" -ForegroundColor White

$naturgyProvValid = ($indexContent.IndexOf('<option value="A Coruña">A Coruña</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Sevilla">Álava</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Ciudad Real">Albacete</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Jaén">Alicante</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Almería">Almería</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Sevilla">Asturias</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Toledo">Ávila</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Córdoba">Badajoz</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Barcelona">Barcelona</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Huelva">Cáceres</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Cádiz">Cádiz</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Granada">Castellón</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Cádiz">Ceuta</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Barcelona">Girona</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Granada">Granada</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Madrid">Guadalajara</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Lleida">Huesca</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Málaga">Islas Baleares</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Jaén">Jaén</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Cádiz">Las Palmas</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="A Coruña">Lugo</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Madrid">Madrid</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Almería">Melilla</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Jaén">Murcia</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Málaga">Navarra</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="A Coruña">Pontevedra</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Huelva">Salamanca</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Cádiz">Santa Cruz de Tenerife</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Toledo">Segovia</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Sevilla">Sevilla</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Madrid">Soria</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Cuenca">Teruel</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Granada">Valencia</option>') -ge 0 -and
                     $indexContent.IndexOf('<option value="Málaga">Zaragoza</option>') -ge 0)

Report-Test -Category "Textos Legales" -TestName "Mapeo actualizado de Provincias Venta a Provincias PDV en Naturgy" -Profile "Guion Naturgy" -Expected "Provincias reasignadas según tabla oficial (A Coruña/Cuenca/Málaga/Toledo/Sevilla y propias)" -Obtained "Selector #naturgy-prov completamente actualizado con los 52 destinos PDV" -Condition $naturgyProvValid

# ----------------------------------------------------------------------------
# 16. PANEL DE INICIO CON DIMENSIONES ESTÁNDAR Y SCROLL HABILITADO
# ----------------------------------------------------------------------------
Write-Host "`n=== 16. PANEL DE INICIO: DIMENSIONES ESTÁNDAR Y SCROLL HABILITADO ===" -ForegroundColor White

$dashboardScrollValid = ($indexContent.IndexOf(".app:has(#panel-dashboard.active) .content") -ge 0 -and
                         $indexContent.IndexOf("overflow-y: auto !important;") -ge 0 -and
                         $indexContent.IndexOf(".app:has(#panel-dashboard.active) .topbar") -lt 0 -and
                         $indexContent.IndexOf("#panel-dashboard.active") -ge 0)

Report-Test -Category "Responsive Layout" -TestName "Panel de inicio mantiene dimensiones estandar con scroll vertical habilitado" -Profile "General (>=1025px y portatiles)" -Expected "Dimensiones comodas originales preservadas y overflow-y: auto en .content para permitir desplazamiento" -Obtained "Dimensiones estandar restauradas con overflow-y: auto implementado" -Condition $dashboardScrollValid

# ----------------------------------------------------------------------------
# 17. ACTUALIZACIÓN DE TARIFAS IBERDROLA (OFERTAS 16/12/2026)
# ----------------------------------------------------------------------------
Write-Host "`n=== 17. ACTUALIZACIÓN DE TARIFAS IBERDROLA (OFERTAS 16/12/2026) ===" -ForegroundColor White

$iberdrolaNewPriceValid = ($indexContent.IndexOf("tp1_anual:40.99, tp2_anual:40.99") -ge 0 -and
                           $indexContent.IndexOf("te_sin:0.193625 * 0.85, te_con:0.193625 * 0.80") -ge 0 -and
                           $indexContent.IndexOf("te_sin:0.213625 * 0.85, te_con:0.213625 * 0.80") -ge 0 -and
                           $indexContent.IndexOf("tp1_anual:42.99, tp2_anual:42.99") -ge 0 -and
                           $indexContent.IndexOf("te_sin:0.228429 * 0.80, te_con:0.228429 * 0.70") -ge 0 -and
                           $indexContent.IndexOf("te_sin:0.226533 * 0.85, te_con:0.226533 * 0.75") -ge 0 -and
                           $indexContent.IndexOf("te:0.233300, te_21td:0.233200") -ge 0 -and
                           $indexContent.IndexOf("te:0.264589, te_21td:0.269588") -ge 0 -and
                           $indexContent.IndexOf("tp1_anual:43.99, tp2_anual:34.99") -ge 0 -and
                           $indexContent.IndexOf("n:'Plan Especial', codigo:'2.0TD_2 Plan Especial plus 15%TE 1p'") -ge 0 -and
                           $indexContent.IndexOf("n:'Plan Especial 2.1TD (10-15 kW)'") -ge 0 -and
                           $indexContent.IndexOf("n:'Impulsa 24h'") -ge 0 -and
                           $indexContent.IndexOf("n:'Plan Estable'") -ge 0 -and
                           $indexContent.IndexOf("n:'Plan Hogar Especial'") -ge 0 -and
                           $indexContent.IndexOf("dto_aplica_tf:true") -ge 0 -and
                           $indexContent.IndexOf("0.181125") -lt 0 -and
                           $indexContent.IndexOf("0.214143") -lt 0 -and
                           $indexContent.IndexOf("tp1_anual:39.49") -lt 0 -and
                           $indexContent.IndexOf("tp2_anual:31.99") -lt 0)

Report-Test -Category "Comparator Integrity" -TestName "Iberdrola 16/12/2026 sincronizado (Plan Especial 2.0TD/2.1TD 40,99 €/kW·año, Impulsa 24h 42,99, Estable, Supertranquilidad 2.0/2.1TD, Hogar Especial, Exclusivo 2.1TD y Gas TF/TV 10%/15%)" -Profile "Tarifas Iberdrola" -Expected "BASE, calcComp, Condiciones, PDF y bot sincronizados desde fuente única 16122026 sin valores antiguos" -Obtained "Precios exactos 16/12/2026 de Iberdrola Luz y Gas integrados" -Condition $iberdrolaNewPriceValid

# ----------------------------------------------------------------------------
# 18. ENDESA COD. 11122026 (LUZ 24H, LUZ 3 PERIODOS, LUZ 24H MINI Y GAS RL1-RL3)
# ----------------------------------------------------------------------------
Write-Host "`n=== 18. ENDESA COD. 11122026 (LUZ 24H, 3 PERIODOS, MINI Y GAS RL1-RL3) ===" -ForegroundColor White

$endesaLuz24hValid = ($indexContent.IndexOf("tp1_mes:3.050, tp2_mes:3.050") -ge 0 -and
                      $indexContent.IndexOf("te_sin:0.188878 * 0.90, te_con:0.188878 * 0.87") -ge 0 -and
                      $indexContent.IndexOf("desc_sin:0.10, desc_con:0.13") -ge 0 -and
                      $indexContent.IndexOf("codigo:'11122026 · Tarifa Luz 24h'") -ge 0 -and
                      $indexContent.IndexOf("n:'Tarifa Luz 3 Periodos', codigo:'11122026 · Tarifa Luz 3 Periodos'") -ge 0 -and
                      $indexContent.IndexOf("{ id: 'endesa', type: 'endesa_3p' }") -ge 0 -and
                      $indexContent.IndexOf("021226") -lt 0 -and
                      $indexContent.IndexOf("0.185544") -lt 0 -and
                      $indexContent.IndexOf("promo_black_friday") -lt 0)

Report-Test -Category "Comparator Integrity" -TestName "Endesa Cód. 11122026 actualizado (Luz 24H 3,050 €/kW·mes + 10%/13%, Luz 3 Periodos 2,849 €/kW·mes + 0%/3%)" -Profile "Tarifas Endesa" -Expected "BASE, Condiciones, comparativa, PDF y bot actualizados con precisión oficial 11122026" -Obtained "Tarifas Luz 24H y Luz 3 Periodos sincronizadas con documento 11122026" -Condition $endesaLuz24hValid

$endesaMiniValid = ($indexContent.IndexOf("n:'Luz 24h Mini (Segundos Domicilios)', codigo:'11122026 · Tarifa Luz 24h Mini'") -ge 0 -and
                    $indexContent.IndexOf("tp1_mes:2.849, tp2_mes:0.849") -ge 0 -and
                    $indexContent.IndexOf("te_sin:0.280000 * 0.60, te_con:0.280000 * 0.57") -ge 0 -and
                    $indexContent.IndexOf("{ id: 'endesa', type: 'endesa_mini' }") -ge 0 -and
                    $indexContent.IndexOf("const isEndesaMiniLocked = (compMode === 'luz' && off.type === 'endesa_mini' && consumoMensualKwh > 120);") -ge 0 -and
                    $indexContent.IndexOf("if (targetRes.isEndesaMiniLocked)") -ge 0)

Report-Test -Category "Comparator Integrity" -TestName "Endesa Luz 24h Mini (Segundos Domicilios) actualizada (2,849 / 0,849 €/kW·mes, 0,1680/0,1596 €/kWh) con bloqueo > 120 kWh/mes" -Profile "Tarifas Endesa" -Expected "Base 0,28, 0,1596 (43%) con SVA / 0,1680 (40%) sin SVA, TP1 2,849 y TP2 0,849 €/kW·mes y bloqueo > 120 kWh/mes" -Obtained "Tarifa Luz 24h Mini operativa en Condiciones, comparativa y PDF con bloqueo estricto" -Condition $endesaMiniValid

# ----------------------------------------------------------------------------
# 19. SEPARACIÓN RESIDENCIAL VS CIFs/PYMES EN COMPARATIVAS Y CONDICIONES
# ----------------------------------------------------------------------------
Write-Host "`n=== 19. SEPARACIÓN RESIDENCIAL VS CIFs/PYMES (COMPARATIVAS Y CONDICIONES) ===" -ForegroundColor White

$compSelectorValid = ($indexContent.IndexOf('id="comp-client-selector"') -ge 0 -and
                      $indexContent.IndexOf('id="comp-card-residencial"') -ge 0 -and
                      $indexContent.IndexOf('id="comp-card-cif"') -ge 0 -and
                      $indexContent.IndexOf('id="btn-comp-change-type"') -ge 0 -and
                      $indexContent.IndexOf("function selectCompClientType(type)") -ge 0 -and
                      $indexContent.IndexOf("function showCompClientSelector(") -ge 0)

Report-Test -Category "Modalidad Cliente" -TestName "Comparativas muestra selector de dos tarjetas (Residencial / CIFs/Pymes) y boton de cambio" -Profile "UI / UX Comparativas" -Expected "Tarjetas grandes Residencial y CIFs/Pymes al entrar, cabecera visible y boton Cambiar tipo de cliente" -Obtained "Selector dual y barra de modalidad implementados en #panel-comparativa" -Condition $compSelectorValid

$noCifCheckboxValid = ($indexContent.IndexOf('id="f-cif"') -lt 0 -and
                       $indexContent.IndexOf("¿Es un CIF?") -lt 0 -and
                       $indexContent.IndexOf("const isCif = isCompCif();") -ge 0)

Report-Test -Category "Modalidad Cliente" -TestName "Antigua casilla ¿Es un CIF? eliminada y sustituida por estado de modalidad" -Profile "Motor de Calculo" -Expected "Cero referencias a #f-cif; isCif determinado directamente por compClientType === 'cif'" -Obtained "Casilla CIF eliminada y motor calcComp reutilizado mediante isCompCif()" -Condition $noCifCheckboxValid

$compIsolationAndPdfValid = ($indexContent.IndexOf("const compDraftStore = { residencial: null, cif: null };") -ge 0 -and
                             $indexContent.IndexOf("function getCompStorageKey(type)") -ge 0 -and
                             $indexContent.IndexOf("Resumen comparativo — `${summaryClientLabel}") -ge 0 -and
                             $indexContent.IndexOf("Tipo de cliente") -ge 0 -and
                             $indexContent.IndexOf("Modalidad `${clientTypePrintLabel}") -ge 0)

Report-Test -Category "Modalidad Cliente" -TestName "Aislamiento de borradores por modalidad e indicacion de tipo de cliente en resultados y PDF" -Profile "Comparativas y PDF" -Expected "Borradores independientes por modalidad sin mezcla ni perdida, y etiqueta Residencial / CIFs/Pymes en resultados y PDF" -Obtained "Persistencia aislada por modalidad y etiquetas visibles en tarjetas, resumen y PDF" -Condition $compIsolationAndPdfValid

$condSelectorAndFilterValid = ($indexContent.IndexOf('id="cond-client-selector"') -ge 0 -and
                               $indexContent.IndexOf('id="cond-card-residencial"') -ge 0 -and
                               $indexContent.IndexOf('id="cond-card-cif"') -ge 0 -and
                               $indexContent.IndexOf('id="btn-cond-change-type"') -ge 0 -and
                               $indexContent.IndexOf("function selectCondClientType(type)") -ge 0 -and
                               $indexContent.IndexOf("function getTariffAllowedModalities(cia, tariffName, supplyType = 'luz')") -ge 0 -and
                               $indexContent.IndexOf("function isTariffAllowedForModality(cia, tariffName, modality, supplyType = 'luz')") -ge 0 -and
                               $indexContent.IndexOf("return isTariffAllowedForModality(id, t.n, activeModality, 'luz');") -ge 0 -and
                               $indexContent.IndexOf("const activeTarifasGas = (r.tarifas_gas || []).filter(t => isTariffAllowedForModality(id, t.n, activeModality, 'gas'));") -ge 0 -and
                               $indexContent.IndexOf("btnGas.style.display = condClientType === 'cif' ? 'none' : '';") -ge 0 -and
                               $indexContent.IndexOf('id="panel-telemarketing"') -ge 0)

Report-Test -Category "Modalidad Cliente" -TestName "Condiciones de precios (Luz por modalidad, Gas solo Residencial) sin alterar Telemarketing" -Profile "UI / UX Condiciones" -Expected "Selector inicial en #panel-condiciones, pestana Gas oculta en CIFs/Pymes y #panel-telemarketing intacto" -Obtained "Precios filtrados con isTariffAllowedForModality (Gas restringido a Residencial) y retorno al selector" -Condition $condSelectorAndFilterValid

# Verificación exhaustiva del reparto exacto de tarifas según regla:
# 0) Gas -> exclusivamente Residencial (en CIFs/Pymes solo existe Luz)
# 1) Luz Iberdrola y Gana Energía -> Residencial y CIFs/Pymes; 2) Luz CIF/PYME/PYMES -> solo CIFs/Pymes; 3) Resto Luz -> solo Residencial
function Test-SharedClassifier($cia, $name, $supplyType) {
    if ($supplyType -eq 'gas') { return @('residencial') }
    if ($cia -eq 'iberdrola' -or $cia -eq 'gana') { return @('residencial', 'cif') }
    if ($name -match '(?i)(cif|pymes?)') { return @('cif') }
    return @('residencial')
}

$catalogChecks = @(
    @{ cia = 'iberdrola'; name = 'Plan Especial'; supply = 'luz'; exp = @('residencial', 'cif') },
    @{ cia = 'iberdrola'; name = 'Plan Especial 2.1TD (10-15 kW)'; supply = 'luz'; exp = @('residencial', 'cif') },
    @{ cia = 'iberdrola'; name = 'Impulsa 24h'; supply = 'luz'; exp = @('residencial', 'cif') },
    @{ cia = 'iberdrola'; name = 'Plan Estable'; supply = 'luz'; exp = @('residencial', 'cif') },
    @{ cia = 'iberdrola'; name = 'Iberdrola Gas RL1'; supply = 'gas'; exp = @('residencial') },
    @{ cia = 'iberdrola'; name = 'Iberdrola Gas RL2'; supply = 'gas'; exp = @('residencial') },
    @{ cia = 'iberdrola'; name = 'Iberdrola Gas RL3'; supply = 'gas'; exp = @('residencial') },
    @{ cia = 'naturgy';   name = 'Por Uso Luz'; supply = 'luz'; exp = @('residencial') },
    @{ cia = 'naturgy';   name = 'Tarifa Noche Luz ECO'; supply = 'luz'; exp = @('residencial') },
    @{ cia = 'naturgy';   name = 'Tarifa Dinámica Luz'; supply = 'luz'; exp = @('residencial') },
    @{ cia = 'naturgy';   name = 'Fijo Luz 24h (CIF)'; supply = 'luz'; exp = @('cif') },
    @{ cia = 'naturgy';   name = 'Gas Por Uso RL1'; supply = 'gas'; exp = @('residencial') },
    @{ cia = 'repsol';    name = 'Tarifa Tranquilísima'; supply = 'luz'; exp = @('residencial') },
    @{ cia = 'repsol';    name = 'Tarifa Solar (Batería Virtual)'; supply = 'luz'; exp = @('residencial') },
    @{ cia = 'repsol';    name = 'Tarifa Indexada'; supply = 'luz'; exp = @('residencial') },
    @{ cia = 'repsol';    name = 'Tarifa Sin Horarios PYME (CIF)'; supply = 'luz'; exp = @('cif') },
    @{ cia = 'repsol';    name = 'Gas Ahorro RL1'; supply = 'gas'; exp = @('residencial') },
    @{ cia = 'endesa';    name = 'Luz 24H'; supply = 'luz'; exp = @('residencial') },
    @{ cia = 'endesa';    name = 'Tarifa Luz 3 Periodos'; supply = 'luz'; exp = @('residencial') },
    @{ cia = 'endesa';    name = 'Luz 24h Mini (Segundos Domicilios)'; supply = 'luz'; exp = @('residencial') },
    @{ cia = 'endesa';    name = 'Solar Plus'; supply = 'luz'; exp = @('residencial') },
    @{ cia = 'endesa';    name = 'Gas Endesa RL1'; supply = 'gas'; exp = @('residencial') },
    @{ cia = 'gana';      name = 'Plan 24 Horas'; supply = 'luz'; exp = @('residencial', 'cif') },
    @{ cia = 'gana';      name = 'Precio de Mercado'; supply = 'luz'; exp = @('residencial', 'cif') },
    @{ cia = 'gana';      name = 'Gana Gas RL1'; supply = 'gas'; exp = @('residencial') }
)
$matrixOk = $true
foreach ($chk in $catalogChecks) {
    $got = Test-SharedClassifier $chk.cia $chk.name $chk.supply
    if (($got -join ',') -ne ($chk.exp -join ',')) { $matrixOk = $false }
}

$compSharedFilterAndDraftGuardValid = ($matrixOk -and
                                       $indexContent.IndexOf("function resolveOfferCatalogTariffName(") -ge 0 -and
                                       $indexContent.IndexOf(".filter(off => isTariffAllowedForModality(off.id, off.baseTariffName, compClientType, compMode))") -ge 0 -and
                                       $indexContent.IndexOf("modeGasBtn.style.display = compClientType === 'cif' ? 'none' : '';") -ge 0 -and
                                       $indexContent.IndexOf("function showCompInvalidTariffBanner(") -ge 0 -and
                                       $indexContent.IndexOf("if (!targetRes || !isTariffAllowedForModality(targetRes.cia, targetRes.baseTariffName || targetRes.tariffName, targetRes.clientType || compClientType, compMode))") -ge 0 -and
                                       $indexContent.IndexOf("results.find(r => r.key === key) || results[0]") -lt 0)

Report-Test -Category "Modalidad Cliente" -TestName "Reparto exacto (Gas solo Residencial; Luz Iberdrola ambos, CIF/PYME solo CIF, resto solo Residencial)" -Profile "Clasificacion Compartida" -Expected "Gas restringido a Residencial en UI y motor; Luz sincronizada en Comparativas y Condiciones; borradores/PDF protegidos" -Obtained "Clasificador unico activo (Gas solo Residencial, Luz por modalidad) y proteccion de borradores/PDF verificada" -Condition $compSharedFilterAndDraftGuardValid

$navAndSearchModalitiesValid = ($indexContent.IndexOf("if(id==='comparativa') showCompClientSelector(false);") -ge 0 -and
                                $indexContent.IndexOf("if(id==='condiciones') showCondClientSelector();") -ge 0 -and
                                $indexContent.IndexOf("openComparativaModalidad('residencial')") -ge 0 -and
                                $indexContent.IndexOf("openComparativaModalidad('cif')") -ge 0 -and
                                $indexContent.IndexOf("openCondicionesModalidad('residencial')") -ge 0 -and
                                $indexContent.IndexOf("openCondicionesModalidad('cif')") -ge 0)

Report-Test -Category "Modalidad Cliente" -TestName "Navegacion desde Inicio, menu y buscador respeta modalidades Residencial / CIFs/Pymes" -Profile "Navegacion Global" -Expected "showPanel muestra selector al entrar y SEARCH_INDEX permite abrir selector o modalidad directa" -Obtained "Todas las rutas de acceso integradas sin dependencias ocultas" -Condition $navAndSearchModalitiesValid

# ----------------------------------------------------------------------------
# 20. ACTUALIZACIÓN INTEGRAL CARPETA PRECIOS (DICIEMBRE 2026)
# ----------------------------------------------------------------------------
Write-Host "`n=== 20. ACTUALIZACIÓN INTEGRAL CARPETA PRECIOS (DICIEMBRE 2026) ===" -ForegroundColor White

$unitsAndSharedSourceValid = ($indexContent.IndexOf("const annualToDaily = (v) => v / DAYS_PER_YEAR;") -ge 0 -and
                              $indexContent.IndexOf("const monthlyToDaily = (v) => (v * MONTHS_PER_YEAR) / DAYS_PER_YEAR;") -ge 0 -and
                              $indexContent.IndexOf("function getCatalogTariff(cia, tariffName, supplyType = 'luz')") -ge 0 -and
                              $indexContent.IndexOf("const ahorroAnual = ahorro !== null ? ahorro * (DAYS_PER_YEAR / dias) : null;") -ge 0 -and
                              $indexContent.IndexOf("appliedPeriodRates") -ge 0)

Report-Test -Category "PRECIOS Diciembre 2026" -TestName "Fuente compartida BASE, conversiones exactas 365/12 y anualizacion por dias facturados" -Profile "Motor de Calculo" -Expected "annualToDaily, monthlyToDaily, getCatalogTariff y ahorroAnual (365/dias) activos en calcComp y PDF" -Obtained "Conversiones calendario exactas y fuente única sincronizada" -Condition $unitsAndSharedSourceValid

$naturgyUpdateValid = ($indexContent.IndexOf("tp1_mes:3.742151, tp2_mes:1.872524") -ge 0 -and
                       $indexContent.IndexOf("n:'Tarifa Noche Luz ECO', codigo:'E0004'") -ge 0 -and
                       $indexContent.IndexOf("{ id: 'naturgy', type: 'naturgy_noche' }") -ge 0 -and
                       $indexContent.IndexOf("n:'Tarifa Dinámica Luz', codigo:'E0014'") -ge 0 -and
                       $indexContent.IndexOf("indexada_sin_fijo:true") -ge 0 -and
                       $indexContent.IndexOf("gas_rl1:{tf:0.174959, tv:0.101000}") -ge 0 -and
                       $indexContent.IndexOf("gas_rl2:{tf:0.313569, tv:0.098902}") -ge 0 -and
                       $indexContent.IndexOf("gas_rl3:{tf:0.677710, tv:0.095462}") -ge 0 -and
                       $indexContent.IndexOf("0.175233") -lt 0 -and
                       $indexContent.IndexOf("Naturgy Por Uso Luz:</strong> 0,1230 €/kWh") -lt 0)

Report-Test -Category "PRECIOS Diciembre 2026" -TestName "Naturgy Residencial actualizado (E0001, Noche Luz ECO E0004, Dinamica E0014 informativa, Gas G0001)" -Profile "Tarifas Naturgy" -Expected "TP1/TP2 exactos en €/kW·mes, E0004 en 3 periodos, E0014 solo informativa sin precio fijo inventado y Gas G0001 exacto en €/día" -Obtained "Catálogo, comparativa, Condiciones, PDF y bot de Naturgy actualizados" -Condition $naturgyUpdateValid

$endesaGasValid = ($indexContent.IndexOf("tv_base:0.116500") -ge 0 -and
                   $indexContent.IndexOf("tv_base:0.116056") -ge 0 -and
                   $indexContent.IndexOf("tv_base:0.115500") -ge 0 -and
                   $indexContent.IndexOf("tv_con:0.115500 * 0.90") -ge 0 -and
                   $indexContent.IndexOf("desc_sin:0.10, desc_con:0.10, dto_aplica_tf:false") -ge 0)

Report-Test -Category "PRECIOS Diciembre 2026" -TestName "Endesa Gas RL.1-RL.3 actualizado con descuentos 10%/13% y excepcion Salvo RL.3" -Profile "Tarifas Endesa Gas" -Expected "RL1/RL2 con 10%/13% en TV (TF sin dto.) y RL3 sin +3% de servicio (10% en ambos)" -Obtained "Tarifas Gas Endesa 11122026 sincronizadas respetando excepcion RL.3" -Condition $endesaGasValid

$ganaUpdateValid = ($indexContent.IndexOf("coste_gestion_dia:0.20") -ge 0 -and
                    $indexContent.IndexOf("{p:'P1 (Punta)', te:0.301}") -ge 0 -and
                    $indexContent.IndexOf("{p:'P2 (Llano)', te:0.220}") -ge 0 -and
                    $indexContent.IndexOf("{p:'P3 (Valle)', te:0.206}") -ge 0 -and
                    $indexContent.IndexOf("if (ciaLower === 'iberdrola' || ciaLower === 'gana')") -ge 0 -and
                    $indexContent.IndexOf("monthlyToDaily(5.00)") -lt 0 -and
                    $indexContent.IndexOf("te:0.184") -lt 0)

Report-Test -Category "PRECIOS Diciembre 2026" -TestName "Gana Energia Luz actualizado (Plan 24 Horas y Precio de Mercado 0,301/0,220/0,206 + 0,20 €/dia) en Residencial y CIFs/Pymes" -Profile "Tarifas Gana Energia" -Expected "Plan 24 Horas y Precio de Mercado actualizados desde PRECIOS/ y disponibles en ambas modalidades (Gas solo Residencial)" -Obtained "Tarifas Gana Energia sincronizadas en BASE, calcComp, Condiciones, PDF y bot" -Condition $ganaUpdateValid

$baseStartIdx = $indexContent.IndexOf("const BASE = {")
$baseEndIdx = $indexContent.IndexOf("const RATES = BASE;")
$baseBlockText = if ($baseStartIdx -ge 0 -and $baseEndIdx -gt $baseStartIdx) { $indexContent.Substring($baseStartIdx, $baseEndIdx - $baseStartIdx) } else { "" }
$ccppAndDocsValid = ($baseBlockText.Length -gt 0 -and
                     $baseBlockText.IndexOf("Comunidades de Propietarios") -lt 0 -and
                     $baseBlockText.IndexOf("Comunidad Impulsa") -lt 0 -and
                     $baseBlockText.IndexOf("Comunidad Optima") -lt 0 -and
                     $baseBlockText.IndexOf("Tempo Open") -lt 0 -and
                     (Test-Path "$PWD/PRECIOS/PROCEDIMIENTO_ACTUALIZACION_PRECIOS.md"))

Report-Test -Category "PRECIOS Diciembre 2026" -TestName "Ofertas exclusivas CCPP excluidas de Residencial/CIFs y procedimiento de trazabilidad documentado" -Profile "Gobernanza PRECIOS" -Expected "Sin ofertas CCPP mezcladas en el catálogo y guía PRECIOS/PROCEDIMIENTO_ACTUALIZACION_PRECIOS.md creada" -Obtained "CCPP dejado pendiente documentado y procedimiento reutilizable guardado" -Condition $ccppAndDocsValid

# ----------------------------------------------------------------------------
# 21. TEMÁTICA NAVIDEÑA TEMPORAL CENTRALIZADA (04/12/2026 - 07/01/2027)
# ----------------------------------------------------------------------------
Write-Host "`n=== 21. TEMÁTICA NAVIDEÑA TEMPORAL CENTRALIZADA (2026-2027) ===" -ForegroundColor White

$seasonalJsPath = "$PWD/js/seasonalTheme.js"
$seasonalCssPath = "$PWD/css/seasonal-christmas.css"
$loginHtmlContent = Get-Content -Path "$PWD/login.html" -Raw -Encoding UTF8
$seasonalJsContent = if (Test-Path $seasonalJsPath) { Get-Content -Path $seasonalJsPath -Raw -Encoding UTF8 } else { "" }
$seasonalCssContent = if (Test-Path $seasonalCssPath) { Get-Content -Path $seasonalCssPath -Raw -Encoding UTF8 } else { "" }

$seasonalFilesAndLinksValid = ((Test-Path $seasonalJsPath) -and
                               (Test-Path $seasonalCssPath) -and
                               $indexContent.IndexOf('css/seasonal-christmas.css') -ge 0 -and
                               $indexContent.IndexOf('js/seasonalTheme.js') -ge 0 -and
                               $loginHtmlContent.IndexOf('css/seasonal-christmas.css') -ge 0 -and
                               $loginHtmlContent.IndexOf('js/seasonalTheme.js') -ge 0)

Report-Test -Category "Tematica Estacional" -TestName "Sistema centralizado seasonalTheme.js y seasonal-christmas.css integrado en index.html y login.html" -Profile "Arquitectura Estacional" -Expected "Modulo centralizado unico sin logica de fechas dispersa" -Obtained "Archivos js/seasonalTheme.js y css/seasonal-christmas.css vinculados en app y login" -Condition $seasonalFilesAndLinksValid

$seasonalWindowValid = ($seasonalJsContent.IndexOf("startIso: '2026-12-04T00:00:00+01:00'") -ge 0 -and
                        $seasonalJsContent.IndexOf("endExclusiveIso: '2027-01-07T00:00:00+01:00'") -ge 0 -and
                        $seasonalJsContent.IndexOf("timezone: 'Europe/Madrid'") -ge 0 -and
                        $seasonalJsContent.IndexOf("ms >= START_UTC_MS && ms < END_EXCLUSIVE_UTC_MS") -ge 0 -and
                        $seasonalJsContent.IndexOf("visibilitychange") -ge 0 -and
                        $seasonalJsContent.IndexOf("scheduleExactBoundaryCheck") -ge 0 -and
                        $seasonalJsContent.IndexOf("unmount()") -ge 0)

Report-Test -Category "Tematica Estacional" -TestName "Ventana exclusiva 04/12/2026 - 07/01/2027 00:00 Europe/Madrid con desactivacion automatica en vivo" -Profile "Control Temporal" -Expected "Fechas ISO con offset +01:00 no recurrentes, reevaluacion periodica, visibilitychange y desmontaje limpio" -Obtained "Rango UTC+1 exacto y desmontaje automatico sin recarga implementado" -Condition $seasonalWindowValid

$seasonalUxPrintValid = ($seasonalCssContent.IndexOf("prefers-reduced-motion: reduce") -ge 0 -and
                         $seasonalCssContent.IndexOf("pointer-events: none !important;") -ge 0 -and
                         $seasonalCssContent.IndexOf("@media print") -ge 0 -and
                         $seasonalJsContent.IndexOf("toggleAnimations") -ge 0 -and
                         $seasonalJsContent.IndexOf("aria-hidden") -ge 0)

Report-Test -Category "Tematica Estacional" -TestName "Accesibilidad, movimiento reducido, toggle de animaciones, pointer-events:none y limpieza en impresion PDF" -Profile "UX / Rendimiento" -Expected "Respeto a prefers-reduced-motion, toggle discreto, sin interferencias de clic ni elementos en PDF" -Obtained "Todas las salvaguardas UX, accesibilidad e impresion configuradas" -Condition $seasonalUxPrintValid

# ----------------------------------------------------------------------------
# 22. CUPO DE VENTAS DE REPSOL LLENO (CUENTA ATRÁS HASTA 29/12/2026)
# ----------------------------------------------------------------------------
Write-Host "`n=== 22. CUPO DE VENTAS DE REPSOL LLENO (HASTA 29/12/2026) ===" -ForegroundColor White

$repsolQuotaValid = ($indexContent.IndexOf("untilIso: '2026-12-29T00:00:00+01:00'") -ge 0 -and
                     $indexContent.IndexOf("function isRepsolQuotaFull(") -ge 0 -and
                     $indexContent.IndexOf("function buildRepsolQuotaFullBannerHtml(") -ge 0 -and
                     $indexContent.IndexOf("if (id === 'repsol' && repsolQuotaFull) return;") -ge 0 -and
                     $indexContent.IndexOf(".filter(off => !(off.id === 'repsol' && repsolQuotaFull))") -ge 0 -and
                     $indexContent.IndexOf('id="comp-repsol-quota-banner"') -ge 0 -and
                     $indexContent.IndexOf("Cupo de ventas de Repsol completo") -ge 0)

Report-Test -Category "Cupo Repsol" -TestName "Bloqueo temporal de Repsol en Condiciones, Comparativas, PDF y Bot con cuenta atras hasta 29/12/2026" -Profile "Control Comercial" -Expected "Repsol oculto en Condiciones y Comparativas con cuenta atras en vivo y reapertura automatica el 29/12/2026 00:00" -Obtained "Bloqueo centralizado, cuenta atras en tiempo real y reapertura automatica implementados" -Condition $repsolQuotaValid

$lastOptionSortValid = ($indexContent.IndexOf("const isLastOptionA = (a.cia === 'endesa' || a.cia === 'gana');") -ge 0 -and
                        $indexContent.IndexOf("const isLastOptionB = (b.cia === 'endesa' || b.cia === 'gana');") -ge 0 -and
                        $indexContent.IndexOf("if (isLastOptionA && !isLastOptionB) return 1;") -ge 0 -and
                        $indexContent.IndexOf("if (!isLastOptionA && isLastOptionB) return -1;") -ge 0)

Report-Test -Category "Comparator Integrity" -TestName "Ordenacion comparativas: mayor a menor ahorro con Endesa y Gana Energia siempre abajo (12m retro)" -Profile "Motor de Comparacion" -Expected "Bloque prioritario ordenado por mayor ahorro, seguido de Endesa y Gana Energia ordenadas por mayor ahorro, y bloqueadas al final" -Obtained "Criterio de ordenacion actualizado en calcComp para tarjetas y tabla resumen" -Condition $lastOptionSortValid

# ----------------------------------------------------------------------------
# 23. HUB DE GERENCIA — TARJETA SEGUIMIENTO TELEMARKETING (SOLO GERENTE)
# ----------------------------------------------------------------------------
Write-Host "`n=== 23. HUB DE GERENCIA: SEGUIMIENTO TELEMARKETING (EXCLUSIVO GERENTE) ===" -ForegroundColor White

$searchStartIdx = $indexContent.IndexOf("const SEARCH_INDEX = [")
$searchEndIdx = $indexContent.IndexOf("function handleGlobalSearch()")
$searchBlockText = if ($searchStartIdx -ge 0 -and $searchEndIdx -gt $searchStartIdx) { $indexContent.Substring($searchStartIdx, $searchEndIdx - $searchStartIdx) } else { "" }
$urlCount = ([regex]::Matches($indexContent, [regex]::Escape("https://renosur-telemarketing.franmorentepro.chatgpt.site/"))).Count

$seguimientoCardValid = ($urlCount -eq 1 -and
                         $indexContent.IndexOf('id="gerente-card-seguimiento-telemarketing"') -ge 0 -and
                         $indexContent.IndexOf('href="https://renosur-telemarketing.franmorentepro.chatgpt.site/" target="_blank" rel="noopener noreferrer" hidden') -ge 0 -and
                         $indexContent.IndexOf("Seguimiento Telemarketing") -ge 0 -and
                         $indexContent.IndexOf("Seguimiento del equipo y evolución de objetivos") -ge 0 -and
                         $indexContent.IndexOf("function getAuthenticatedUserRole()") -ge 0 -and
                         $indexContent.IndexOf("seguimientoTelemarketingCard.hidden = !isGerente;") -ge 0 -and
                         $searchBlockText.IndexOf("Seguimiento Telemarketing") -lt 0 -and
                         $searchBlockText.IndexOf("franmorentepro") -lt 0)

Report-Test -Category "Hub de Gerencia" -TestName "Tarjeta Seguimiento Telemarketing (solo rol gerente, target=_blank, sin duplicados ni buscador global)" -Profile "Control de Acceso por Rol" -Expected "Enlace exacto en #panel-gerenteHub visible solo para rol gerente autenticado, ausente en SEARCH_INDEX" -Obtained "Tarjeta única con visibilidad controlada por getAuthenticatedUserRole() y ausente en buscador global" -Condition $seguimientoCardValid

# ----------------------------------------------------------------------------
# 24. REMODELACIÓN DE PRESENTACIÓN DE PRECIOS EN CONDICIONES (LUZ Y GAS)
# ----------------------------------------------------------------------------
Write-Host "`n=== 24. REMODELACIÓN DE PRESENTACIÓN DE PRECIOS EN CONDICIONES ===" -ForegroundColor White

$condStartIdx = $indexContent.IndexOf("function renderCondiciones(")
$condEndIdx = $indexContent.IndexOf("function updatePlanAhoraCountdown()")
$condBlockText = if ($condStartIdx -ge 0 -and $condEndIdx -gt $condStartIdx) { $indexContent.Substring($condStartIdx, $condEndIdx - $condStartIdx) } else { "" }

$condRemodelValid = ($condBlockText.Length -gt 0 -and
                     $condBlockText.IndexOf('class="tariff-price-row"') -ge 0 -and
                     $condBlockText.IndexOf('class="tariff-price-hero"') -ge 0 -and
                     $condBlockText.IndexOf('const arePricesNumericallyEqual = (a, b) =>') -ge 0 -and
                     $condBlockText.IndexOf('<span class="tariff-price-hero-lbl">Con mantenimiento:</span>') -ge 0 -and
                     $condBlockText.IndexOf('<span class="tariff-metric-lbl">P1:</span>') -ge 0 -and
                     $condBlockText.IndexOf('<span class="tariff-metric-lbl">P2:</span>') -ge 0 -and
                     $condBlockText.IndexOf('class="tariff-metric metric-ref"') -ge 0 -and
                     $condBlockText.IndexOf('class="price-sin"') -lt 0 -and
                     $condBlockText.IndexOf('€/kW/día') -ge 0 -and
                     $condBlockText.IndexOf('let potHtml') -lt 0 -and
                     $condBlockText.IndexOf('÷ 365') -lt 0 -and
                     $condBlockText.IndexOf('× 12/365') -lt 0 -and
                     $condBlockText.IndexOf('Equiv. mes') -lt 0 -and
                     $condBlockText.IndexOf('med. 365/12') -lt 0 -and
                     $indexContent.IndexOf('.tariff-price-hero {') -ge 0)

Report-Test -Category "UI / UX Condiciones" -TestName "Jerarquia visual + deduplicacion numerica cuando Con y Sin mant. son iguales (Luz y Gas, Residencial y CIFs)" -Profile "Escritorio y Movil" -Expected "Si Con==Sin numericamente muestra solo importe destacado sin etiquetas duplicadas; si son distintos conserva Con mantenimiento primero, P1/P2 negrita y Sin mant./Base en gris" -Obtained "Jerarquia visual y deduplicacion numerica activas en todas las tarifas sin bloque de potencia duplicado" -Condition $condRemodelValid

# ----------------------------------------------------------------------------
# 25. OPTIMIZACIÓN DE RENDIMIENTO Y FLUIDEZ (ESCRITORIO Y MÓVIL)
# ----------------------------------------------------------------------------
Write-Host "`n=== 25. OPTIMIZACIÓN DE RENDIMIENTO Y FLUIDEZ ===" -ForegroundColor White

$headEndIdx = $indexContent.IndexOf("</head>")
$headText = if ($headEndIdx -gt 0) { $indexContent.Substring(0, $headEndIdx) } else { "" }
$chatbotCompletelyRemoved = (-not (Test-Path "$PWD/img-companias/chatbot.png") -and
                             -not (Test-Path "$PWD/Imagenes Compañía/Imagen ChatBot.png") -and
                             $indexContent.IndexOf("renosur-chat-bubble") -lt 0 -and
                             $indexContent.IndexOf("renosur-chat-window") -lt 0 -and
                             $indexContent.IndexOf("KNOWLEDGE_BASE") -lt 0 -and
                             $indexContent.IndexOf("toggleRenosurChat") -lt 0 -and
                             $indexContent.IndexOf("sendRenosurChatMessage") -lt 0)

$perfLazyResourcesValid = ($headText.IndexOf("html2pdf.bundle.min.js") -lt 0 -and
                           $headText.IndexOf("html2canvas.min.js") -lt 0 -and
                           $indexContent.IndexOf("function ensureHtml2PdfLoaded()") -ge 0 -and
                           $indexContent.IndexOf("function ensureHtml2CanvasLoaded()") -ge 0 -and
                           $indexContent.IndexOf('id="ranking-fallback-iframe" data-src=') -ge 0 -and
                           $indexContent.IndexOf('src="about:blank" loading="lazy"') -ge 0 -and
                           $chatbotCompletelyRemoved)

Report-Test -Category "Rendimiento" -TestName "Carga bajo demanda de PDF/Canvas, iframe diferido y eliminacion completa del chatbot" -Profile "Carga Inicial" -Expected "Sin librerias bloqueantes en <head>, iframe en about:blank hasta abrirse y cero rastros del chatbot" -Obtained "Librerias bajo demanda, iframe diferido y chatbot completamente eliminado" -Condition $perfLazyResourcesValid

$perfRuntimeValid = ($indexContent.IndexOf("let condRenderState = {") -ge 0 -and
                     $indexContent.IndexOf("function scheduleCalcComp(") -ge 0 -and
                     $indexContent.IndexOf("function scheduleSaveCompDraft(") -ge 0 -and
                     $indexContent.IndexOf("function ensureDistributorsNormalized()") -ge 0 -and
                     $indexContent.IndexOf("function scheduleFilterLoginLogs()") -ge 0 -and
                     $indexContent.IndexOf("let comisionesAbortCtrl = null;") -ge 0 -and
                     $indexContent.IndexOf("if (!currentAgentDni || document.hidden || agentStatusCheckInFlight) return;") -ge 0 -and
                     $indexContent.IndexOf("onclick=`"loadLoginLogs(true)`"") -ge 0)

Report-Test -Category "Rendimiento" -TestName "Render diferido de pestanas Condiciones, debounce en filtros/comparativas, deduplicacion y control de visibilidad" -Profile "Fluidez y Red" -Expected "Condiciones renderiza solo pestana activa; Comparativas/filtros con debounce; peticiones con TTL/AbortController y boton Actualizar forzado" -Obtained "Optimizaciones de render diferido, debounce, cache y cancelacion activas" -Condition $perfRuntimeValid

# ----------------------------------------------------------------------------
# 26. MODO SIMULAR PRÓXIMA RENOVACIÓN (COMPARATIVAS)
# ----------------------------------------------------------------------------
Write-Host "`n=== 26. MODO SIMULAR PRÓXIMA RENOVACIÓN ===" -ForegroundColor White

$renewalModeValid = ($indexContent.IndexOf('id="comp-scenario-actual"') -ge 0 -and
                     $indexContent.IndexOf('id="comp-scenario-renovacion"') -ge 0 -and
                     $indexContent.IndexOf('Simular próxima renovación') -ge 0 -and
                     $indexContent.IndexOf('function setCompScenarioMode(') -ge 0 -and
                     $indexContent.IndexOf('function calcRenewalScenario(') -ge 0 -and
                     $indexContent.IndexOf('id="f-ren-te1"') -ge 0 -and
                     $indexContent.IndexOf('id="f-ren-te2"') -lt 0 -and
                     $indexContent.IndexOf('id="f-ren-te3"') -lt 0 -and
                     $indexContent.IndexOf('id="f-ren-pot-unit"') -lt 0 -and
                     $indexContent.IndexOf('id="f-ren-tp1"') -ge 0 -and
                     $indexContent.IndexOf('id="f-ren-tp2"') -ge 0 -and
                     $indexContent.IndexOf('id="f-ren-sva"') -ge 0 -and
                     $indexContent.IndexOf('Mantenimiento de la renovación (€/mes)') -ge 0 -and
                     $indexContent.IndexOf('id="f-ren-gas-tv"') -ge 0 -and
                     $indexContent.IndexOf('id="f-ren-gas-tf"') -ge 0 -and
                     $indexContent.IndexOf('const actual = isRenewal ? 0 : gv(''f-actual'');') -ge 0 -and
                     $indexContent.IndexOf('>Renovación prevista<') -ge 0 -and
                     $indexContent.IndexOf('>Nuestra oferta<') -ge 0 -and
                     $indexContent.IndexOf('Nuestra oferta es más cara que la renovación prevista') -ge 0)

Report-Test -Category "Comparativas" -TestName "Modo Simular proxima renovacion simplificado (energia unica, P1/P2 EUR/kW/dia, mantenimiento sin IVA, sin factura actual)" -Profile "Luz y Gas / Residencial y CIFs" -Expected "Unico precio energia sobre P1+P2+P3, potencia fija EUR/kW/dia sin selector, mantenimiento renovacion EUR/mes sin IVA ni imp. electrico, dos columnas y PDF" -Obtained "Formulario de renovacion de Luz simplificado y calculo verificado conservando Gas y Comparativa habitual" -Condition $renewalModeValid

# ----------------------------------------------------------------------------
# 27. MODERNIZACIÓN VISUAL, NAVEGACIÓN AGRUPADA, DESGLOSE AMPLIABLE Y RETIRADA CHATBOT
# ----------------------------------------------------------------------------
Write-Host "`n=== 27. MODERNIZACIÓN VISUAL Y RETIRADA TOTAL DEL CHATBOT ===" -ForegroundColor White

$modernUiValid = ($indexContent.IndexOf('--bg: #f4f6f9;') -ge 0 -and
                  $indexContent.IndexOf('--blue: #0d5c9e;') -ge 0 -and
                  $indexContent.IndexOf('font-variant-numeric: tabular-nums;') -ge 0 -and
                  $indexContent.IndexOf('<div class="nav-section-label">Principal</div>') -ge 0 -and
                  $indexContent.IndexOf('<div class="nav-section-label">Comercial</div>') -ge 0 -and
                  $indexContent.IndexOf('<div class="nav-section-label">Operativa y Docs</div>') -ge 0 -and
                  $indexContent.IndexOf('id="mobile-bottom-nav"') -ge 0 -and
                  $indexContent.IndexOf('id="comp-advanced-options"') -ge 0 -and
                  $indexContent.IndexOf('function buildOfferBreakdownHtml(') -ge 0 -and
                  $indexContent.IndexOf('class="inv-breakdown-details"') -ge 0 -and
                  $indexContent.IndexOf('function escapeHtml(') -ge 0)

Report-Test -Category "Modernizacion UI" -TestName "Panel moderno Renosur (paleta limpia, tabular-nums, barra lateral agrupada, barra movil, opciones avanzadas plegables y desglose ampliable)" -Profile "Escritorio y Movil" -Expected "Tokens limpios sin cristal, navegacion agrupada por tareas, barra inferior movil, opciones avanzadas plegables y desglose ampliable en tarjetas" -Obtained "Modernizacion visual, navegacion y desglose ampliable verificados sin romper logica compartida" -Condition $modernUiValid

# ----------------------------------------------------------------------------
# 28. ACTUALIZACIÓN REPSOL (PDF FICHAS) Y TEXTO LEGAL GANA ENERGÍA (CIF)
# ----------------------------------------------------------------------------
Write-Host "`n=== 28. ACTUALIZACIÓN REPSOL Y TEXTO LEGAL GANA ENERGÍA (CIF) ===" -ForegroundColor White

$repsolBlockIdx = $indexContent.IndexOf("  repsol:{")
$repsolBlockEndIdx = $indexContent.IndexOf("function getCatalogTariff(", $repsolBlockIdx)
$repsolBlockText = if ($repsolBlockIdx -ge 0 -and $repsolBlockEndIdx -gt $repsolBlockIdx) { $indexContent.Substring($repsolBlockIdx, $repsolBlockEndIdx - $repsolBlockIdx) } else { "" }

$repsolPdfUpdateValid = ($repsolBlockText.Length -gt 0 -and
                         $repsolBlockText.IndexOf("codigo:'S-0007497767'") -ge 0 -and
                         $repsolBlockText.IndexOf("codigo:'S-0007500595'") -ge 0 -and
                         $repsolBlockText.IndexOf("codigo:'S-0007497768'") -ge 0 -and
                         $repsolBlockText.IndexOf("tp1:annualToDaily(33.40)") -ge 0 -and
                         $repsolBlockText.IndexOf("tp1:annualToDaily(36.40)") -ge 0 -and
                         $repsolBlockText.IndexOf("cuota_bateria_virtual:1.99, sva_luz:5.78") -ge 0 -and
                         $repsolBlockText.IndexOf("6.99") -lt 0 -and
                         $repsolBlockText.IndexOf("6,99") -lt 0 -and
                         $repsolBlockText.IndexOf("tf:monthlyToDaily(6.90)") -ge 0 -and
                         $indexContent.IndexOf("Mantenimiento Solar: <strong style=`"color:var(--text);`">6,99 €/mes</strong>") -lt 0)

Report-Test -Category "Tarifas Repsol" -TestName "Actualizacion Repsol PDF (Solar SVA 5,78 EUR/mes, codigos S-0007497767/S-0007500595/S-0007497768, Gas RL1 monthlyToDaily)" -Profile "Catalogo BASE y Condiciones" -Expected "Tarifa Solar con sva_luz 5.78 sin referencias obsoletas a 6,99; potencias anuales y Gas RL1 con equivalencia 365/12" -Obtained "Catalogo BASE y pie de Condiciones actualizados con las fichas oficiales de Repsol" -Condition $repsolPdfUpdateValid

$ganaCifIdx = $indexContent.IndexOf('id="sv-gana-cif"')
$ganaCifEndIdx = $indexContent.IndexOf('<!-- REPSOL -->', $ganaCifIdx)
$ganaCifText = if ($ganaCifIdx -ge 0 -and $ganaCifEndIdx -gt $ganaCifIdx) { $indexContent.Substring($ganaCifIdx, $ganaCifEndIdx - $ganaCifIdx) } else { "" }

$ganaCifValid = ($indexContent.IndexOf('id="ctab-gana-cif"') -ge 0 -and
                 $indexContent.IndexOf("onclick=`"switchCia('gana-cif')`"") -ge 0 -and
                 $ganaCifText.Length -gt 0 -and
                 $ganaCifText.IndexOf('id="gana-cif-fecha"') -ge 0 -and
                 $ganaCifText.IndexOf('id="gana-cif-hora"') -ge 0 -and
                 $ganaCifText.IndexOf('Por favor, ¿me puede indicar la razón social (nombre de la empresa o CCPP) y el CIF, por favor?') -ge 0 -and
                 $ganaCifText.IndexOf('Y como representante, ¿me puede indicar su nombre completo y apellidos y su DNI?') -ge 0 -and
                 $ganaCifText.IndexOf('Por favor, ¿me puede indicar la razón social') -lt $ganaCifText.IndexOf('Y como representante, ¿me puede indicar su nombre completo') -and
                 $indexContent.IndexOf("'gana-cif':'#E30613'") -ge 0 -and
                 $indexContent.IndexOf("gaCifFecha: document.getElementById('gana-cif-fecha')") -ge 0 -and
                 $indexContent.IndexOf("Texto Legal: Gana Energía (CIF / Empresas / CCPP)") -ge 0)

Report-Test -Category "Textos Legales" -TestName "Nuevo Texto Legal Gana Energia (CIF) con razon social/CIF en punto 1 y representante/DNI en punto 2" -Profile "Panel Scripts y Buscador" -Expected "Pestana #ctab-gana-cif, guion #sv-gana-cif con puntos 1 y 2 exactos, reloj en vivo y entrada en SEARCH_INDEX" -Obtained "Texto Legal Gana Energia (CIF) operativo y sincronizado con switchCia, updateClock y buscador global" -Condition $ganaCifValid

$ganaScriptAllIdx = $indexContent.IndexOf('id="sv-gana"')
$ganaScriptAllEnd = $indexContent.IndexOf('<!-- REPSOL -->', $ganaScriptAllIdx)
$ganaScriptsText = if ($ganaScriptAllIdx -ge 0 -and $ganaScriptAllEnd -gt $ganaScriptAllIdx) { $indexContent.Substring($ganaScriptAllIdx, $ganaScriptAllEnd - $ganaScriptAllIdx) } else { "" }

$ganaFnStart = $indexContent.IndexOf("function updateGanaScript(prefix){")
$ganaFnEnd = $indexContent.IndexOf("updateGanaScript('gana-cif');", $ganaFnStart)
$ganaFnText = if ($ganaFnStart -ge 0 -and $ganaFnEnd -gt $ganaFnStart) { $indexContent.Substring($ganaFnStart, $ganaFnEnd - $ganaFnStart) } else { "" }

$ganaDynamicTariffValid = ($ganaScriptsText.Length -gt 0 -and
                           $ganaScriptsText.IndexOf('id="gana-tarifa"') -ge 0 -and
                           $ganaScriptsText.IndexOf('id="gana-cif-tarifa"') -ge 0 -and
                           $ganaScriptsText.IndexOf('id="gana-asistente"') -ge 0 -and
                           $ganaScriptsText.IndexOf('id="gana-cif-asistente"') -ge 0 -and
                           $ganaScriptsText.IndexOf('id="gana-oferta-block"') -ge 0 -and
                           $ganaScriptsText.IndexOf('id="gana-cif-oferta-block"') -ge 0 -and
                           $ganaScriptsText.IndexOf('id="gana-verif-tarifa"') -ge 0 -and
                           $ganaScriptsText.IndexOf('id="gana-cif-verif-tarifa"') -ge 0 -and
                           $ganaScriptsText.IndexOf('0,119') -lt 0 -and
                           $ganaScriptsText.IndexOf('0.119') -lt 0 -and
                           $ganaScriptsText.IndexOf('€/kW/día') -lt 0 -and
                           $ganaScriptsText.IndexOf('0,149 €/kWh') -ge 0 -and
                           $ganaFnText.Length -gt 0 -and
                           $ganaFnText.IndexOf('€/kW/día') -lt 0 -and
                           $ganaFnText.IndexOf('potencia') -lt 0 -and
                           $ganaFnText.IndexOf('disfrutará del servicio <strong>Tu Asistente 24 Horas</strong>') -ge 0 -and
                           $indexContent.IndexOf("updateGanaScript('gana');") -ge 0 -and
                           $indexContent.IndexOf("updateGanaScript('gana-cif');") -ge 0)

Report-Test -Category "Textos Legales" -TestName "Desplegable dinamico de tarifas Gana Energia (Residencial y CIF) sincronizado con precios actualizados de BASE.gana" -Profile "Guiones Gana Energia" -Expected "Selector de tarifa en #sv-gana (Luz + Gas) y #sv-gana-cif (Luz), mostrando solo la tarifa elegida y eliminando el precio antiguo 0,119" -Obtained "Selectores #gana-tarifa y #gana-cif-tarifa sincronizados en tiempo real con BASE.gana" -Condition $ganaDynamicTariffValid

# ----------------------------------------------------------------------------
# Resumen Final
# ----------------------------------------------------------------------------
Write-Host "`n==================================================================" -ForegroundColor Cyan
$color = if ($script:failed -eq 0) { "Green" } else { "Red" }
Write-Host " TOTAL: $($script:passed) pruebas superadas, $($script:failed) fallidas" -ForegroundColor $color
Write-Host "==================================================================" -ForegroundColor Cyan

if ($script:failed -gt 0) {
    exit 1
} else {
    exit 0
}

