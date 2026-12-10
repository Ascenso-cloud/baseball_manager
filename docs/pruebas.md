# Pruebas del sistema

## 1. Introducción

El presente documento describe las pruebas realizadas sobre Baseball Manager con el objetivo de comprobar el correcto funcionamiento de sus principales componentes.

Las pruebas permiten verificar que los módulos se integran correctamente, que el programa puede ejecutarse y que las mecánicas implementadas producen los resultados esperados.

Se consideran tres aspectos fundamentales:

- Verificación de compilación.
- Pruebas funcionales mediante la ejecución del videojuego.
- Comprobación de las principales mecánicas y componentes.

Las verificaciones se realizan utilizando GHC 9.6 y Docker como entorno de ejecución.

## 2. Entorno de pruebas

Para realizar las pruebas se utilizó la siguiente configuración:

| Elemento | Versión o herramienta |
|---|---|
| Sistema operativo | Windows 11 |
| Entorno de terminal | Git Bash |
| Entorno de ejecución | Docker Desktop |
| Motor de contenedores | Docker Engine 29.10.1 |
| Lenguaje | Haskell |
| Compilador | GHC 9.6 |
| Imagen Docker | haskell:9.6-slim |

La utilización de Docker permite ejecutar el proyecto sin instalar directamente GHC en el sistema operativo anfitrión.

## 3. Pruebas de compilación

### 3.1. Objetivo

Comprobar que todos los módulos del proyecto pueden ser analizados y compilados correctamente por GHC, verificando la compatibilidad entre sus definiciones, tipos e importaciones.

### 3.2. Procedimiento

Desde la carpeta raíz del proyecto se ejecutó el siguiente comando:

```bash
MSYS_NO_PATHCONV=1 docker run --rm \
  -v "$(pwd -W):/app" \
  -w /app \
  haskell:9.6-slim \
  ghc -Wall -isrc -fno-code src/Main.hs
```

Los parámetros utilizados tienen las siguientes funciones:

- `--rm`: elimina el contenedor al finalizar.
- `-v`: monta la carpeta del proyecto dentro del contenedor.
- `-w`: establece el directorio de trabajo.
- `-Wall`: activa las advertencias del compilador.
- `-isrc`: indica dónde se encuentran los módulos fuente.
- `-fno-code`: verifica los módulos sin generar ejecutables.

### 3.3. Resultado obtenido

La compilación analizó correctamente los once módulos del proyecto:

| Orden | Módulo | Resultado |
|---:|---|---|
| 1 | Aleatorio | Correcto, con advertencias |
| 2 | State | Correcto |
| 3 | Tipos | Correcto |
| 4 | Habilidades | Correcto |
| 5 | Lanzamiento | Correcto |
| 6 | Equipos | Correcto |
| 7 | CPU | Correcto |
| 8 | Bases | Correcto |
| 9 | Juego | Correcto |
| 10 | Interfaz | Correcto |
| 11 | Main | Correcto |

El compilador finalizó el análisis sin errores.

Se identificaron dos advertencias de tipo `-Wtype-defaults` en el módulo Aleatorio.hs, relacionadas con la inferencia de tipos en las expresiones que utilizan potencias.

Estas advertencias no impidieron la compilación.

**Resultado de la prueba: SATISFACTORIO.**

## 4. Pruebas de ejecución

### 4.1. Objetivo

Comprobar que el programa puede iniciarse correctamente y que la interfaz permite acceder a las diferentes opciones del menú principal.

### 4.2. Procedimiento

Se ejecutó el videojuego mediante:

```bash
MSYS_NO_PATHCONV=1 docker run --rm -it \
  -v "$(pwd -W):/app" \
  -w /app \
  haskell:9.6-slim \
  runghc -isrc src/Main.hs
```

### 4.3. Comprobaciones

Durante la ejecución se verificó:

- Inicio correcto del programa.
- Visualización del título principal.
- Presentación del menú.
- Acceso a la configuración de un partido.
- Acceso a las opciones de selección de equipos.
- Presentación de las dificultades disponibles.
- Selección de la condición de local o visitante.

**Resultado de la prueba: SATISFACTORIO para las operaciones observadas.**

## 5. Pruebas funcionales del partido

Las siguientes comprobaciones se realizaron durante una partida ejecutada desde la interfaz.

### 5.1. Selección de equipos

**Objetivo:** comprobar que el usuario puede seleccionar su equipo y posteriormente elegir un rival diferente.

**Configuración utilizada:**

| Parámetro | Selección |
|---|---|
| Equipo del usuario | Los Inhumanos |
| Equipo rival | Los Peregrinos |
| Dificultad | Fácil |
| Condición | Visitante |

**Resultado observado:**

El programa aceptó las selecciones y mostró correctamente los equipos participantes.

También identificó a Los Inhumanos como visitante y a Los Peregrinos como local.

**Resultado de la prueba: SATISFACTORIO.**

### 5.2. Inicio del encuentro

**Objetivo:** comprobar que la configuración seleccionada se utiliza correctamente al iniciar el partido.

**Resultado observado:**

El videojuego presentó:

- Los equipos participantes.
- La dificultad seleccionada.
- La condición de local o visitante.
- El marcador inicial.
- El primer inning.
- La primera mitad correspondiente al equipo visitante.

**Resultado de la prueba: SATISFACTORIO.**

### 5.3. Presentación de la información del lanzamiento

**Objetivo:** comprobar que el sistema muestra la información necesaria para tomar una decisión de bateo.

**Resultado observado:**

Durante la partida se presentó:

- El nombre del pitcher.
- El nombre del bateador.
- Los atributos de ambos jugadores.
- El tipo de lanzamiento.
- La lectura aproximada de la ubicación.
- Las opciones de swing disponibles.
- El conteo de bolas, strikes y outs.

**Resultado de la prueba: SATISFACTORIO.**

### 5.4. Resolución de un strike

**Objetivo:** comprobar que el sistema puede resolver un swing y actualizar el conteo.

**Configuración observada:**

- Pitcher: Elias.
- Bateador: Ragnar.
- Lanzamiento: Recta.
- Zona real: Media.
- Decisión: Swing medio.

**Resultado obtenido:**

El videojuego registró un strike.

Posteriormente, el marcador y el estado del partido conservaron correctamente el resultado de la jugada y el conteo mostró un strike.

**Resultado de la prueba: SATISFACTORIO.**

### 5.5. Resolución de un Home Run

**Objetivo:** comprobar que el sistema puede registrar un cuadrangular y actualizar el marcador.

**Configuración observada:**

- Pitcher: Elias.
- Bateador: Ragnar.
- Lanzamiento: Recta.
- Zona real: Baja.
- Decisión: Swing bajo.

**Resultado obtenido:**

El videojuego registró un Home Run.

Se contabilizó una carrera para Los Inhumanos y el marcador se actualizó correctamente:

| Equipo | Carreras |
|---|---:|
| Los Inhumanos | 1 |
| Los Peregrinos | 0 |

También se reinició el conteo de bolas y strikes para la siguiente situación de juego.

**Resultado de la prueba: SATISFACTORIO.**

## 6. Pruebas funcionales propuestas

Además de las comprobaciones anteriores, se identifican las siguientes pruebas para ampliar la validación del sistema.

Estas pruebas deben ejecutarse y registrarse antes de considerarlas verificadas.

| Código | Prueba | Resultado esperado |
|---|---|---|
| PF-01 | Seleccionar cada uno de los cinco equipos. | El sistema permite seleccionar todos los equipos. |
| PF-02 | Intentar seleccionar el mismo equipo como rival. | Se impide la selección del propio equipo como rival. |
| PF-03 | Seleccionar las tres dificultades. | El partido comienza con la dificultad elegida. |
| PF-04 | Seleccionar condición local. | El equipo del usuario batea en las bajas. |
| PF-05 | Seleccionar condición visitante. | El equipo del usuario batea en las altas. |
| PF-06 | No realizar swing ante un lanzamiento exterior. | Se registra una bola. |
| PF-07 | No realizar swing ante un lanzamiento interior. | Se registra un strike. |
| PF-08 | Acumular cuatro bolas. | Se concede una base por bolas. |
| PF-09 | Acumular tres strikes. | Se registra un ponche. |
| PF-10 | Conectar un foul con dos strikes. | El bateador permanece en turno. |
| PF-11 | Registrar un sencillo. | Se actualizan las bases y las carreras correspondientes. |
| PF-12 | Registrar un doble. | Se actualizan las bases y las carreras correspondientes. |
| PF-13 | Registrar un triple. | Se actualizan las bases y las carreras correspondientes. |
| PF-14 | Registrar un Home Run con corredores en bases. | Se contabilizan todas las carreras correspondientes. |
| PF-15 | Completar tres outs. | Finaliza la mitad del inning. |
| PF-16 | Finalizar nueve innings empatados. | El encuentro continúa en entradas adicionales. |
| PF-17 | Activar una habilidad especial. | Se aplica el efecto y la duración correspondientes. |
| PF-18 | Ejecutar la CPU en dificultad Difícil. | Se consideran los patrones recientes del usuario cuando existe historial suficiente. |

## 7. Pruebas de integración propuestas

Las pruebas de integración buscan comprobar que los diferentes módulos colaboran correctamente durante el desarrollo del encuentro.

| Código | Componentes | Comprobación |
|---|---|---|
| PI-01 | Tipos y Equipos | Las plantillas utilizan correctamente los tipos de jugadores. |
| PI-02 | Lanzamiento y Aleatorio | La generación de lanzamientos produce resultados válidos. |
| PI-03 | CPU y Tipos | La inteligencia artificial utiliza correctamente los datos del partido. |
| PI-04 | Habilidades y Juego | Los efectos especiales se reflejan en la resolución de las jugadas. |
| PI-05 | Bases y Juego | Los resultados ofensivos actualizan correctamente las bases y el marcador. |
| PI-06 | State y Juego | Las operaciones producen nuevos estados coherentes. |
| PI-07 | Interfaz y Juego | Las decisiones introducidas por el usuario llegan correctamente al motor del partido. |
| PI-08 | Main e Interfaz | El programa inicia y permite acceder a las funcionalidades principales. |

## 8. Observaciones y limitaciones

Durante la verificación del proyecto se identificaron algunos aspectos que deben tenerse en cuenta:

- La compilación con `-Wall` genera advertencias en el módulo Aleatorio.hs relacionadas con la inferencia de tipos.
- La comprobación de compilación no garantiza por sí sola que todas las mecánicas produzcan resultados correctos durante una partida.
- Las pruebas manuales permiten comprobar el funcionamiento de situaciones concretas, pero no sustituyen una batería automatizada de pruebas.
- La inteligencia artificial requiere partidas adicionales para evaluar su comportamiento y equilibrio entre dificultades.
- El equilibrio competitivo entre los cinco equipos necesita validación mediante simulaciones repetidas.

Las pruebas propuestas constituyen una guía para ampliar la cobertura de validación del videojuego.

## 9. Conclusiones

Las comprobaciones realizadas permitieron verificar que los once módulos del proyecto pueden compilarse con GHC 9.6 y que el videojuego puede iniciarse y ejecutar las operaciones de juego observadas.

También se comprobó manualmente la selección de equipos, la configuración de un partido, la presentación de lanzamientos, la resolución de un strike y el registro de un Home Run con su correspondiente actualización del marcador.

Las pruebas adicionales propuestas permitirán ampliar la cobertura funcional y comprobar con mayor profundidad la integración entre los módulos.

En conjunto, este proceso constituye una primera validación técnica y funcional de Baseball Manager.
