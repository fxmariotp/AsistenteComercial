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
  - **Residencial:** Luz (tarifas generales/residenciales + Iberdrola + Gana Energía) y **todo el Gas**.
  - **CIFs/Pymes:** **Únicamente Luz** (tarifas cuyo nombre contenga `CIF`, `PYME` o `PYMES` + todas las tarifas de luz de **Iberdrola** y **Gana Energía**).
  - **CCPP (Comunidades de Propietarios):** No se mezclan automáticamente en Residencial ni CIFs/Pymes; quedan documentadas como pendientes hasta definir criterio de negocio.
- **No eliminación:** No se eliminan tarifas vigentes que no aparezcan en estos archivos (p. ej. Repsol, Gana Energía, Endesa Solar Plus, Naturgy Fijo Luz 24h CIF).

---

## 2. Trazabilidad de cambios — Actualización 16 de Diciembre 2026

### 2.1 Iberdrola España (Evaria)
- **Archivo origen:** `PRECIOS/16122026 Ofertas Diciembre.pdf` (página 1)
- **Vigencia:** `16/12/2026` · **Ámbito:** Península · **Impuestos:** Sin impuestos
- **Modalidad:** Luz en **Residencial y CIFs/Pymes** (excepción general Iberdrola); Gas exclusivamente en **Residencial**.

| Tarifa / Código | Concepto | Valor anterior (`01/12/2026`) | Valor nuevo exacto (`16/12/2026`) | Notas / Condiciones |
|---|---|---|---|---|
| **Plan Especial** (`2.0TD_2 Plan Especial plus 15%TE 1p`, ≤10 kW) | TP1 / TP2 | `39,49 €/kW·año` (`0,108192 €/día`) | **`40,99 €/kW·año`** (`0,112301 €/kW·día`) | Conversión `40,99 / 365` |
| **Plan Especial** (2.0TD) | TE Base / Sin SVA (15%) / Con SVA (20%) | `0,181125` / `0,153956` / `0,144900` | **`0,193625`** / **`0,164581`** / **`0,154900 €/kWh`** | Dto. `15% s/TE (+5% PyS)` · Exc. `0,05 €/kWh` |
| **Plan Especial 2.1TD (10-15 kW)** (`2.1TD_3 Plan Especial plus 15%TE 1p`) | TP1 / TP2 y TE | TP `39,49` · TE `0,201125` (`0,170956` / `0,160900`) | TP **`40,99 €/kW·año`** (`0,112301 €/día`) · TE Base **`0,213625`** · Sin **`0,181581`** · Con **`0,170900 €/kWh`** | Dto. `15% s/TE (+5% PyS)` · Exc. `0,05` |
| **Impulsa 24h** (`2.0TD_2 / 2.1TD_3`, ≤15 kW) | TP1 / TP2 y TE | TP `41,49` (`0,113671`) · TE `0,214143` (`0,171314` / `0,149900`) | TP **`42,99 €/kW·año`** (`0,117781 €/día`) · TE Base **`0,228429`** · Sin (20%) **`0,182743`** · Con (30%) **`0,159900 €/kWh`** | Dto. `20% s/TE (+10% PyS)` · Exc. `0,05` |
| **Plan Estable** (`2.0TD_2 / 2.1TD_3`, ≤15 kW) | TP1 / TP2 y TE | TP `39,49` · TE `0,213200` (`0,181220` / `0,159900`) | TP **`40,99 €/kW·año`** (`0,112301 €/día`) · TE Base **`0,226533`** · Sin (15%) **`0,192553`** · Con (25%) **`0,169900 €/kWh`** | Dto. `15% s/TE (+10% PyS)` · Exc. `0,05` |
| **Plan Supertranquilidad** (`2.0TD_2 / 2.1TD_3`, ≤15 kW) | TP1 / TP2 y TE | TP `39,49` · TE `0,219867` (`0,186887` / `0,164900`) | TP **`40,99 €/kW·año`** (`0,112301 €/día`) · 2.0TD TE **`0,233300`** (`0,198305` / `0,174975`) · 2.1TD TE **`0,233200`** (`0,198220` / `0,174900`) | Dto. `15% s/TE (+10% PyS)` · Exc. `0,05` · 2.1TD diferenciado automáticamente |
| **Plan Hogar Especial** (`2.0TD_2 / 2.1TD_3`) | TP1 / TP2 y TE | TP `31,00 / 19,99` · TE `0,252824` / `0,257824` | TP `31,00` (`0,084932`) / `19,99` (`0,054767 €/día`) · 2.0TD TE **`0,264589`** (`0,224901` / `0,211671`) · 2.1TD TE **`0,269588`** (`0,229150` / `0,215670`) | Dto. `15% s/TE (+5% PyS)` · Exc. `0,05` |
| **Plan Exclusivo 15%TE/TP (2.1TD 10-15 kW)** (`2.1TD_3`) | TP1 / TP2 y TE | TP1 `43,99` / TP2 `31,99` · TE `0,246941` | TP1 `43,99` (`0,120521`) / TP2 **`34,99 €/kW·año`** (`0,095863 €/día`) · TE `0,246941` (`0,209900` / `0,197553`) | Dto. `15% (+5% PyS)` aplica a **TE y TP** |
| **Iberdrola Gas RL1 / RL2 / RL3** (`Exclusivo 10%TF/TV`) | TF / TV / Dto. | RL1 `6,55` / `0,140587` · RL2 `11,18` / `0,139244` · RL3 `21,53` / `0,139244` | **Sin cambios** (`10% Tf/Tv`, `15% Tf/Tv si PMG`) | Confirmado en `16122026 Ofertas Diciembre.pdf` (p. 1) |

### 2.2 Endesa Energía, S.A.U.
- **Archivo origen:** `PRECIOS/20261211_Multioferta_CCPP_ES.pdf` (páginas 1 y 2 · Código **`11122026`** · Editado `11/12/2026`)
- **Vigencia:** `03/12/2026 – 03/01/2027` · **Ámbito:** Península (excluyendo particularidades provinciales como Murcia) · **Impuestos:** Sin impuestos
- **Modalidad:** Todas las tarifas de luz y gas integradas corresponden a **Residencial** (ninguna contiene `CIF`/`PYME`/`PYMES`).
- **Comparación frente a `021226`:** Todos los precios, descuentos y condiciones de **Luz 24H**, **Tarifa Luz 3 Periodos**, **Luz 24h Mini** y **Gas Endesa RL.1–RL.3** permanecen idénticos; se actualiza la referencia documental al código **`11122026`** (`20261211_Multioferta_CCPP_ES.pdf`). El *Descuento Aliados y Colectivos* (5% 1 año) excluye expresamente a Agentes Comerciales y Retail, por lo que no se aplica.

| Tarifa / Código | Concepto | Valor anterior (`021226`) | Valor vigente (`11122026`) | Notas / Condiciones |
|---|---|---|---|---|
| **Luz 24H** (`11122026`, Pc ≤ 15 kW) | TP1 / TP2 y TE | TP `3,050 €/kW·mes` (`0,100274 €/día`) · TE `0,188878` (`0,169990` / `0,164324`) | **Sin cambios** (actualizado código `11122026`) | Compromiso 24m; tras 1er año base `0,188878` · Promo Navidad 100% TE (22 dic–6 ene) · Sin permanencia |
| **Tarifa Luz 3 Periodos** (`11122026`, Pc ≤ 15 kW) | TP1 / TP2 y TE | TP `2,849 €/kW·mes` (`0,093666 €/día`) · Base `0,295823 / 0,203597 / 0,161729` · Con mant. `-3%`: `0,286948 / 0,197489 / 0,156877` | **Sin cambios** (actualizado código `11122026`) | Compromiso 12m; tras 1er año aplica base · Sin permanencia |
| **Luz 24h Mini (Segundos Domicilios)** (`11122026`, Pc ≤ 15 kW) | TP1 / TP2 y TE | TP1 `2,849` (`0,093666`) / TP2 `0,849 €/kW·mes` (`0,027912`) · TE Base `0,280000` · Sin `0,168000` (40%) · Con `0,159600` (43%) | **Sin cambios** (actualizado código `11122026`) | Bloqueo operativo `> 120 kWh/mes` (PDF: 30% s/1.500 kWh/año) · Compromiso 24m |
| **Solar Plus** | Conservada vigente | `0,164` / `0,145` · TP `0,091` | **Sin cambios** | No figura en PDF `11122026`; se conserva intacta |
| **Gas Endesa RL1 / RL2 / RL3** (`11122026`) | TF / TV / Dtos. 1er año | RL1 `7,50` / `0,116500` (-10%/-13%) · RL2 `14,60` / `0,116056` (-10%/-13%) · RL3 `30,70` / `0,115500` (-10%/-10%, Salvo RL.3) | **Sin cambios** (actualizado código `11122026`) | Dtos. 1er año s/TV (TF sin dto.) · Sin permanencia |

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

### 2.4 Gana Energía (Luz — Residencial y CIFs/Pymes)
- **Archivos origen:** `PRECIOS/Tarifa 24 horas Gana Energia (1).PNG` y `PRECIOS/Tarifa precio de mercad  Gana Energia (2).PNG`
- **Vigencia:** `16/12/2026` · **Ámbito:** Península · **Impuestos:** Sin impuestos
- **Modalidad:** Ambas tarifas de luz (**Plan 24 Horas** y **Precio de Mercado**) disponibles en **Residencial y CIFs/Pymes** (misma tarifa hasta 15 kW); **Gana Gas RL1–RL3** permanece exclusivamente en **Residencial** sin cambios.

| Tarifa | Concepto | Valor anterior | Valor nuevo exacto (`16/12/2026`) | Notas / Condiciones |
|---|---|---|---|---|
| **Plan 24 Horas** (≤ 15 kW) | TE / TP1 / TP2 / Exc. | TE `0,149` · TP `0,099 / 0,099 €/día` · Exc. `0,06` | **Sin cambios** (`0,149 €/kWh`, TP `0,099 / 0,099 €/kW·día`, Exc. `0,06 €/kWh`) | Precio fijo 12 meses · Sin horarios · Sin permanencia · Ahora en **Residencial y CIFs/Pymes** |
| **Precio de Mercado** (≤ 15 kW) | TE (media últimos 6 meses) | P1 `0,184` / P2 `0,196` / P3 `0,274` (orden invertido) | **P1 (Punta) `0,301`** / **P2 (Llano) `0,220`** / **P3 (Valle) `0,206 €/kWh`** | Corregida correspondencia Punta/Llano/Valle y actualizados precios medios 6m |
| **Precio de Mercado** | Potencia (según BOE) y Cuota gestión | TP `0,076 / 0,002 €/día` · Gestión `5,00 €/mes` | TP **`0,076 / 0,002 €/kW·día`** · Cuota gestión **`0,20 €/día`** | Sin permanencia · Exc. `0,06 €/kWh` · Devolución `5 €/mes` en carburante · Ahora en **Residencial y CIFs/Pymes** |

### 2.5 Repsol Comercializadora (Actualización 17 de Diciembre 2026)
- **Archivo origen:** `PRECIOS/Fichas_Repsol_Luz_BateriaVirtual_Gas.pdf` (6 páginas)
- **Ámbito:** Península · **Impuestos:** Sin impuestos
- **Modalidad:** Todas las tarifas del PDF son **Residencial** (`2.0TD` y `RL.1`). Se conservan intactas las tarifas de Repsol no incluidas en este PDF (`Tarifa Indexada`, `Tarifa Sin Horarios PYME (CIF)`, `Gas Ahorro RL2` y `Gas Ahorro RL3`). *(Nota operativa: el bloqueo temporal de cupo de ventas de Repsol hasta `29/12/2026 00:00` se mantiene activo).*

| Tarifa / Código | Concepto | Valor anterior | Valor nuevo exacto (PDF) | Notas / Condiciones |
|---|---|---|---|---|
| **Tarifa Tranquilísima** (`S-0007497767`, `2.0TD < 10 kW`, págs. 1–2) | TE / TP1–TP2 / SVA | TE `0,1399` · TP `0,091507` · SVA `5,78 €/mes` | **Sin cambios de importe:** TE **`0,1399 €/kWh`** · TP **`33,40 €/kW·año`** (`0,091507 €/kW·día`) · SVA **`5,78 €/mes`** (2 primeros meses 100% dto.) | Añadido código `S-0007497767`, conversión exacta `annualToDaily(33.40)` y referencia documental (fecha ficha `14/11/2026`) |
| **Tarifa Solar (Batería Virtual)** (`S-0007500595`, `2.0TD < 15 kW`, págs. 3–4) | **Tu Asistente 24h Plus (SVA)** | **`6,99 €/mes`** | **`5,78 €/mes`** (2 primeros meses sin coste) | **Precio SVA rebajado** de `6,99` a `5,78 €/mes` (actualizado en `BASE`, comparador, PDF y pie de Condiciones). Resto sin cambios: TE `0,1699 €/kWh`, TP `36,40 €/kW·año` (`0,099726 €/kW·día`), Cuota BV `1,99 €/mes`, Excedentes `0,06 €/kWh` (fecha ficha `16/11/2026`) |
| **Gas Ahorro RL1** (`S-0007497768`, `RL.1 ≤ 5.000 kWh/año`, págs. 5–6) | TF / TV / SVA Gas | TF `6,90 €/mes` (`0,230000 €/día`, ÷30) · TV `0,0899` · SVA `9,08 €/mes` | TF **`6,90 €/mes`** → **`0,226849 €/día`** (`monthlyToDaily(6.90)`) · TV **`0,0899 €/kWh`** · SVA **`9,08 €/mes`** | Ajustada equivalencia diaria de 30 días a calendario oficial `365/12`; sin descuento ni cashback en esta acción; revisión bienal RITE incluida (fecha ficha `14/11/2026`) |

---

## 3. Ofertas pendientes de integración y decisiones necesarias

1. **Ofertas exclusivas de Comunidades de Propietarios (CCPP):**
   - **Iberdrola** (`16122026 Ofertas Diciembre.pdf`, p. 1): `2.0TD_2 Plan Estable Comunidades de Propietarios` (`39,49 €/kW·año`, TE `0,209999`), `2.1TD_3 Plan Estable Comunidades de Propietarios` (`39,49 €/kW·año`, TE `0,209900`), `3.0TD Comunidad Impulsa`, `3.0TD Comunidad Optima`.
   - **Motivo y decisión requerida:** Las modalidades actuales son únicamente **Residencial** y **CIFs/Pymes**; clasificar una tarifa exclusiva de CCPP en cualquiera de ellas permitiría presupuestarla erróneamente a particulares o empresas que no son comunidad de propietarios. **Decisión necesaria:** confirmar si se creará una modalidad específica para CCPP o si se habilitará un filtro/verificación explícita de titularidad CCPP dentro de CIFs/Pymes.

2. **Tarifas de 6 periodos (`3.0TD` > 15 kW y `6.1TD` Alta Tensión):**
   - **Iberdrola** (`16122026 Ofertas Diciembre.pdf`, p. 1): `3.0TD Impulsa 24h+`, `3.0TD Impulsa Zero+`, `3.0TD Impulsa Negocios`, `3.0TD Impulsa Nocturna`, `6.1TD Plan Exclusivo 15%TE`, `6.1TD Plan Especial 15%TE`.
   - **Endesa** (`20261211_Multioferta_CCPP_ES.pdf`, p. 1-2): `Tempo Open Pc > 15 kW` (6 periodos de potencia P1–P6, dto. promocional `3%/7%/10%` según canal y 1 año de permanencia).
   - **Motivo y decisión requerida:** El formulario del comparador dispone únicamente de 2 periodos de potencia (`P1`, `P2`) y 3 periodos de energía (`P1`, `P2`, `P3`). **Decisión necesaria:** confirmar si se ampliará el comparador CIFs/Pymes con un modo 6 periodos (`3.0TD`/`6.1TD`).

3. **Tarifas con tramos o reglas no modelables con los campos actuales:**
   - **Iberdrola `Plan Más Ahorro`** (`2.0TD` `0,222111` / `2.1TD` `0,232110`, TP `40,99`): descuento escalonado `10%/15%/20%/25%/30% (+5% PyS)` sin tabla de umbrales de consumo en el PDF.
   - **Iberdrola `Plan Ahorro Inteligente 8 horas`**, **`Plan Volver Vacaciones`**, **`Plan Solar` (franja solar/no solar)**: requieren reparto de consumo en franjas personalizadas (8h elegidas, días vacacionales o horas solares) distintas a P1/P2/P3.
   - **Iberdrola `Plan Ahorro Eficiente`** (`0,129294 / 0,257956 / 0,292956`, TP `40,99`): orden creciente entre los 3 precios sin indicar explícitamente en el PDF a qué periodo (P1/P2/P3) corresponde cada uno.
   - **Endesa `Tarifa Recarga en Casa`** (`Pc ≤ 15 kW`, cuota `24,65 €/mes` incl. hasta `216,99 kWh/mes` con tope 60% del consumo y dto. 30% sobre cuota si contrata Punto de Recarga Endesa): requiere dato de contratación de Punto de Recarga y verificación del tope del 60%.
   - **Endesa `Tempo Open Pc ≤ 15 kW`** (`11122026`: dto. promocional 3% clientes activos / 10% nuevas contrataciones sin permanencia): depende de 5 opciones horarias elegidas por el cliente y curva horaria REE.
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
   - Sincronizar `SEARCH_INDEX` y el catálogo compartido `BASE` en `index.html` (Condiciones, Comparativas y PDF).
   - Actualizar la tabla de trazabilidad de este documento indicando valor anterior, valor nuevo, archivo, página/tabla y vigencia.
5. **Validación y publicación:**
   - Ejecutar `powershell -ExecutionPolicy Bypass -File .\tests\test_functional_suite.ps1` y verificar que pasan todas las pruebas (incluyendo cálculos con distintos días facturados, modalidad Residencial vs CIFs/Pymes y coherencia Condiciones / Comparativas / PDF).
   - Confirmar que no se han modificado comisiones del personal (`#panel-telemarketing`), fuentes Google ni autenticación.
   - Hacer commit con resumen de cambios y publicar en `origin/main`.
