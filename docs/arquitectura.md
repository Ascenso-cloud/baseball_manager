
# Arquitectura del software

## 1. Introducción

Baseball Manager es un videojuego de simulación de béisbol por turnos, desarrollado en Haskell bajo el paradigma de programación funcional.

El proyecto presenta una arquitectura modular en la que cada componente tiene responsabilidades específicas. Esta organización permite separar la representación de los datos, las reglas del juego, la toma de decisiones de la computadora y la interacción con el usuario.

La arquitectura fue diseñada con el objetivo de facilitar la comprensión, el mantenimiento, la verificación y la ampliación del programa.

## 2. Enfoque de programación declarativa

Según lo estudiado en la asignatura, en las tareas de programación pueden distinguirse dos aspectos fundamentales:

- Aspectos lógicos: determinan qué debe computarse.
- Aspectos de control: determinan la organización de los cómputos y la gestión de la memoria durante su ejecución.

La programación declarativa permite al programador concentrarse en la representación y definición de los datos y procesos relacionados con la solución de un problema, haciendo abstracción de determinados detalles de implementación y control.

En particular, la programación funcional se caracteriza por utilizar el lenguaje de las funciones matemáticas para expresar los programas y la reducción de expresiones como mecanismo computacional para obtener valores.

En Baseball Manager, este enfoque se manifiesta mediante la definición de funciones que describen las reglas del béisbol, las características de los jugadores y las transformaciones del estado del partido.

En lugar de modificar directamente variables globales que representen el marcador, los corredores o el conteo, se definen funciones que reciben un estado y producen un nuevo valor a partir de este.

## 3. Organización del proyecto

El código fuente se encuentra distribuido en once módulos de Haskell, ubicados en el directorio `src/`.

La estructura del proyecto es la siguiente:

    baseball-manager-declarativa/
    |
    |-- docs/
    |-- src/
    |   |-- Aleatorio.hs
    |   |-- Bases.hs
    |   |-- CPU.hs
    |   |-- Equipos.hs
    |   |-- Habilidades.hs
    |   |-- Interfaz.hs
    |   |-- Juego.hs
    |   |-- Lanzamiento.hs
    |   |-- Main.hs
    |   |-- State.hs
    |   |-- Tipos.hs
    |
    |-- .gitignore
    |-- README.md

El directorio `docs/` contiene la documentación técnica y funcional del proyecto, mientras que el directorio `src/` contiene su implementación.

## 4. Descripción de los módulos

### 4.1. Tipos.hs

Define los tipos de datos utilizados por los diferentes componentes del videojuego.

Entre los principales tipos definidos se encuentran:

- Zona.
- ZonaSwing.
- Lanzamiento.
- Resultado.
- LecturaLanzamiento.
- DecisionBateador.
- Participante.
- Dificultad.
- HabilidadBateador.
- HabilidadPitcher.
- Bateador.
- Pitcher.
- Equipo.
- EstadoJuego.

Este módulo constituye la base del sistema de representación del dominio del problema.

Mediante la definición de tipos algebraicos se restringen los valores que pueden representar determinadas entidades y situaciones del partido.

Por ejemplo:

```haskell
data Lanzamiento
    = Recta
    | Curva
    | Slider
    deriving (Show, Eq)
```

Esta definición establece explícitamente los tres tipos de lanzamiento admitidos por el videojuego.

### 4.2. State.hs

Contiene una implementación propia de la mónada State, utilizada para representar cómputos que dependen de un estado y producen un nuevo estado como resultado.

Su definición fundamental es:

```haskell
newtype State s a = State
    { runState :: s -> (a, s) }
```

El parámetro `s` representa el tipo del estado, mientras que `a` representa el tipo del resultado del cómputo.

El módulo implementa las instancias correspondientes a las clases Functor, Applicative y Monad, además de las funciones auxiliares:

- `get`: obtiene el estado actual.
- `put`: establece el estado resultante de un cómputo.
- `modify`: aplica una función de transformación sobre el estado.

Esta implementación permite encadenar operaciones que trabajan con el estado del partido sin recurrir a variables globales mutables.

El módulo es independiente de las reglas del béisbol y puede utilizarse con diferentes tipos de estado.

### 4.3. Aleatorio.hs

Implementa el generador de números pseudoaleatorios utilizado por el videojuego.

El generador recibe una semilla y devuelve un número pseudoaleatorio junto con una nueva semilla.

```haskell
siguiente :: Int -> (Double, Int)
```

Esta estrategia permite utilizar números pseudoaleatorios dentro de funciones puras, puesto que el resultado del generador depende exclusivamente de la semilla recibida.

También se define una función recursiva que representa una sucesión potencialmente infinita de números pseudoaleatorios:

```haskell
aleatorios :: Int -> [Double]
aleatorios semilla =
    let (v, s') = siguiente semilla
    in v : aleatorios s'
```

La definición de esta lista es posible gracias a la estrategia de evaluación perezosa de Haskell.

### 4.4. Equipos.hs

Contiene la definición de los cinco equipos disponibles en el videojuego:

- Los Cocodrilos.
- Los Inhumanos.
- Los Codificadores.
- Estrellas.
- Los Peregrinos.

Cada equipo está compuesto por nueve bateadores y un pitcher.

El módulo define los atributos de los jugadores, sus habilidades especiales y las funciones auxiliares para construir y consultar equipos.

Las plantillas se representan mediante listas de valores del tipo `Bateador`.

### 4.5. Bases.hs

Implementa las reglas relacionadas con el desplazamiento de los corredores y la anotación de carreras.

Entre sus responsabilidades se encuentran:

- Registrar outs.
- Procesar hits sencillos.
- Procesar dobles y triples.
- Procesar jonrones.
- Determinar el avance obligatorio de corredores por bases por bolas.
- Calcular las carreras anotadas como consecuencia de una jugada.

Las bases se representan mediante una terna de valores booleanos:

```haskell
(Bool, Bool, Bool)
```

Cada componente indica si primera, segunda o tercera base se encuentra ocupada, respectivamente.

Las funciones de este módulo reciben el estado del partido y devuelven el estado resultante de la jugada.

### 4.6. Habilidades.hs

Contiene la implementación de las habilidades especiales de los jugadores estrella.

Sus responsabilidades principales son:

- Comprobar la disponibilidad de las habilidades.
- Activar las habilidades ofensivas y defensivas.
- Aplicar sus efectos sobre las probabilidades y el conteo.
- Controlar su duración.
- Restablecer su disponibilidad cuando corresponda.
- Proporcionar sus nombres y descripciones.

La separación de estas funcionalidades en un módulo independiente permite incorporar o modificar habilidades sin alterar directamente la representación de los equipos.

### 4.7. Lanzamiento.hs

Implementa las mecánicas relacionadas con los lanzamientos y su resolución.

Entre sus principales responsabilidades se encuentran:

- Calcular la velocidad y calidad efectiva de un lanzamiento.
- Generar pistas sobre la zona del lanzamiento.
- Calcular la distancia entre la zona real y la zona del swing.
- Determinar las probabilidades de swing fallido, foul y hit.
- Determinar el tipo de hit conectado.
- Aplicar los efectos de las habilidades especiales.
- Resolver el resultado de cada lanzamiento.

El resultado depende de los atributos de los jugadores, las decisiones tomadas, las habilidades activas y la semilla pseudoaleatoria.

Este módulo constituye uno de los componentes principales del motor funcional del videojuego.

### 4.8. CPU.hs

Implementa el comportamiento del equipo controlado por la computadora.

La toma de decisiones se realiza mediante funciones que analizan los datos disponibles y asignan pesos a las diferentes alternativas.

Entre sus responsabilidades se encuentran:

- Seleccionar el tipo de lanzamiento.
- Seleccionar la zona del lanzamiento.
- Determinar si el bateador debe realizar un swing.
- Seleccionar la zona del swing.
- Determinar cuándo utilizar una habilidad especial.
- Analizar las situaciones del partido.
- Identificar patrones en las decisiones recientes del usuario.

El comportamiento de la computadora se encuentra dividido en tres niveles de dificultad: Fácil, Normal y Difícil.

La dificultad más elevada incorpora el análisis de los patrones de comportamiento del usuario para ajustar sus decisiones.

### 4.9. Juego.hs

Constituye el módulo encargado de coordinar el funcionamiento del motor del partido.

Integra las funcionalidades implementadas en los módulos Bases, Lanzamiento, CPU, Habilidades y State.

Sus responsabilidades incluyen:

- Inicializar el estado del partido.
- Determinar qué equipo se encuentra bateando o lanzando.
- Controlar la rotación de los bateadores.
- Actualizar el marcador.
- Gestionar el conteo de bolas, strikes y outs.
- Controlar los cambios de inning.
- Preparar y resolver los lanzamientos.
- Registrar el historial de las jugadas.
- Determinar la finalización del partido y su ganador.

Las operaciones que requieren encadenar transformaciones sobre el estado utilizan la mónada State.

Este módulo no realiza operaciones de entrada y salida, por lo que la lógica del partido permanece independiente de la interfaz.

### 4.10. Interfaz.hs

Gestiona la interacción entre el usuario y el videojuego mediante una interfaz de consola.

Sus responsabilidades incluyen:

- Mostrar el menú principal.
- Consultar las plantillas de los equipos.
- Mostrar las reglas del videojuego.
- Configurar los partidos.
- Representar el marcador y el diamante.
- Mostrar el conteo y los jugadores actuales.
- Recibir las decisiones del usuario.
- Validar las entradas.
- Mostrar los resultados de las jugadas.
- Presentar el resultado final del partido.

También contiene el bucle recursivo encargado de conducir el desarrollo interactivo del partido.

Las operaciones de entrada y salida se representan mediante el tipo `IO`.

La interfaz utiliza las funciones proporcionadas por el motor para realizar las transformaciones del estado, en lugar de implementar nuevamente las reglas del juego.

### 4.11. Main.hs

Es el punto de entrada del programa.

Su única responsabilidad es iniciar la ejecución del menú principal del videojuego.

```haskell
module Main where

import Interfaz (menuPrincipal)

main :: IO ()
main = menuPrincipal
```

La simplicidad de este módulo es consecuencia de la distribución de responsabilidades entre los demás componentes del sistema.

## 5. Diagrama de dependencias

El siguiente diagrama representa las dependencias directas entre los módulos del videojuego.

Las flechas indican qué módulos utilizan las definiciones de otros módulos.

```mermaid
graph TD
    Main --> Interfaz

    Interfaz --> Juego
    Interfaz --> Equipos
    Interfaz --> Habilidades
    Interfaz --> Lanzamiento
    Interfaz --> State
    Interfaz --> Tipos

    Juego --> State
    Juego --> Bases
    Juego --> Lanzamiento
    Juego --> Habilidades
    Juego --> CPU
    Juego --> Tipos

    CPU --> Aleatorio
    CPU --> Lanzamiento
    CPU --> Tipos

    Lanzamiento --> Aleatorio
    Lanzamiento --> Habilidades
    Lanzamiento --> Tipos

    Equipos --> Tipos
    Bases --> Tipos
    Habilidades --> Tipos
```

La organización de las dependencias evita la existencia de ciclos entre los módulos.

Los componentes encargados de representar los datos y realizar operaciones auxiliares no dependen de la interfaz ni del punto de entrada del programa.

## 6. Organización por responsabilidades

Desde el punto de vista de sus responsabilidades, la arquitectura puede agruparse en cuatro niveles conceptuales.

### 6.1. Representación de datos

Comprende los módulos encargados de definir las entidades del dominio y los datos iniciales del videojuego.

- Tipos.hs.
- Equipos.hs.

### 6.2. Lógica del dominio

Comprende los módulos encargados de implementar las reglas, probabilidades y decisiones del videojuego.

- Bases.hs.
- Lanzamiento.hs.
- Habilidades.hs.
- CPU.hs.

### 6.3. Coordinación y servicios auxiliares

Comprende los componentes encargados de coordinar el desarrollo del partido y proporcionar mecanismos auxiliares de cómputo.

- Juego.hs.
- State.hs.
- Aleatorio.hs.

### 6.4. Presentación e interacción

Comprende los módulos encargados de iniciar el programa y gestionar la comunicación con el usuario.

- Main.hs.
- Interfaz.hs.

Esta agrupación representa una separación conceptual de responsabilidades y no una restricción estricta sobre las dependencias entre los módulos.

## 7. Gestión del estado

Uno de los principales problemas durante el diseño del videojuego fue representar un partido cuyo estado cambia continuamente sin recurrir a la asignación de variables mutables.

En la programación funcional, una variable no puede modificar su valor una vez establecido. Por tanto, la evolución del partido se representa mediante transformaciones que producen nuevos valores del tipo `EstadoJuego`.

Este tipo almacena, entre otros elementos:

- Inning actual.
- Mitad del inning.
- Conteo de bolas, strikes y outs.
- Ocupación de las bases.
- Marcador.
- Equipos participantes.
- Dificultad.
- Posición actual de cada bateador.
- Estado de las habilidades especiales.
- Historial de decisiones y resultados.
- Semilla pseudoaleatoria.

Por ejemplo, la función encargada de registrar un out se define como:

```haskell
registrarOut :: EstadoJuego -> EstadoJuego
registrarOut estado =
    estado
        { outs = min 3 (outs estado + 1) }
```

La expresión devuelve un nuevo valor del tipo `EstadoJuego` en el que se ha establecido la cantidad correspondiente de outs, manteniendo los demás campos.

El estado recibido como argumento no es modificado.

Esta forma de representar las transformaciones permite conservar las propiedades características de las funciones matemáticas, especialmente la transparencia referencial y la ausencia de efectos colaterales.

## 8. Flujo de ejecución de un partido

El funcionamiento general del videojuego comienza en el módulo Main, desde el cual se ejecuta el menú principal de Interfaz.

Una vez seleccionados los equipos, la dificultad y la condición de local o visitante, se genera la semilla inicial y se construye el estado correspondiente al inicio del partido.

A partir de este momento, el programa ejecuta recursivamente el ciclo del juego.

```mermaid
flowchart TD
    A[Inicio del programa] --> B[Menu principal]
    B --> C[Configuracion del partido]
    C --> D[Inicializar EstadoJuego]

    D --> E{Partido terminado?}

    E -->|No| F{Usuario al bate?}

    F -->|Si| G[CPU prepara lanzamiento]
    G --> H[Usuario decide como batear]

    F -->|No| I[Usuario selecciona lanzamiento]
    I --> J[CPU decide como batear]

    H --> K[Resolver lanzamiento]
    J --> K

    K --> L[Obtener nuevo estado]
    L --> M[Mostrar resultado]
    M --> E

    E -->|Si| N[Mostrar ganador]
    N --> B
```

Cada lanzamiento produce un nuevo estado que será utilizado como argumento en la siguiente llamada recursiva.

El proceso continúa hasta que se satisfacen las condiciones de finalización del partido.

## 9. Separación entre funciones puras y entrada/salida

La arquitectura establece una separación entre las funciones encargadas de realizar los cómputos del videojuego y las operaciones que requieren interacción con el exterior.

Los módulos que implementan el motor contienen funciones cuyos resultados dependen exclusivamente de sus argumentos.

Por otra parte, el módulo Interfaz concentra las operaciones de entrada y salida, tales como:

- Lectura de las decisiones del usuario.
- Escritura de información en la consola.
- Obtención de la semilla inicial a partir del reloj del sistema.

La comunicación entre la interfaz y el motor se realiza mediante la aplicación de funciones y la ejecución de cómputos representados mediante State.

Por ejemplo:

```haskell
let (informe, nuevoEstado) =
        runState
            (resolverBateoHumano
                lanzamiento
                decision)
            estadoDecision
```

La operación produce un informe del lanzamiento y un nuevo estado del partido.

Posteriormente, la interfaz utiliza estos valores para mostrar los resultados al usuario y continuar la ejecución.

Esta separación facilita la verificación individual de las funciones del motor, puesto que pueden evaluarse sin necesidad de ejecutar la interfaz de consola.

## 10. Ventajas de la arquitectura

La organización adoptada proporciona las siguientes ventajas:

- Modularidad: cada componente posee responsabilidades específicas.
- Mantenibilidad: las modificaciones pueden concentrarse en los módulos relacionados con la funcionalidad correspondiente.
- Reutilización: determinados componentes, como State y Aleatorio, son independientes de las reglas del béisbol.
- Extensibilidad: permite incorporar nuevos equipos, habilidades y mecánicas mediante modificaciones localizadas.
- Facilidad de verificación: las funciones puras pueden evaluarse utilizando argumentos conocidos.
- Reproducibilidad: los cómputos pseudoaleatorios pueden reproducirse utilizando la misma semilla y las mismas decisiones.
- Independencia de la interfaz: las reglas del partido no dependen de las operaciones de presentación.

Estas características constituyen ventajas del diseño adoptado, aunque su comprobación completa requiere la realización de pruebas funcionales.

## 11. Conclusiones

La arquitectura de Baseball Manager fue diseñada teniendo en cuenta las características fundamentales de la programación funcional y los principios estudiados en la asignatura de Programación Declarativa.

La representación del dominio mediante tipos definidos por el programador, el uso de funciones puras, la recursividad y la gestión funcional del estado permiten expresar las reglas del videojuego sin depender de mecanismos de asignación mutable.

La distribución de responsabilidades entre los once módulos proporciona una estructura organizada y facilita la comprensión del funcionamiento general del sistema.

## 12. Referencias bibliográficas

- Borbolla Hernández, Hiram. Conferencia 1: Programación Declarativa. Programación Declarativa vs. Programación Imperativa.
- Borbolla Hernández, Hiram. Conferencia 7: Programación Declarativa. Introducción a la Programación Funcional. Definición de Funciones. Tipos y clases de tipos.
- Borbolla Hernández, Hiram. Conferencia 8: Programación Declarativa. Características de la Programación Funcional.
- Borbolla Hernández, Hiram. Conferencia 9: Programación Declarativa. Estrategia de evaluación perezosa. Definición de tipos y clases de tipos.
- Código fuente del proyecto Baseball Manager.
