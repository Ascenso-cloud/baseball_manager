# ⚾ Baseball Manager

**El diamante es tu territorio.**

Baseball Manager es un videojuego de béisbol desarrollado en **Haskell**, utilizando el paradigma de programación funcional. Permite disputar partidos contra una inteligencia artificial con diferentes niveles de dificultad, administrar equipos con jugadores de características diferenciadas y experimentar un sistema de béisbol con habilidades especiales.

## 📌 Características principales

- **Cinco equipos jugables:** cada uno cuenta con una plantilla y una identidad propia.
- **Jugadores diferenciados:** bateadores y pitchers poseen atributos que influyen en el desarrollo del partido.
- **Habilidades especiales:** cada equipo cuenta con jugadores capaces de utilizar habilidades únicas.
- **Inteligencia artificial:** tres niveles de dificultad (Fácil, Normal y Difícil).
- **CPU adaptativa:** en dificultad Difícil, analiza patrones recientes del jugador para modificar sus decisiones.
- **Sistema de lanzamiento:** selección entre rectas, curvas y sliders.
- **Sistema de bateo:** tres zonas de swing y cinco zonas de lanzamiento.
- **Sistema de pistas:** proporciona información sobre los lanzamientos para ayudar al bateador a tomar decisiones.
- **Gestión del partido:** conteo de bolas y strikes, outs, corredores, carreras e innings.
- **Generación pseudoaleatoria:** utilizada para introducir variabilidad en las jugadas.

## 🏟️ Equipos disponibles

El videojuego cuenta con cinco equipos:

| Equipo | Identidad |
|---|---|
| Los Cocodrilos | Dominio defensivo y picheo de élite. |
| Los Inhumanos | Poder ofensivo y capacidad de conectar jonrones. |
| Los Codificadores | Tres bateadores de élite y un lineup irregular. |
| Estrellas | Contacto elevado y consistencia ofensiva. |
| Los Peregrinos | Disciplina, paciencia y equilibrio colectivo. |

Cada equipo dispone de una estrella con habilidades especiales que aportan características particulares a su estilo de juego.

## 🤖 Inteligencia artificial

La computadora dispone de tres niveles de dificultad:

- **Fácil:** utiliza criterios básicos y selección probabilística para tomar decisiones.
- **Normal:** considera atributos de los jugadores y circunstancias del partido.
- **Difícil:** incorpora análisis de patrones recientes del usuario para adaptar sus decisiones ofensivas y defensivas.

La adaptación de la CPU se basa en reglas y frecuencias de decisiones anteriores, no en modelos de aprendizaje automático.

## 🛠️ Tecnologías utilizadas

- **Lenguaje:** Haskell.
- **Paradigma:** programación funcional.
- **Compilador e intérprete:** GHC 9.6.
- **Ejecución:** terminal de comandos.
- **Entorno de ejecución alternativo:** Docker.

## 🚀 Instalación y ejecución

### Requisitos

- Docker Desktop instalado y en ejecución, o bien GHC 9.6 instalado localmente.
- Git para obtener el repositorio.

### Opción 1. Ejecutar mediante Docker

Desde la carpeta raíz del proyecto, ejecutar en Git Bash:

```bash
MSYS_NO_PATHCONV=1 docker run --rm -it \
  -v "$(pwd -W):/app" \
  -w /app \
  haskell:9.6-slim \
  runghc -isrc src/Main.hs
```

Este comando utiliza una imagen de Haskell 9.6, monta el proyecto dentro del contenedor y ejecuta el programa sin necesidad de instalar GHC directamente en Windows.

### Opción 2. Ejecutar con GHC instalado

Si se dispone de GHC 9.6 instalado localmente, ejecutar desde la raíz del proyecto:

```bash
runghc -isrc src/Main.hs
```

### Comprobar la compilación

Para comprobar que los módulos del proyecto pueden compilarse sin generar un ejecutable, se puede utilizar:

```bash
MSYS_NO_PATHCONV=1 docker run --rm \
  -v "$(pwd -W):/app" \
  -w /app \
  haskell:9.6-slim \
  ghc -Wall -isrc -fno-code src/Main.hs
```

Este procedimiento permite verificar los módulos y visualizar las advertencias que pueda emitir GHC.

## 🎮 Cómo jugar

Al iniciar el programa se presenta el menú principal con las siguientes opciones:

1. Jugar partido.
2. Consultar equipos.
3. Consultar reglas.
4. Salir.

Al comenzar un partido, el usuario puede configurar su equipo, seleccionar al rival y establecer el nivel de dificultad.

Durante el encuentro deberá tomar decisiones ofensivas y defensivas, gestionar las habilidades especiales disponibles y aprovechar las pistas proporcionadas por el sistema de lanzamientos.

El objetivo es superar al equipo contrario siguiendo las reglas implementadas en el videojuego.

## 📂 Organización del proyecto

El código fuente se encuentra organizado en módulos con responsabilidades específicas.

| Módulo | Responsabilidad |
|---|---|
| `Main.hs` | Punto de entrada del programa. |
| `Interfaz.hs` | Menús, interacción con el usuario y presentación del partido. |
| `Tipos.hs` | Definición de los tipos de datos del videojuego. |
| `Equipos.hs` | Definición de los equipos y sus plantillas. |
| `CPU.hs` | Lógica de decisión de la inteligencia artificial. |
| `Juego.hs` | Gestión y desarrollo de los partidos. |
| `State.hs` | Implementación de la mónada State. |
| `Aleatorio.hs` | Generación de números pseudoaleatorios. |
| `Lanzamiento.hs` | Lógica relacionada con los lanzamientos. |
| `Habilidades.hs` | Gestión de las habilidades especiales. |
| `Bases.hs` | Gestión del avance de corredores y anotación de carreras. |

La documentación complementaria se encuentra en la carpeta `docs/`.

## 🧠 Aplicación de la programación funcional

El proyecto utiliza diferentes conceptos estudiados en la asignatura de Programación Declarativa:

- Funciones puras y transparencia referencial.
- Inmutabilidad.
- Recursividad.
- Tipos algebraicos y correspondencia de patrones.
- Polimorfismo.
- Funciones de orden superior.
- Funciones anónimas y expresiones lambda.
- Currificación y aplicación parcial.
- Evaluación perezosa.
- Clases de tipos.
- Mónadas Functor, Applicative y Monad.

Estos conceptos permiten estructurar la lógica del videojuego y gestionar las transformaciones del estado del partido.

## 📚 Documentación

Para conocer con mayor profundidad el funcionamiento y diseño del proyecto, consultar los documentos disponibles en `docs/`.

- [Arquitectura del sistema](docs/arquitectura.md)
- [Reglas del videojuego](docs/reglas.md)
- [Descripción de los equipos](docs/equipos.md)
- [Mecánicas de juego](docs/mecanicas.md)
- [Inteligencia artificial](docs/inteligencia-artificial.md)
- [Aplicación de la programación funcional](docs/programacion-funcional.md)
- [Pruebas del sistema](docs/pruebas.md)

## 👥 Proyecto académico

Baseball Manager es un proyecto desarrollado como parte de la asignatura de **Programación Declarativa**, con el objetivo de aplicar los fundamentos de la programación funcional mediante el desarrollo de un videojuego interactivo.

---

**Baseball Manager — El diamante es tu territorio.**