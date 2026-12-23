# Báscula de café (ESP32 + celda de carga + pantalla)

Proyecto inspirado en el [Water Tracker & Reminder](https://makerworld.com/es/models/3603669-water-tracker-reminder)
de Aaron Broom (hardware, guía de montaje) y [todayicreated/water-tracker](https://github.com/todayicreated/water-tracker) (firmware MIT).

| Archivo | Qué es |
| --- | --- |
| `bascula.scad`, `preview.png` | Boceto v1 (varias celdas, pantalla redonda). Descartado. |
| `bascula_v2.scad`, `preview_v2.png` | Boceto v2: distribución del Water Tracker. |
| `img/` (comparación de pantallas, pantalla del firmware, conjunto, vista superior, controles, anatomía, interior con cables, esquema de conexiones, despiezado y piezas), `stl/` | Vista del conjunto v3 y las 8 piezas exportadas a STL (base, carcasa, plataforma, tapa, nervios, panel, pomo, botón). |
| `lab_conexiones.html` | **Laboratorio de conexiones**: cablea las placas con el ratón y comprueba el cableado contra los pines del firmware (cortocircuitos, tensiones peligrosas, cables cruzados o que faltan). Prueba: `tests/test_lab_conexiones.js` (Playwright; compara también los pines con `CoffeeScale.ino` y `build_opt.h`). |
| `lab_conexiones.html` (modo juego) | Botón **🎮 Modo juego**: niveles A–E, misiones, puntos, cronómetro, fallos, pistas, modo difícil y 1–3 estrellas. Test: `tests/test_lab_juego.js`. |
| `plano_cableado.pdf`, `img/plano_cableado.png` | **Plano para cablear**: la placa con los 33 cables numerados y una tabla en orden de montaje (de dónde a dónde, color del hilo, notas) con las comprobaciones antes de dar corriente. Se regenera desde `lab_conexiones.html` (botón "Plano numerado"). |
| `bascula_v4.scad`, `stl/v4/` | **Actual (v4)**: rediseño con consola inclinada. Ver la sección v4. |
| `modelo_v4.html` | Visor 3D: girar, separar piezas, ver por dentro. Se genera con `visor/construir.py`. |
| `tests/test_modelo_v4.py` | Piezas estancas, 231 parejas sin choque, tope de sobrecarga y holgura lateral. |
| `bascula_v3.scad` | Versión anterior: montaje con una celda de barra (extremo fijo a la base, extremo libre a la plataforma). 152 × 188 mm, plataforma útil ~142 × 142 mm, para el Hario V60 Termo 800 ml. |
| `firmware/CoffeeScale/` | Firmware con temporizador y modos de café. Ver su README. |

> `bascula_v3.scad` **sí compila** (OpenSCAD 2021.01) y pasa comprobaciones de choques entre piezas, pero no se ha impreso ni probado con piezas reales. El firmware **no se ha compilado ni probado**.

## v4: rediseño
Mismo tamaño (152 × 188 mm) y sitio para el V60 Termo de 800 ml. **Sin imprimir ni probar con piezas reales.** Las secciones v3.x de más abajo describen la versión anterior.

| Antes (v3) | Ahora (v4) |
| --- | --- |
| Pantalla plana de 1,47" | Consola a **22°** y pantalla de **1,9"** (170 × 320, ST7789V2, módulo de 51,2 × 27,3 mm). Mismos 320 px de largo: la interfaz no cambia y las cifras crecen un 26 % (reloj ~13 mm). `pantalla_19 = false` vuelve a la de 1,47" (y `TFT_WIDTH=172` en `build_opt.h`). |
| Rendija de 1,5 mm sobre la electrónica | **Faldón + brocal**: la plataforma cubre un borde de 5 mm; el agua escurre fuera. Ventana cerrada con un cristal de 1 mm pegado. Protege de salpicaduras, no es estanca. |
| Sin protección de la celda | **Tope**: la plataforma apoya en el brocal tras 0,8 mm. Se ajusta con el grosor de `separador`. |
| Sin apagado | Hueco para **interruptor** (izquierda) entre la salida de 5 V y VIN, y reposo a los 10 min con batería (se despierta girando el pomo). |
| 32 cables sueltos entre placas | ESP32 **soldado** en placa perforada de 5 × 7 cm con conectores JST-XH: pantalla (8), encoder (5), botón (2), HX711 (5) y alimentación (5 V, GND, medida de batería). |
| Pantalla, pomo y botón montados en la carcasa | Todo va en el **panel**, que se cablea fuera y se sujeta por dentro con 4 tornillos M2×5. |
| 11 nervios diagonales | **3 anillos** de TPU que agarran y sirven para centrar la jarra. |
| USB detrás | USB del ESP32 a la **derecha**; carga de la batería a la **izquierda**. |
| Patas lisas | Hueco para tacos de silicona de 12 mm. |

### Impresión
Cama de 200 × 200 mm o más (no la he partido para camas de 180 mm). PETG; anillos en TPU. Las piezas de `stl/v4/` ya vienen orientadas. Solo la **carcasa** necesita soportes (bajo la cubierta, el marco de la consola y las ventanas laterales). El `cristal` se puede cortar de acrílico de 1 mm.
Orden: 1) `panel` y `test_ajuste`, y prueba tus piezas en ellos; 2) lo demás.

### Montaje
1. Panel: cristal pegado, pantalla con su brida (2 × M2×8), encoder con su tuerca, interruptor MX, pomo y botón.
2. Base: celda con 2 × M5×12 desde abajo; placa con 4 × M2×5; HX711, batería y cargador con bridas.
3. Interruptor general y panel en la carcasa; enchufa los JST; carcasa a la base con 6 × BT2.6×8.
4. Separador y plataforma con 2 × M4×16. **Ajusta el tope:** una tarjeta bancaria (0,76 mm) debe pasar justa entre plataforma y brocal. Después, tapa y anillos.
5. Calibra con peso conocido **en el centro** y compara en las cuatro esquinas.

### Límites conocidos
- El tope limita el recorrido, no garantiza que la celda sobreviva a cualquier golpe: depende de cuánto flexe tu celda. Comprueba que con 2–3 kg la plataforma aún no toca.
- Los topes, el interruptor, la batería, el cargador y los agujeros de la placa usan medidas estimadas: están al principio del `.scad`.
- El hueco del zumbador está preparado, pero el firmware todavía no lo usa.
- Despertar del reposo reinicia el firmware: la báscula vuelve a la pantalla de inicio. La placa ESP32 sigue gastando algo en reposo; para guardarla, usa el interruptor.
- Con el USB del ordenador conectado al ESP32, deja el interruptor apagado.

## Montaje mecánico (de la guía del Water Tracker)
1. Base: celda de carga atornillada por abajo con 2 × M5×12 sobre un soporte (da holgura al extremo libre).
2. Electrónica sobre la base (ESP32 con 2 × M2×4; HX711 con cinta doble cara; pantalla con 2 × M2×8).
3. Carcasa exterior sobre la base con 6 × BT2.6×8 autorroscantes.
4. Plataforma atornillada al extremo libre de la celda con M4×12 (separador de 3 mm).
5. Tapa superior a presión, nervios, pomo y botón.

La plataforma **no debe rozar** la carcasa (holgura 1,5 mm). Todo el peso pasa por la celda.

## Si usas la celda de tu báscula rota
Compruébala con un multímetro y mide largo, sección y posición de los taladros. Las celdas de
barra suelen llevar M5 en el extremo fijo y M4 en el libre. Ajusta `cell_*`, `fix_h*` y `free_h`
en `bascula_v3.scad`. Si tu báscula tiene 4 celdas pequeñas (una por esquina), esta base no
sirve tal cual: avísame.

## Cableado
5 V por USB-C al ESP32 (pin VIN). El HX711, la pantalla y el encoder van a 3,3 V del ESP32.
Masa común. Pines en `firmware/CoffeeScale/README.md`. Fuente de 5 V sencilla: según la guía
original, los cargadores rápidos pueden no funcionar.

## Lista de compra (resumen)
ESP32-WROOM-32D · HX711 + celda de 5 kg (o la tuya) · pantalla 1.47" 172×320 ST7789 (DFRobot) ·
encoder con pulsador · interruptor MX low profile (botón azul) · conector USB-C hembra ·
tornillos 2×M5×12, 2×M4×12, 6×BT2.6×8, 2×M2×4, 4×M2×8. Los LEDs WS2812 son opcionales y mi
firmware no los usa.

## Tamaño para V60 (Hario V60 Termo acero inox. 800 ml, negro)
Medidas oficiales de Hario: 182 × 135 × 172 mm (ancho con asa × fondo × alto), unos 600–790 g vacío según la fuente.
No encontré el diámetro exacto de la base. La plataforma útil es de ~142 × 142 mm para que el cuerpo (~135 mm) quepa
entera. Con el servidor lleno (~0,8 kg de café + ~0,7 kg de servidor + dripper) el peso queda muy por debajo de los 5 kg de la celda.
- El servidor es de doble pared: la base no se calienta, así que el PETG no sufre.
- La tapa lleva un borde de 2 mm contra salpicaduras (`lip_h`).
- Mide la base de tu servidor y, si es mayor de 135 mm o quieres más margen, sube `W` y `D` en `bascula_v3.scad`
  (la plataforma es `W - 9.8` y `D - 45.8`); comprueba que la celda sigue cabiendo si cambias `cell_angle`.
- Corrección: en la v3 anterior (120 × 170 mm, celda a 25°) el extremo fijo de la celda quedaba fuera de la carcasa. Con estos valores cabe.

## v3.1: cambios respecto a la primera v3
1. **Plataforma rígida:** placa maciza de **6 mm** (antes 3 mm) con costillas de 2 mm por debajo y un borde de 2 mm contra salpicaduras. Con 3 mm la flexión en el extremo era de unos 2 mm con 2 kg; con 6 mm baja a unas décimas (cálculo orientativo de viga en voladizo, sin ensayo).
2. **Separador** de 3 mm impreso (`separador`) entre la celda y la plataforma. Antes solo existía el hueco.
3. **Dos tornillos M4** en el extremo libre de la celda (antes uno), con rebaje para la cabeza fina. M4×12 da ~5 mm de rosca en la celda.
5. **Patas de 3 mm** bajo la base y rebaje de 1,5 mm para las cabezas de los M5 (antes la báscula se habría balanceado).
6. **Tapa sujeta con 4 pivotes a presión** (con hendidura en cruz) en agujeros ciegos de la plataforma. Se imprime boca abajo, con los pivotes hacia arriba. Los nervios rojos se imprimen en un segundo color sobre la tapa o se pegan.
7. **Datos estimados agrupados** al principio de `bascula_v3.scad` ("DATOS A VERIFICAR") y pieza `test_ajuste` (abajo). No se pueden "corregir" sin medir tus piezas.

La altura de la carcasa ahora se calcula (27,2 mm) para que la tapa quede a ras del borde.

## v3.2: soportes de la electrónica
- **Nido del ESP32** (sobre la base, a la derecha): apoyo central + paredes laterales + tope. El USB-C de la propia placa queda frente a una abertura de 14 × 8 mm en la pared trasera: sirve para **alimentar y programar** sin abrir la caja. Por eso ya **no hace falta el conector USB-C hembra de 2 pines** de la guía (puedes seguir usándolo si prefieres). Con `esp_pins_down = true` (por defecto) el apoyo es de 11 mm y deja sitio para los pines soldados por debajo; con `false`, 2 mm.
- **Nido del HX711** (a la izquierda-atrás): almohadilla con paredes. Además de las bridas, la guía original lo pega con cinta de doble cara.
- **Sujeción con bridas (zip ties)**: cada nido tiene 2 ranuras en la base a ambos lados; la brida cruza la placa por encima. Cabe bajo la base gracias a las patas de 3 mm. Así no dependo de los agujeros de las placas, que varían entre fabricantes.
- **Bandeja de la pantalla** (`soporte_pantalla`): alojamiento de 44,9 × 19,9 mm para el módulo DFRobot, con paso para la regleta de pines. Aprieta el módulo contra la cara inferior de la cubierta, justo bajo la ventana, con **2 tornillos M2×8** (los que la guía dedicaba a pantalla y LEDs) que suben desde las orejas hasta dos postes de la carcasa.
- **Corregido:** bajo el panel negro quedaba 1 mm de cubierta sin cortar que tapaba la pantalla, el encoder y el botón; ahora hay huecos que atraviesan toda la cubierta. La ventana de pantalla pasa a 34,2 × 19,2 mm (el área visible es 33,8 × 19,1 mm; antes era 36 × 19 y quedaba 0,1 mm corta).
- **Encoder:** su casquillo sube por el agujero de la cubierta y se aprieta con la tuerca por encima (la cubre el pomo), como en la guía. **Interruptor MX:** entra a presión en el hueco de 14 × 14 mm; la cubierta + panel suman 3 mm, más gruesa que una placa de teclado (1,5 mm), así que añade una gota de pegamento.

### Qué es dato y qué es estimación
| Dato | Origen |
| --- | --- |
| Módulo de pantalla 44,5 × 19,5 mm; área visible 33,8 × 19,1 mm | [DFRobot (DFR0995)](https://wiki.dfrobot.com/dfr0995/) |
| Grosor del módulo (5,5 mm) y posición de la regleta de pines | **Estimado: mide tu módulo** (`disp_t`) |
| ESP32 55 × 28 mm | **Estimado** (hay de 51 a 55 mm de largo, 25 a 28 de ancho) |
| HX711 34 × 21 mm | **Estimado** (el más común; no hay un tamaño estándar) |
| Posición de los agujeros de fijación de las placas | **No usados**: se sujetan con bridas y cinta |

`test_ajuste` incluye ahora tres **marcos de comprobación** (pantalla, HX711, ESP32): deja caer cada placa y comprueba que entra con holgura.

## v3.3: acabado
- **Cantos redondeados:** canto superior de la carcasa (1,5 mm) y canto inferior de la base (1,2 mm).
- **Pomo:** 16 estrías, canto redondeado, concavidad superior de 0,9 mm, hueco para la tuerca del encoder (la tuerca queda dentro, tapada) y eje en D de 6 mm. El eje del KY-040 es una **estimación**: mide el tuyo (`shaft_d`, `shaft_flat`).
- **Botón:** tecla redondeada de 18 × 18 mm (antes un disco de 15 mm que dejaba al aire las esquinas del hueco MX de 14 × 14 mm) con zócalo en cruz para el interruptor. Las medidas del zócalo son las típicas de MX: verifícalas con tu interruptor.
- **Ventana de la pantalla:** esquinas redondeadas y bisel de 0,6 mm.
- En el conjunto se dibuja un módulo de pantalla de ejemplo para que la ventana no se vea vacía (no se imprime).
- 36 parejas de piezas, incluidos pomo y botón, comprobadas sin solape.

## v3.4: aspecto
- **Panel en cápsula** con 6 mm de marco blanco alrededor; el pomo y el botón quedan concéntricos con los extremos de la cápsula, como en el Water Tracker.
- **Nervios en forma de píldora** (11, de distintas longitudes, con los dos puntos de las esquinas) y cantos suavizados; antes eran bloques cortados en bisel contra el borde.
- 36 parejas de piezas sin solape (volumen medido < 0,01 mm³).

## Anatomía y conexiones
- `img/anatomia_v3.png`: despiezado numerado de **todas** las piezas, impresas y no impresas (celda, ESP32, HX711, pantalla, y la batería opcional en naranja).
- `img/interior_cables_v3.png`: interior con las placas, la celda, la pantalla, el encoder, el interruptor y **los cables** (recorrido orientativo) más el USB-C trasero.
- `img/esquema_conexiones_v3.png`: esquema con los pines reales del firmware (GPIO, 3,3 V, GND, 5 V).
- **Alimentación y batería:** se puede alimentar por el **USB-C del ESP32** (como antes) o por la **batería** (LiPo 1S + módulo de carga y elevador a 5 V, que entra por VIN). Ver "Batería" más abajo.
- Los cables y las placas de las imágenes son piezas de ejemplo para entender la disposición, no están en `bascula_v3.scad`; los nidos y las aberturas sí.

## Batería (v3.5)
- **Nido de la batería** entre los nidos del HX711 y del ESP32 (largo en Y, 50 × 34 × 6 mm estimados: LiPo 1S tipo 603450, 1000 mAh) con **ranuras para brida** a ambos lados.
- **Nido del módulo de carga + elevador** (36 × 17 × 5 mm estimados) a la derecha del ESP32, compartiendo su pared, con su USB-C hacia la pared trasera: hay una **segunda abertura trasera** (14 × 8 mm) para el cargador. El extremo del módulo queda a ~10 mm de la pared, porque más atrás chocaba con un poste de tornillo; el enchufe entra esa distancia.
- Se desactiva con `bateria = false` en `bascula_v3.scad`.
- Medidas estimadas: `bat_l`, `bat_w`, `bat_t`, `mod_l`, `mod_w`, `mod_t`. **Mide las tuyas.**
- Comprobado sin solapes: 78 parejas de piezas, incluidas la batería, el módulo, el ESP32 y el HX711 de ejemplo dentro de sus nidos.
- **Seguridad:** usa una celda LiPo **con placa de protección**, no la pinches ni la aprietes, y no la dejes bajo la plataforma en movimiento (el nido la mantiene a 9 mm de altura, lejos de la plataforma). Una LiPo mal protegida puede incendiarse.

## Antes de imprimir todo: `test_ajuste`
`pieza = "test_ajuste"` (o `stl/test_ajuste.stl`) es una placa pequeña (~143 × 74 mm, 3 mm) de unos 15–20 min de impresión:
- **Placa de controles:** ventana de pantalla (36 × 19 mm), agujero del encoder (7,5 mm) y hueco del interruptor MX (14 × 14 mm). Comprueba que tus piezas entran.
- **Plantilla de la celda:** apoya tu celda en el alojamiento y comprueba que los taladros M5 (a 6 y 21 mm) y M4 (a 5 y 15 mm del extremo) coinciden. Si no, cambia `fix_holes`, `free_holes` y las medidas de la celda en el `.scad`.

## Comprobaciones hechas con OpenSCAD 2021.01 (v3.2)
- Las 11 piezas compilan sin errores ni avisos y son sólidos válidos.
- **21 parejas de piezas** (base, carcasa, celda, separador, plataforma con nervios, panel y bandeja) comprobadas: sin solapes. Dos parejas muestran caras que se tocan; el volumen de solape medido es 0,000000 mm³.
- La celda cabe en la carcasa a 45°; los nidos no tocan las paredes ni los postes; el ESP32 con pines por debajo queda 1,8 mm por debajo de las costillas de la plataforma.
- Medidas: carcasa 152 × 188 × 27,2 mm; base 7 mm (+3 mm de patas); plataforma 142,2 × 142,2 mm.
- **No comprobado:** impresión real, ajuste a presión de los pivotes, rigidez real de la plataforma, y el encaje con tus placas, que depende de las estimaciones de arriba. El punzón de los tornillos M2×8 de la bandeja llega casi a la cara superior de la cubierta: si asoma, usa M2×6.
