/**
 * Sincronizador oficial de Vacaciones 2027 desde Excel local (Vacaciones/ONTIME - RRHH.xlsx)
 * Fuente única de verdad: las vacaciones del calendario solo se rigen y actualizan desde este Excel.
 *
 * Reglas aplicadas:
 * - Columna C (USUARIO): solo agentes con usuario creado en el asistente (normalizando tildes y espacios).
 * - Columnas F y G (FECHA INICIO / FECHA FIN): se capturan todos los días de vacaciones desde el
 *   29/12/2026 (inicio de Enero 2027) hasta el 31/12/2027, incluyendo tramos que empezaron antes
 *   (p. ej. 24/12 o 28/12) y continúan a partir del 29/12/2026, excluyendo fines de semana y festivos.
 * - Columna H (TIPO): únicamente filas que contengan "vacación/vacaciones" o "compensación/compensaciones"
 *   (insensible a mayúsculas, tildes, singular y plural).
 * - Columna I (ESTADO): ACEPTADO -> vacaciones confirmadas; PENDIENTE -> pendientes (informativo);
 *   DENEGADO/RECHAZADO -> excluidas.
 */

const fs = require('fs');
const path = require('path');
const zlib = require('zlib');

const ROOT = path.resolve(__dirname, '..');
const VAC_DIR = path.join(ROOT, 'Vacaciones');
const INDEX_PATH = path.join(ROOT, 'index.html');
const OUT_PATH = path.join(ROOT, 'js', 'vacaciones_excel_2027.js');

const DATE_MIN = '2026-12-29';
const DATE_MAX = '2027-12-31';

// ── Utilidades de normalización ──
function stripAccents(str) {
  return String(str || '').normalize('NFD').replace(/[\u0300-\u036f]/g, '');
}
function normKey(str) {
  return stripAccents(str).toUpperCase().replace(/\s+/g, ' ').trim();
}
function xmlDecode(str) {
  return String(str || '')
    .replace(/&amp;/g, '&')
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .replace(/&quot;/g, '"')
    .replace(/&#39;|&apos;/g, "'")
    .replace(/&#x([0-9a-fA-F]+);/g, (_, h) => String.fromCharCode(parseInt(h, 16)))
    .replace(/&#(\d+);/g, (_, d) => String.fromCharCode(parseInt(d, 10)));
}

// ── Lector ZIP nativo (sin dependencias externas) para leer .xlsx ──
function readZipEntries(filePath) {
  const buf = fs.readFileSync(filePath);
  // Buscar End of Central Directory (0x06054b50)
  let eocdOffset = -1;
  for (let i = buf.length - 22; i >= Math.max(0, buf.length - 65557); i--) {
    if (buf.readUInt32LE(i) === 0x06054b50) { eocdOffset = i; break; }
  }
  if (eocdOffset === -1) throw new Error('Archivo XLSX inválido (sin EOCD)');
  const cdCount = buf.readUInt16LE(eocdOffset + 10);
  let cdPos = buf.readUInt32LE(eocdOffset + 16);
  const entries = new Map();

  for (let i = 0; i < cdCount; i++) {
    if (buf.readUInt32LE(cdPos) !== 0x02014b50) break;
    const method = buf.readUInt16LE(cdPos + 10);
    const compSize = buf.readUInt32LE(cdPos + 20);
    const nameLen = buf.readUInt16LE(cdPos + 28);
    const extraLen = buf.readUInt16LE(cdPos + 30);
    const commentLen = buf.readUInt16LE(cdPos + 32);
    const localHeaderOffset = buf.readUInt32LE(cdPos + 42);
    const name = buf.slice(cdPos + 46, cdPos + 46 + nameLen).toString('utf8');
    cdPos += 46 + nameLen + extraLen + commentLen;

    const lhNameLen = buf.readUInt16LE(localHeaderOffset + 26);
    const lhExtraLen = buf.readUInt16LE(localHeaderOffset + 28);
    const dataStart = localHeaderOffset + 30 + lhNameLen + lhExtraLen;
    const compData = buf.slice(dataStart, dataStart + compSize);
    const content = method === 0 ? compData : (method === 8 ? zlib.inflateRawSync(compData) : null);
    if (content) entries.set(name, content.toString('utf8'));
  }
  return entries;
}

function parseSharedStrings(xml) {
  if (!xml) return [];
  const strings = [];
  const siRe = /<si\b[^>]*>([\s\S]*?)<\/si>/g;
  let m;
  while ((m = siRe.exec(xml))) {
    const inner = m[1];
    let text = '';
    const tRe = /<t\b[^>]*>([\s\S]*?)<\/t>/g;
    let tm;
    while ((tm = tRe.exec(inner))) text += xmlDecode(tm[1]);
    strings.push(text);
  }
  return strings;
}

function parseSheetRows(sheetXml, sharedStrings) {
  const rows = [];
  const rowRe = /<row\b[^>]*r="(\d+)"[^>]*>([\s\S]*?)<\/row>/g;
  let rm;
  while ((rm = rowRe.exec(sheetXml))) {
    const rowNum = parseInt(rm[1], 10);
    const cells = {};
    const cellRe = /<c\b([^>]*)>([\s\S]*?)<\/c>/g;
    let cm;
    while ((cm = cellRe.exec(rm[2]))) {
      const attrs = cm[1];
      const body = cm[2];
      const refM = attrs.match(/\br="([A-Z]+)\d+"/);
      if (!refM) continue;
      const col = refM[1];
      const typeM = attrs.match(/\bt="([^"]+)"/);
      const type = typeM ? typeM[1] : '';
      let val = '';
      if (type === 's') {
        const vm = body.match(/<v>([^<]*)<\/v>/);
        const idx = vm ? parseInt(vm[1], 10) : -1;
        val = idx >= 0 && sharedStrings[idx] !== undefined ? sharedStrings[idx] : '';
      } else if (type === 'inlineStr') {
        const tm = body.match(/<t\b[^>]*>([\s\S]*?)<\/t>/);
        val = tm ? xmlDecode(tm[1]) : '';
      } else {
        const vm = body.match(/<v>([^<]*)<\/v>/);
        val = vm ? xmlDecode(vm[1]) : '';
      }
      cells[col] = val.trim();
    }
    rows.push({ rowNum, cells });
  }
  return rows;
}

function parseExcelDateToIso(raw) {
  if (!raw) return null;
  const s = String(raw).trim();
  // Formato DD/MM/YYYY (opcionalmente con hora HH:MM)
  const dmy = s.match(/^(\d{1,2})\/(\d{1,2})\/(\d{4})/);
  if (dmy) {
    const dd = dmy[1].padStart(2, '0');
    const mm = dmy[2].padStart(2, '0');
    const yyyy = dmy[3];
    return `${yyyy}-${mm}-${dd}`;
  }
  // Formato ISO YYYY-MM-DD
  const ymd = s.match(/^(\d{4})-(\d{1,2})-(\d{1,2})/);
  if (ymd) {
    return `${ymd[1]}-${ymd[2].padStart(2, '0')}-${ymd[3].padStart(2, '0')}`;
  }
  // Número de serie Excel (días desde 1899-12-30)
  if (/^\d+(?:\.\d+)?$/.test(s)) {
    const serial = Math.floor(parseFloat(s));
    if (serial > 20000 && serial < 90000) {
      const utcMs = Date.UTC(1899, 11, 30) + serial * 86400000;
      const d = new Date(utcMs);
      const y = d.getUTCFullYear();
      const m = String(d.getUTCMonth() + 1).padStart(2, '0');
      const day = String(d.getUTCDate()).padStart(2, '0');
      return `${y}-${m}-${day}`;
    }
  }
  return null;
}

function loadRegisteredAgentsAndHolidays() {
  const html = fs.readFileSync(INDEX_PATH, 'utf8');

  // 1. Extraer catálogo de usuarios registrados del asistente (excluyendo cuentas TEST)
  const agents = [];
  const blockMatch = html.match(/\/\/ Catálogo operativo([\s\S]*?)\};/);
  if (!blockMatch) throw new Error('No se encontró el catálogo operativo de agentes en index.html');
  const pairRe = /"([^"]+)"\s*:\s*"([^"]+)"/g;
  let pm;
  while ((pm = pairRe.exec(blockMatch[1]))) {
    const dni = pm[1].trim().toUpperCase();
    const name = pm[2].trim();
    if (dni.startsWith('0000000')) continue;
    agents.push({ dni, name, key: normKey(name) });
  }

  // 2. Extraer FESTIVOS 2027 de index.html
  const festMatch = html.match(/const FESTIVOS = \[([\s\S]*?)\];/);
  const festivos = new Set();
  if (festMatch) {
    const fRe = /'(\d{4}-\d{2}-\d{2})'/g;
    let fm;
    while ((fm = fRe.exec(festMatch[1]))) festivos.add(fm[1]);
  }

  return { agents, festivos };
}

function matchRegisteredAgent(excelName, agents) {
  const k = normKey(excelName);
  if (!k) return null;
  // 1. Coincidencia exacta normalizada
  const exact = agents.find(a => a.key === k);
  if (exact) return exact;
  // 2. Coincidencia cuando el Excel añade segundo apellido (p. ej. "FRANCISCO MORENTE ALFARO" -> "FRANCISCO MORENTE")
  const prefix = agents.filter(a => a.key.split(' ').length >= 2 && (k.startsWith(a.key + ' ') || a.key.startsWith(k + ' ')));
  if (prefix.length === 1) return prefix[0];
  return null;
}

function isAllowedTipo(tipoRaw) {
  const clean = stripAccents(tipoRaw).toLowerCase();
  return /\bvacacion(?:es)?\b|\bcompensacion(?:es)?\b/.test(clean);
}

function normalizeEstado(estadoRaw) {
  const clean = stripAccents(estadoRaw).toUpperCase().trim();
  if (clean.includes('ACEPT') || clean.includes('APROB')) return 'ACEPTADO';
  if (clean.includes('PEND')) return 'PENDIENTE';
  return 'EXCLUIDO';
}

function expandWorkingRange(startIso, endIso, festivos) {
  const effectiveStart = startIso < DATE_MIN ? DATE_MIN : startIso;
  const rawEnd = endIso || startIso;
  const effectiveEnd = rawEnd > DATE_MAX ? DATE_MAX : rawEnd;
  const [sy, sm, sd] = effectiveStart.split('-').map(Number);
  const [ey, em, ed] = effectiveEnd.split('-').map(Number);
  const cur = new Date(Date.UTC(sy, sm - 1, sd));
  const end = new Date(Date.UTC(ey, em - 1, ed));
  if (end < cur) return [];
  const days = [];
  while (cur <= end) {
    const dow = cur.getUTCDay();
    const iso = `${cur.getUTCFullYear()}-${String(cur.getUTCMonth() + 1).padStart(2, '0')}-${String(cur.getUTCDate()).padStart(2, '0')}`;
    if (dow !== 0 && dow !== 6 && !festivos.has(iso)) {
      days.push(iso);
    }
    cur.setUTCDate(cur.getUTCDate() + 1);
  }
  return days;
}

function pickExcelFile() {
  const preferred = path.join(VAC_DIR, 'ONTIME - RRHH.xlsx');
  if (fs.existsSync(preferred)) return preferred;
  const files = fs.readdirSync(VAC_DIR).filter(f => f.toLowerCase().endsWith('.xlsx') && !f.startsWith('~$'));
  if (!files.length) throw new Error('No se encontró ningún archivo .xlsx en la carpeta Vacaciones/');
  return path.join(VAC_DIR, files[0]);
}

function main() {
  const excelPath = pickExcelFile();
  const relSource = path.relative(ROOT, excelPath).replace(/\\/g, '/');
  const { agents, festivos } = loadRegisteredAgentsAndHolidays();
  const entries = readZipEntries(excelPath);
  const sharedStrings = parseSharedStrings(entries.get('xl/sharedStrings.xml'));
  const sheetXml = entries.get('xl/worksheets/sheet1.xml');
  if (!sheetXml) throw new Error('No se encontró sheet1.xml en el Excel');

  const rows = parseSheetRows(sheetXml, sharedStrings);
  const byDni = {};
  const byName = {};
  const stats = {
    totalRows: Math.max(0, rows.length - 1),
    in2027Window: 0,
    matchedAcceptedRows: 0,
    matchedPendingRows: 0,
    skippedByTipo: 0,
    skippedByEstado: 0,
    skippedUnregistered: []
  };

  for (const row of rows) {
    if (row.rowNum === 1) continue; // Cabecera
    const usuario = row.cells.C || '';
    const inicioRaw = row.cells.F || '';
    const finRaw = row.cells.G || '';
    const tipo = row.cells.H || '';
    const estadoRaw = row.cells.I || '';

    const startIso = parseExcelDateToIso(inicioRaw);
    const endIso = parseExcelDateToIso(finRaw) || startIso;
    if (!startIso || endIso < DATE_MIN || startIso > DATE_MAX) continue;
    stats.in2027Window++;

    if (!isAllowedTipo(tipo)) {
      stats.skippedByTipo++;
      continue;
    }

    const estado = normalizeEstado(estadoRaw);
    if (estado === 'EXCLUIDO') {
      stats.skippedByEstado++;
      continue;
    }

    const agent = matchRegisteredAgent(usuario, agents);
    if (!agent) {
      stats.skippedUnregistered.push({ row: row.rowNum, usuario, startIso, tipo, estado });
      continue;
    }

    const days = expandWorkingRange(startIso, endIso, festivos);
    if (!days.length) continue;

    if (!byDni[agent.dni]) {
      byDni[agent.dni] = {
        dni: agent.dni,
        nombre: agent.name,
        key: agent.key,
        aceptadas: [],
        pendientes: [],
        registros: []
      };
    }

    const rec = byDni[agent.dni];
    if (estado === 'ACEPTADO') {
      stats.matchedAcceptedRows++;
      days.forEach(d => { if (!rec.aceptadas.includes(d)) rec.aceptadas.push(d); });
    } else if (estado === 'PENDIENTE') {
      stats.matchedPendingRows++;
      days.forEach(d => { if (!rec.pendientes.includes(d)) rec.pendientes.push(d); });
    }
    rec.registros.push({ inicio: startIso, fin: endIso, tipo, estado, dias: days });
  }

  // Limpiar duplicados (si un día está aceptado, quitarlo de pendientes) y ordenar fechas
  const sortedByDni = {};
  Object.keys(byDni).sort((a, b) => byDni[a].nombre.localeCompare(byDni[b].nombre, 'es')).forEach(dni => {
    const rec = byDni[dni];
    rec.aceptadas.sort();
    const accSet = new Set(rec.aceptadas);
    rec.pendientes = rec.pendientes.filter(d => !accSet.has(d)).sort();
    rec.registros.sort((a, b) => a.inicio.localeCompare(b.inicio));
    sortedByDni[dni] = rec;
    byName[rec.key] = dni;
  });

  const payload = {
    year: 2027,
    sourceFile: relSource,
    window: { from: DATE_MIN, to: DATE_MAX },
    syncedAt: new Date().toISOString(),
    byDni: sortedByDni,
    byName
  };

  const outContent = `// ARCHIVO GENERADO AUTOMÁTICAMENTE DESDE ${relSource}\n`
    + `// NO EDITAR MANUALMENTE: las vacaciones del calendario se rigen exclusivamente por el Excel de la carpeta Vacaciones/.\n`
    + `// Para actualizar, sustituye el Excel y ejecuta: node scripts/sync_vacaciones_excel.js\n`
    + `window.VACACIONES_EXCEL_2027 = ${JSON.stringify(payload, null, 2)};\n`;

  fs.mkdirSync(path.dirname(OUT_PATH), { recursive: true });
  fs.writeFileSync(OUT_PATH, outContent, 'utf8');

  console.log('Sincronización completada desde:', relSource);
  console.log('Resumen:', JSON.stringify(stats, null, 2));
  console.log('\nAgentes con vacaciones 2027 cargadas:');
  Object.values(sortedByDni).forEach(r => {
    console.log(`  - ${r.nombre} (${r.dni}): ${r.aceptadas.length} aceptadas [${r.aceptadas.join(', ')}]${r.pendientes.length ? ` | ${r.pendientes.length} pendientes [${r.pendientes.join(', ')}]` : ''}`);
  });
}

main();
