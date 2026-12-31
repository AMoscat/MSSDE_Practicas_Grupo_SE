# Práctica de VHDL · ALU combinacional de 4 y 8 bits
- **Alejandro Moscat Gómez**
- **María Muñoz Nieto**
- **Patricia Ocaña Merino**

La ALU recibe dos operandos sin signo, `A` y `B`, y un selector de 4 bits. Calcula una de 16 operaciones y entrega el resultado en `S`. El circuito funciona sin reloj. Se ha probado con **Vivado 2025.2**, el simulador **XSim** y el dispositivo Zynq-7000 `xc7z010clg400-1`. Para simular y sintetizar basta con tener instalado el soporte del dispositivo.

## Comprobación rápida en Vivado

1. Descarga o clona el repositorio y conserva la estructura de carpetas. En **Open Project** abre [ALU_Nbits/ALU_Nbits.xpr](ALU_Nbits/ALU_Nbits.xpr). El módulo superior de diseño es **ALU_Nbits**.
2. En **Sources → Simulation Sources → sim_1** comprueba que **conjunto_tb** está en negrita. Si hace falta, pulsa el botón derecho sobre él y elige **Set as Top**.
3. Pulsa **Run Simulation → Run Behavioral Simulation**. Cuando XSim termine el intervalo inicial de 1.000 ns, pulsa **Run All** o escribe `run all` en **Tcl Console**.
4. Comprueba que hay **18 mensajes `Note: OK`**, dos por cada uno de los nueve bancos, y que no hay errores de aserción, `FALLO` ni `ERROR TEST`. El último mensaje esperado es `Note: OK alu N=8` a los 10.485.760 ns de tiempo simulado.

El banco conjunto contiene instancias sin señales propias en el nivel superior. Puede aparecer `No top level signals found`. Los resultados se leen en la consola aunque la ventana de ondas esté vacía.

### Alternativa desde Tcl

Con el proyecto abierto y sin simulación activa, ejecuta en **Tcl Console** el siguiente bloque. Para probar un único componente, sustituye `conjunto_tb` por el nombre de su banco.

```tcl
set_property top conjunto_tb [get_filesets sim_1]
update_compile_order -fileset sim_1
launch_simulation -mode behavioral
run all
```

## Estructura del proyecto

| Ruta | Contenido |
|---|---|
| [ALU_Nbits/](ALU_Nbits/) | Proyecto de la ALU y configuraciones de ondas de Vivado |
| [ALU_Nbits.srcs/sources_1/new/](ALU_Nbits/ALU_Nbits.srcs/sources_1/new/) | Nueve archivos VHDL de diseño sintetizable |
| [ALU_Nbits.srcs/sim_1/new/](ALU_Nbits/ALU_Nbits.srcs/sim_1/new/) | Once archivos de simulación, incluidos el banco conjunto y la demostración |
| [VHDL_trainning/](VHDL_trainning/) | Ejercicios de clase en [project_01](VHDL_trainning/project_01/), [ver 3bits](VHDL_trainning/ver%203bits/) y [ver 4bits](VHDL_trainning/ver%204bits/). [sumador_restador](VHDL_trainning/sumador_restador/) conserva el proyecto anterior. |
| [Otros/](Otros/) | Material de prácticas de dsPIC, independiente de la ALU |

Las carpetas `.runs`, `.cache` y `.sim` contienen resultados generados por Vivado. Para comprobar la versión actual conviene volver a simular y sintetizar desde las fuentes.

## Arquitectura y revisión del diseño

El punto de entrada es [`ALU_Nbits`](ALU_Nbits/ALU_Nbits.srcs/sources_1/new/ALU_Nbits.vhd). En esta entidad, `N` es el ancho real de `A`, `B` y `S` y vale **8** por defecto. Los componentes internos declaran sus buses como `N downto 0`. Por eso el nivel superior les pasa `N-1` mediante `generic map`. Una ALU de 4 bits usa el índice superior 3 y una de 8 bits usa 7.

Para ver la jerarquía, abre **RTL Analysis → Open Elaborated Design → Schematic**. Sigue los buses de izquierda a derecha. Dos multiplexores preparan los operandos, los cinco bloques calculan sus salidas en paralelo y un multiplexor final selecciona `S`. El signo **+** de cada instancia permite explorar su interior.

![Esquema RTL de la ALU de 8 bits con sus cinco bloques y el multiplexor de salida](imagenes/01_esquema_RTL.png)

| Instancia | Fuente | Función |
|---|---|---|
| `sr` | [`sumador_restador_Nbits_overflow`](ALU_Nbits/ALU_Nbits.srcs/sources_1/new/sumador_restador_Nbits_overflow.vhd) | `Selector(0)` distingue suma y resta. Para incrementar o decrementar, `b_suma` toma el valor 1. |
| `mul` | [`multiplicador_Nbits`](ALU_Nbits/ALU_Nbits.srcs/sources_1/new/multiplicador_Nbits.vhd) | Multiplica A por B. Para el cuadrado, `b_mult` toma el valor de A. |
| `divi` | [`divisor_Nbits`](ALU_Nbits/ALU_Nbits.srcs/sources_1/new/divisor_Nbits.vhd) | Calcula cociente entero y resto con `numeric_std`. Si B vale cero, ambas salidas valen cero. |
| `ul` | [`operaciones_logicas_Nbits`](ALU_Nbits/ALU_Nbits.srcs/sources_1/new/operaciones_logicas_Nbits.vhd) | Los dos bits inferiores del selector eligen AND, OR, XOR o NOT bit a bit. |
| `cmp` | [`comparador_Nbits`](ALU_Nbits/ALU_Nbits.srcs/sources_1/new/comparador_Nbits.vhd) | Comprueba igualdad y comparación sin signo. Devuelve 1 si se cumple la condición y 0 en caso contrario. |

Dentro de `sr`, la resta se calcula como `A + (not B) + 1`. El módulo [`sumador_Nbits_BrentKung`](ALU_Nbits/ALU_Nbits.srcs/sources_1/new/sumador_Nbits_BrentKung.vhd) usa [`generador_GP`](ALU_Nbits/ALU_Nbits.srcs/sources_1/new/generador_GP.vhd) para obtener generación y propagación y [`calculo_acarreo`](ALU_Nbits/ALU_Nbits.srcs/sources_1/new/calculo_acarreo.vhd) para calcular los acarreos. Aunque el nombre del archivo menciona Brent-Kung, el código propaga el acarreo de una posición a la siguiente en serie.

La ALU conserva los **N bits menos significativos** de la suma, la resta y el producto. Las operaciones se ajustan así al ancho de salida. Por ejemplo, al restar 1 de 0 se obtiene 15 en 4 bits y 255 en 8 bits. El sumador/restador también calcula indicadores de desbordamiento, que quedan sin conectar en la ALU. En una resta, `overflow_unsigned` representa el acarreo de salida y vale 1 si no hubo préstamo.

## Demostración visual de las 16 operaciones

Cierra la simulación anterior con `close_sim`. En **Simulation Sources** selecciona [`ALU_demo_tb`](ALU_Nbits/ALU_Nbits.srcs/sim_1/new/ALU_demo_tb.vhd) con **Set as Top** y abre **Run Behavioral Simulation**. Si la jerarquía oculta algún banco, búscalo en **Sources → Libraries**. En la consola de la simulación ejecuta las dos líneas siguientes.

```tcl
restart
run 160 ns
```

Pulsa **Zoom Fit**. Si faltan señales, selecciona `ALU_demo_tb` en **Scope** y añade `A`, `B`, `Selector`, `S4` y `S8` desde **Objects → Add to Wave Window**. Usa **Radix → Binary** para `Selector` y **Unsigned Decimal** para los demás buses.

El banco fija **A = 7** y **B = 3**. Cada operación dura 10 ns de estímulo. Coloca el cursor en el centro de cada intervalo para comparar las salidas. Estos intervalos no miden el retardo físico del circuito.

![Ondas de las 16 operaciones con A = 7 y B = 3 y salidas de 4 y 8 bits](imagenes/02_simulacion_ALU.png)

| Intervalo (ns) | Selector | Operación | S4 | S8 |
|---|---|---|---:|---:|
| 0–10 | `0000` | A + B | 10 | 10 |
| 10–20 | `0001` | A − B | 4 | 4 |
| 20–30 | `0010` | A × B | 5 | 21 |
| 30–40 | `0011` | A / B (entera) | 2 | 2 |
| 40–50 | `0100` | A mod B | 1 | 1 |
| 50–60 | `0101` | A² | 1 | 49 |
| 60–70 | `0110` | A + 1 | 8 | 8 |
| 70–80 | `0111` | A − 1 | 6 | 6 |
| 80–90 | `1000` | A AND B | 3 | 3 |
| 90–100 | `1001` | A OR B | 7 | 7 |
| 100–110 | `1010` | A XOR B | 4 | 4 |
| 110–120 | `1011` | NOT A | 8 | 248 |
| 120–130 | `1100` | A = B | 0 | 0 |
| 130–140 | `1101` | A > B | 1 | 1 |
| 140–150 | `1110` | A | 7 | 7 |
| 150–160 | `1111` | Cero | 0 | 0 |

A los **25 ns**, el producto es 21 (`10101` en binario). En `S4` solo caben los cuatro bits bajos, `0101`, que equivalen a 5. En `S8` se conserva el 21.

## Bancos de pruebas y cobertura

[`conjunto_tb`](ALU_Nbits/ALU_Nbits.srcs/sim_1/new/conjunto_tb.vhd) ejecuta en paralelo los ocho bancos de componentes y el de la ALU. La demostración visual se ejecuta por separado. Para aislar un fallo, cierra la simulación, marca el banco correspondiente como **Set as Top** y repite **Run Behavioral Simulation → Run All**. Al terminar, vuelve a seleccionar `conjunto_tb`.

![Consola de XSim con los 18 resultados OK de los nueve bancos a 4 y 8 bits](imagenes/03_resultados_testbench.png)

| Banco | Qué comprueba a 4 y 8 bits |
|---|---|
| [`generador_GP_tb`](ALU_Nbits/ALU_Nbits.srcs/sim_1/new/generador_GP_tb.vhd) | Generación mediante AND y propagación mediante XOR |
| [`calculo_acarreo_tb`](ALU_Nbits/ALU_Nbits.srcs/sim_1/new/calculo_acarreo_tb.vhd) | Acarreo de cada posición con acarreo inicial 0 y 1 |
| [`sumador_Nbits_BrentKung_tb`](ALU_Nbits/ALU_Nbits.srcs/sim_1/new/sumador_Nbits_BrentKung_tb.vhd) | Suma extendida y acarreo de salida |
| [`sumador_restador_Nbits_overflow_tb`](ALU_Nbits/ALU_Nbits.srcs/sim_1/new/sumador_restador_Nbits_overflow_tb.vhd) | Suma, resta, acarreo y desbordamiento con signo |
| [`multiplicador_Nbits_tb`](ALU_Nbits/ALU_Nbits.srcs/sim_1/new/multiplicador_Nbits_tb.vhd) | Producto completo de 2N bits antes del recorte de la ALU |
| [`divisor_Nbits_tb`](ALU_Nbits/ALU_Nbits.srcs/sim_1/new/divisor_Nbits_tb.vhd) | Cociente y resto, incluido el divisor cero |
| [`operaciones_logicas_Nbits_tb`](ALU_Nbits/ALU_Nbits.srcs/sim_1/new/operaciones_logicas_Nbits_tb.vhd) | Las cuatro operaciones lógicas |
| [`comparador_Nbits_tb`](ALU_Nbits/ALU_Nbits.srcs/sim_1/new/comparador_Nbits_tb.vhd) | Igualdad y mayor que para todos los pares de operandos |
| [`ALU_Nbits_tb`](ALU_Nbits/ALU_Nbits.srcs/sim_1/new/ALU_Nbits_tb.vhd) | Todos los pares de operandos y los 16 selectores de la ALU integrada |

El banco de la ALU espera 10 ns tras aplicar cada vector y compara `S` con un resultado de referencia mediante `assert`. Recorre 16 × 16 × 16 = **4.096 casos** a 4 bits y 256 × 256 × 16 = **1.048.576 casos** a 8 bits. Si falla, la consola indica el ancho, A, B y la operación. El campo `op` expresa el selector en decimal de 0 a 15.

Para inspeccionar el comparador, ejecuta `comparador_Nbits_tb` y selecciona en **Scope** el `DUT` de `pruebas[4]` o `pruebas[8]`. Añade `A`, `B`, `igual` y `mayor` desde **Objects**. Las dos configuraciones `.wcfg` incluidas apuntan a la demostración de la ALU, incluso la que lleva el nombre del comparador.

## Síntesis y uso de recursos

1. Cierra la simulación. En **Design Sources** comprueba que `ALU_Nbits` es el módulo superior. El banco elegido en `sim_1` solo afecta a la simulación.
2. Ejecuta **Run Synthesis → Launch runs on local host → OK**. El proyecto utiliza 8 bits por defecto.
3. Al terminar, selecciona **Open Synthesized Design → Report Utilization**. En **Schematic** puedes examinar el circuito optimizado. Vivado puede combinar lógica y cambiar la jerarquía respecto al esquema RTL.

Para repetir la síntesis a **4 bits** sin editar los archivos VHDL, cierra el diseño sintetizado y ejecuta en Tcl Console lo siguiente. `reset_run` descarta los resultados previos de esa ejecución. Guarda antes cualquier informe que quieras conservar.

```tcl
set_property generic {N=4} [get_filesets sources_1]
reset_run synth_1
launch_runs synth_1
wait_on_run synth_1
open_run synth_1
report_utilization
```

Para recuperar el valor por defecto de 8 bits, cierra el diseño sintetizado, ejecuta `reset_property generic [get_filesets sources_1]` y vuelve a lanzar la síntesis.

Como referencia, las síntesis independientes en Vivado 2025.2 para `xc7z010clg400-1` terminaron sin errores ni avisos y utilizaron **68 LUT a 4 bits** y **252 LUT a 8 bits**. Las cifras pueden variar con los ajustes de síntesis. La verificación realizada cubre simulación funcional y síntesis. No incluye colocación, enrutado, análisis temporal con restricciones ni pruebas en placa.
