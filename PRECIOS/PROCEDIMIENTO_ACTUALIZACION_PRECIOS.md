# Trazabilidad y Procedimiento de Actualización de Tarifas (`PRECIOS/`)

Este documento registra:
1. La **trazabilidad completa** de la actualización de tarifas realizada a partir de los archivos locales de `PRECIOS/` (diciembre 2026).
2. Las **ofertas pendientes de integración** y la decisión requerida para cada una.
3. El **procedimiento estándar** para futuras actualizaciones manuales de la carpeta `PRECIOS/`.

---

## 1. Reglas de referencia aplicadas

- **Ámbito territorial:** Exclusivamente **Península / General**. Se excluyen variantes específicas de Canarias, Baleares, Ceuta, Melilla y diferencias provinciales.
- **Impuestos:** Todos los importes del catálogo compartido `BASE` en `index.html` están expresados **sin impuestos** (el motor `calcComp()` aplica IE 5,11% e IVA seleccionado).
- **Equivalencia oficial de unidades y días facturados (`DAYS_PER_YEAR = 365`, `MONTHS_PER_YEAR = 12`):**
  - Tarifas anuales (`€/kW·año`, p. ej. Iberdrola): `diario = anual / 365`.
  - Tarifas mensuales (`€/kW·mes` o `€/mes`, p. ej. Endesa y Naturgy Luz, Gas TF Iberdrola/Endesa, cuotas SVA): `diario = (mensual × 12) / 365` (equivalencia exacta año natural de 365 días = 12 meses, es decir, `30,4167` días/mes, evitando el sesgo de dividir meses por 30).
  - Tarifas diarias originales (`€/día`, p. ej. Naturgy Gas `G0001`): se conservan íntegras sin conversión.
  - Anualización de ahorro en comparativa y PDF: `ahorroAnual = ahorro × (365 / dias)` (coherente para facturas de 28, 30, 31, 60 o cualquier número de días).
- **Clasificación por modalidad (compartida entre Condiciones, Comparativas y PDF):**
  - **Residencial:** Luz (tarifas generales/residenciales + Iberdrola) y **todo el Gas**.
  - **CIFs/Pymes:** **Únicamente Luz** (tarifas cuyo nombre contenga `CIF`, `PYME` o `PYMES` + todas las tarifas de luz de **Iberdrola**).
  - **CCPP (Comunidades de Propietarios):** No se mezclan automáticamente en Residencial ni CIFs/Pymes; quedan documentadas como pendientes hasta definir criterio de negocio.
- **No eliminación:** No se eliminan tarifas vigentes que no aparezcan en estos archivos (p. ej. Repsol, Gana Energía, Endesa Solar Plus, Naturgy Fijo Luz 24h CIF).

---

## 2. Trazabilidad de cambios — Actualización Diciembre 2026

### 2.1 Iberdrola España (Evaria)
- **Archivo origen:** `PRECIOS/01122026 Ofertas Diciembre.pdf` (página 1)
- **Vigencia:** `01/12/2026` · **Ámbito:** Península · **Impuestos:** Sin impuestos
- **Modalidad:** Luz en **Residencial y CIFs/Pymes** (excepción general Iberdrola); Gas exclusivamente en **Residencial**.

| Tarifa / Código | Concepto | Valor anterior | Valor nuevo (exacto) | Notas / Condiciones |
|---|---|---|---|---|
| **Plan Especial** (`2.0TD_2 Plan Especial plus 15%TE 1p`, ≤10 kW) | TP1 / TP2 | `0,108 €/kW·día` (`39,42 €/kW·año`) | **`39,49 €/kW·año`** (`0,108192 €/kW·día`) | Conversión `39,49 / 365` |
| **Plan Especial** (2.0TD) | TE Base / Sin SVA (15%) / Con SVA (20%) | `0,181125` / `0,153` / `0,144` | **`0,181125`** / **`0,153956`** / **`0,144900 €/kWh`** | Sin truncamiento; Dto. `15% s/TE (+5% PyS)` · Exc. `0,05 €/kWh` |
| **Plan Especial 2.1TD (10-15 kW)** (`2.1TD_3 Plan Especial plus 15%TE 1p`) | Nueva (auto en comparador si `10 < P1 ≤ 15 kW`) | — | TP `39,49 €/kW·año` (`0,108192 €/día`) · TE Base `0,201125` · Sin `0,170956` · Con `0,160900` | Dto. `15% s/TE (+5% PyS)` · Exc. `0,05` |
| **Impulsa 24h** (`2.0TD_2 / 2.1TD_3`, ≤15 kW) | Nueva (reincorporada por PDF dic 2026) | Descatalogada anteriormente | TP `41,49 €/kW·año` (`0,113671 €/día`) · TE Base `0,214143` · Sin (20%) `0,171314` · Con (30%) `0,149900` | Dto. `20% s/TE (+10% PyS)` · Exc. `0,05` |
| **Plan Estable** (`2.0TD_2 / 2.1TD_3`, ≤15 kW) | Nueva | — | TP `39,49 €/kW·año` (`0,108192 €/día`) · TE Base `0,213200` · Sin (15%) `0,181220` · Con (25%) `0,159900` | Dto. `15% s/TE (+10% PyS)` · Exc. `0,05` |
| **Plan Supertranquilidad** (`2.0TD_2 / 2.1TD_3`, ≤15 kW) | Nueva | — | TP `39,49 €/kW·año` (`0,108192 €/día`) · TE Base `0,219867` · Sin (15%) `0,186887` · Con (25%) `0,164900` | Dto. `15% s/TE (+10% PyS)` · Exc. `0,05` |
| **Plan Hogar Especial** (`2.0TD_2 / 2.1TD_3`) | Nueva | — | TP1 `31,00` (`0,084932`) / TP2 `19,99` (`0,054767 €/día`) · TE 2.0TD `0,252824` (`0,214900` / `0,202259`) · 2.1TD `0,257824` (`0,219150` / `0,206259`) | Dto. `15% s/TE (+5% PyS)` · Exc. `0,05` |
| **Plan Exclusivo 15%TE/TP (2.1TD 10-15 kW)** (`2.1TD_3`) | Nueva (solo `10 < P1 ≤ 15 kW`) | — | TP1 `43,99` / TP2 `31,99 €/kW·año` · TE `0,246941` (`0,209900` / `0,197553`) | Dto. `15% (+5% PyS)` aplica a **TE y TP** |
| **Iberdrola Gas RL1** (`RL.1 Exclusivo 10%TF/TV`) | TF / TV / Dto. | TF `0,218333 €/día` (`6,55/30`) **sin dto.** · TV `0,140587` (-10%/-15%) | TF Base `6,55 €/mes` (`0,215342 €/día`) · **Sin PMG (-10% TF/TV):** TF `5,90 €/mes` (`0,193808 €/día`), TV `0,126528` · **Con PMG (-15% TF/TV):** TF `5,57 €/mes` (`0,183041 €/día`), TV `0,119499` | PDF dic 2026 indica explícitamente `10% Tf/Tv (15% Tf/Tv si PMG)` |
| **Iberdrola Gas RL2** (`RL.2 Exclusivo 10%TF/TV`) | TF / TV / Dto. | TF `0,372667 €/día` **sin dto.** · TV `0,139244` (-10%/-15%) | TF Base `11,18 €/mes` (`0,367562 €/día`) · **Sin PMG (-10% TF/TV):** TF `10,06 €/mes` (`0,330805`), TV `0,125320` · **Con PMG (-15% TF/TV):** TF `9,50 €/mes` (`0,312427`), TV `0,118357` | `10% Tf/Tv (15% Tf/Tv si PMG)` |
| **Iberdrola Gas RL3** (`RL.3 Exclusivo 10%TF/TV`) | TF / TV / Dto. | TF `0,717667 €/día` **sin dto.** · TV `0,139244` (-10%/-15%) | TF Base `21,53 €/mes` (`0,707836 €/día`) · **Sin PMG (-10% TF/TV):** TF `19,38 €/mes` (`0,637052`), TV `0,125320` · **Con PMG (-15% TF/TV):** TF `18,30 €/mes` (`0,601660`), TV `0,118357` | `10% Tf/Tv (15% Tf/Tv si PMG)` |

### 2.2 Endesa Energía, S.A.U.
- **Archivo origen:** `PRECIOS/20261202_Multioferta_CCPP_ES (1).pdf` (páginas 1 y 2 · Código `021226` · Editado `02/12/2026`)
- **Vigencia:** `03/12/2026 – 03/01/2027` · **Ámbito:** Península (excluyendo particularidades provinciales) · **Impuestos:** Sin impuestos
- **Modalidad:** Todas las tarifas de luz y gas integradas corresponden a **Residencial** (ninguna contiene `CIF`/`PYME`/`PYMES`).

| Tarifa / Código | Concepto | Valor anterior | Valor nuevo (exacto) | Notas / Condiciones |
|---|---|---|---|---|
| **Luz 24H** (`021226`, Pc ≤ 15 kW) | TP1 / TP2 | `0,098 €/kW·día` | **`3,050 €/kW·mes`** (`0,100274 €/kW·día`) | Conversión `3,050 × 12 / 365` |
| **Luz 24H** | TE Base / Sin mant. (-10% 1a) / Con mant. (-13% 1a) | `0,188878` / `0,1700` / `0,1643` | **`0,188878`** / **`0,169990`** / **`0,164324 €/kWh`** | Compromiso 24m; tras 1er año aplica base `0,188878` · Promo Navidad 100% TE (22 dic–6 ene) · Sin permanencia |
| **Tarifa Luz 3 Periodos** (`021226`, Pc ≤ 15 kW) | **Nueva** (Residencial) | — | TP1/TP2 **`2,849 €/kW·mes`** (`0,093666 €/día`) · Base P1 `0,295823` / P2 `0,203597` / P3 `0,161729` · Con mant. (-3% 1a): `0,286948` / `0,197489` / `0,156877` | Compromiso 12m; tras 1er año aplica base · Sin permanencia |
| **Luz 24h Mini (Segundos Domicilios)** (`021226`, Pc ≤ 15 kW) | TP1 / TP2 y TE | TP `0,093` / `0,027` · TE Base `0,28` · Sin `0,168` · Con `0,159` | TP1 **`2,849 €/kW·mes`** (`0,093666`) / TP2 **`0,849 €/kW·mes`** (`0,027912`) · TE Base `0,280000` · Sin (40%) **`0,168000`** · Con (43%) **`0,159600 €/kWh`** | Conserva bloqueo operativo `> 120 kWh/mes` (PDF: 30% s/1.500 kWh/año = 125 kWh/mes) · Compromiso 24m |
| **Solar Plus** | Conservada vigente | `0,164` / `0,145` · TP `0,091` | Sin cambios | No figura en PDF `021226`; se conserva intacta |
| **Gas Endesa RL1** (`021226`) | TF / TV / Dtos. 1er año | TF `0,25` (`7,50/30`) · TV `0,096` (sin dto.) | TF **`7,50 €/mes`** (`0,246575 €/día`, sin dto.) · TV Base **`0,116500`** · Sin mant. (-10%): **`0,104850`** · Con mant. (-13%): **`0,101355 €/kWh`** | Dtos. 1er año s/TV (posteriormente base) · Dual Gas Península (informativo): +10% (+20% si ya tiene luz) |
| **Gas Endesa RL2** (`021226`) | TF / TV / Dtos. 1er año | TF `0,486667` (`14,60/30`) · TV `0,095` (sin dto.) | TF **`14,60 €/mes`** (`0,480000 €/día`, sin dto.) · TV Base **`0,116056`** · Sin mant. (-10%): **`0,104450`** · Con mant. (-13%): **`0,100969 €/kWh`** | Dtos. 1er año s/TV · Sin permanencia |
| **Gas Endesa RL3** (`021226`) | TF / TV / Dtos. 1er año | TF `1,023333` (`30,70/30`) · TV `0,094` (sin dto.) | TF **`30,70 €/mes`** (`1,009315 €/día`, sin dto.) · TV Base **`0,115500`** · Sin y con mant. (-10%): **`0,103950 €/kWh`** | **Salvo RL.3:** el PDF excluye expresamente el +3% de Servicio en RL.3 |

### 2.3 Naturgy (Mercado Residencial · Tarifas Generales)
- **Archivo origen:** `PRECIOS/97e5ba99-96a2-4df2-b00b-e5a0eaecfd2d.jfif` (tabla única: Mercado Residencial · Tarifas Generales)
- **Ámbito:** Península / General · **Impuestos:** Sin impuestos
- **Modalidad:** Todas las tarifas de la imagen son **Residencial** (se conserva `Fijo Luz 24h (CIF)` en **CIFs/Pymes**).

| Tarifa / Código | Concepto | Valor anterior | Valor nuevo (exacto) | Notas / Condiciones |
|---|---|---|---|---|
| **Por Uso Luz** (`E0001`, 2.0TD) | TP1 / TP2 / TE | TP1 `0,123` / TP2 `0,0615` · TE `0,148` | TP1 **`3,742151 €/kW·mes`** (`0,123030 €/día`) · TP2 **`1,872524 €/kW·mes`** (`0,061562 €/día`) · TE **`0,148000 €/kWh`** | Conversión `× 12 / 365`; corregido error antiguo del bot que mostraba `0,1230 €/kWh` |
| **Tarifa Noche Luz ECO** (`E0004`, 2.0TD) | **Nueva** (Residencial, 3 periodos fija) | — | TP1 **`3,742151 €/kW·mes`** (`0,123030`) · TP2 **`1,872524 €/kW·mes`** (`0,061562`) · TE P1 `0,218000` / P2 `0,145000` / P3 `0,110000 €/kWh` | Integrada en Condiciones, Comparativas, PDF y Bot |
| **Tarifa Dinámica Luz** (`E0014`, 2.0TD) | **Nueva** (solo informativa en Condiciones) | — | TP1 **`3,223410 €/kW·mes`** (`0,105975`) · TP2 **`0,975161 €/kW·mes`** (`0,032060`) · TE **`Indexada`** | No se inventan precios fijos; simulación en comparador pendiente |
| **Fijo Luz 24h (CIF)** | Conservada vigente (CIFs/Pymes) | TE `0,209` · TP `0,122 / 0,043` | Sin cambios | La tabla es solo Mercado Residencial |
| **Gas Por Uso RL1** (`G0001`, ≤5 MWh/año) | TF / TV | TF `0,175233 €/día` · TV `0,101000` | TF **`0,174959 €/día`** · TV **`0,101000 €/kWh`** | Precio original en `€/día` |
| **Gas Por Uso RL2** (`G0001`, ≤15 MWh/año) | TF / TV | TF `0,314118 €/día` · TV `0,098902` | TF **`0,313569 €/día`** · TV **`0,098902 €/kWh`** | Precio original en `€/día` |
| **Gas Por Uso RL3** (`G0001`, ≤50 MWh/año) | TF / TV | TF `0,678697 €/día` · TV `0,095462` | TF **`0,677710 €/día`** · TV **`0,095462 €/kWh`** | Precio original en `€/día` |

---

## 3. Ofertas pendientes de integración y decisiones necesarias

1. **Ofertas exclusivas de Comunidades de Propietarios (CCPP):**
   - **Iberdrola** (`01122026 Ofertas Diciembre.pdf`, p. 1): `2.0TD_2 Plan Estable Comunidades de Propietarios`, `2.1TD_3 Plan Estable Comunidades de Propietarios`, `3.0TD Comunidad Impulsa`, `3.0TD Comunidad Optima`.
   - **Endesa** (`20261202_Multioferta_CCPP_ES (1).pdf`, p. 1): Descuento promocional del `10%` de **Tempo Open** exclusivo para Pequeños Negocios y Comunidades de Propietarios (CCPP).
   - **Motivo y decisión requerida:** Las modalidades actuales son únicamente **Residencial** y **CIFs/Pymes**; clasificar una tarifa exclusiva de CCPP en cualquiera de ellas permitiría presupuestarla erróneamente a particulares o empresas que no son comunidad de propietarios. **Decisión necesaria:** confirmar si se creará una modalidad específica para CCPP o si se habilitará un filtro/verificación explícita de titularidad CCPP dentro de CIFs/Pymes.

2. **Tarifas de 6 periodos (`3.0TD` > 15 kW y `6.1TD` Alta Tensión):**
   - **Iberdrola** (`01122026 Ofertas Diciembre.pdf`, p. 1): `3.0TD Impulsa 24h+`, `3.0TD Impulsa Zero+`, `3.0TD Impulsa Negocios`, `3.0TD Impulsa Nocturna`, `6.1TD Plan Exclusivo 15%TE`, `6.1TD Plan Especial 15%TE`.
   - **Endesa** (`20261202_Multioferta_CCPP_ES (1).pdf`, p. 1): `Tempo Open Pc > 15 kW` (6 periodos de potencia P1–P6 y 1 año de permanencia).
   - **Motivo y decisión requerida:** El formulario del comparador dispone únicamente de 2 periodos de potencia (`P1`, `P2`) y 3 periodos de energía (`P1`, `P2`, `P3`). **Decisión necesaria:** confirmar si se ampliará el comparador CIFs/Pymes con un modo 6 periodos (`3.0TD`/`6.1TD`).

3. **Tarifas con tramos o reglas no modelables con los campos actuales:**
   - **Iberdrola `Plan Más Ahorro`** (`2.0TD`/`2.1TD`): descuento escalonado `10%/15%/20%/25%/30% (+5% PyS)` sin tabla de umbrales de consumo en el PDF.
   - **Iberdrola `Plan Ahorro Inteligente 8 horas`**, **`Plan Volver Vacaciones`**, **`Plan Solar` (franja solar/no solar)**: requieren reparto de consumo en franjas personalizadas (8h elegidas, días vacacionales o horas solares) distintas a P1/P2/P3.
   - **Iberdrola `Plan Ahorro Eficiente`** (`0,129294 / 0,232956 / 0,267956`): orden creciente entre los 3 precios sin indicar explícitamente en el PDF a qué periodo (P1/P2/P3) corresponde cada uno.
   - **Endesa `Tarifa Recarga en Casa`** (`Pc ≤ 15 kW`, cuota `24,65 €/mes` incl. hasta `216,99 kWh/mes` con tope 60% del consumo y dto. 30% sobre cuota si contrata Punto de Recarga Endesa): requiere dato de contratación de Punto de Recarga y verificación del tope del 60%.
   - **Endesa `Tempo Open Pc ≤ 15 kW`**: depende de 5 opciones horarias elegidas por el cliente y curva horaria REE.
   - **Endesa variantes `Luz 24h` 3A / 5A / AD / ML**: `AD` es exclusiva de altas nuevas (sin suministro previo), `ML` es exclusiva de retención, y `3A`/`5A` tienen compromiso de precio 36/60 meses sin indicarse uso comercial estándar frente a la principal 24m.
   - **Naturgy `Tarifa Dinámica Luz (E0014)`** (simulación en comparador) e **Iberdrola Gas `RL.4 / RL.5 / RL.6 Indexada`**: son tarifas indexadas sin fórmula completa ni precio de mercado/margen fijo para presupuestar; `E0014` figura en Condiciones solo como informativa.

---

## 4. Procedimiento estándar para futuras actualizaciones de `PRECIOS/`

Cuando lleguen nuevos PDFs o imágenes a la carpeta `PRECIOS/`:

1. **Inventario y verificación documental:**
   - Listar los archivos en `PRECIOS/` y leer **todas** las páginas, tablas, notas al pie y condiciones legales (revisar visualmente cualquier tabla con múltiples columnas o descuentos encadenados).
   - Registrar de cada archivo: comercializadora, código de tarifa, fecha de edición, **vigencia** (`desde – hasta`), ámbito territorial y si los precios incluyen o excluyen impuestos.
2. **Filtro territorial y de modalidad:**
   - Tomar exclusivamente la referencia **Península / General**. Descartar Canarias, Baleares, Ceuta, Melilla y descuentos provinciales sin referencia general peninsular.
   - Aplicar la clasificación compartida `getTariffAllowedModalities(cia, tariffName, supplyType)` en `index.html`:
     - Gas → solo **Residencial**.
     - Luz Iberdrola → **Residencial y CIFs/Pymes** (respetando restricciones expresas).
     - Luz con `CIF` / `PYME` / `PYMES` → solo **CIFs/Pymes**.
     - Resto de luz → solo **Residencial**.
     - Ofertas exclusivas **CCPP** o de 6 periodos (`3.0TD`/`6.1TD`) → documentar como pendientes salvo decisión expresa.
3. **Comparación contra el catálogo existente (`BASE` en `index.html`):**
   - Contrastar vigencia, precios base, descuentos (concepto sobre el que aplican y duración), servicios obligatorios/opcionales y permanencia contra `BASE`.
   - **Evitar duplicados:** actualizar la entrada existente si coincide en compañía + tarifa + peaje; añadir nueva entrada únicamente si es una oferta distinta suficientemente documentada.
   - **No borrar** tarifas de otras compañías ni tarifas vigentes que simplemente no figuren en el nuevo lote.
   - Si un dato es ilegible, ambiguo o contradictorio, conservar el valor vigente y anotar la duda en la sección de pendientes.
4. **Actualización en fuente única (`BASE`) y trazabilidad:**
   - Actualizar los valores originales (`tp1_anual`, `tp1_mes`, `tf_mes`, `te`, `desc_sin`, `desc_con`, `vigencia`, `fuente`) en `BASE` usando `annualToDaily` (`÷ 365`) y `monthlyToDaily` (`× 12 / 365`). No aplicar dos veces un descuento ya incluido en el precio.
   - Sincronizar `SEARCH_INDEX` y el bloque `TARIFFS_DATA` / respuestas del chatbot en `index.html`.
   - Actualizar la tabla de trazabilidad de este documento indicando valor anterior, valor nuevo, archivo, página/tabla y vigencia.
5. **Validación y publicación:**
   - Ejecutar `powershell -ExecutionPolicy Bypass -File .\tests\test_functional_suite.ps1` y verificar que pasan todas las pruebas (incluyendo cálculos con distintos días facturados, modalidad Residencial vs CIFs/Pymes y coherencia Condiciones / Comparativas / PDF).
   - Confirmar que no se han modificado comisiones del personal (`#panel-telemarketing`), fuentes Google ni autenticación.
   - Hacer commit con resumen de cambios y publicar en `origin/main`.
