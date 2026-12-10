# Aplicación de la programación funcional

## 1. Introducción

Baseball Manager fue desarrollado utilizando Haskell, un lenguaje perteneciente al paradigma de programación funcional.

La programación funcional constituye uno de los principales subparadigmas de la programación declarativa y se caracteriza por utilizar el lenguaje de las funciones matemáticas para expresar programas, empleando la reducción de expresiones como mecanismo computacional para obtener resultados.

Según los contenidos estudiados en la asignatura, este paradigma permite concentrar la atención en qué se desea computar, en lugar de describir detalladamente cada paso de ejecución necesario para obtener el resultado.

En Baseball Manager, este enfoque se aplica mediante funciones que representan las reglas del béisbol, los atributos de los jugadores, las decisiones de la computadora y las transformaciones que experimenta el estado del partido.

El desarrollo del proyecto permitió aplicar diferentes conceptos fundamentales de la programación funcional, entre ellos:

- Definición de funciones.
- Tipos de datos definidos por el usuario.
- Transparencia referencial.
- Inmutabilidad.
- Recursividad.
- Polimorfismo.
- Funciones de orden superior.
- Funciones anónimas.
- Currificación.
- Evaluación perezosa.
- Clases de tipos.

## 2. Programación declarativa y funcional

La programación declarativa permite especificar las condiciones, propiedades, relaciones y transformaciones que describen un problema, dejando que los mecanismos internos del lenguaje se encarguen de realizar los cómputos correspondientes.

Dentro de este paradigma, la programación funcional se basa en el concepto de función.

En la programación imperativa, un programa suele describir una secuencia de instrucciones que modifican el estado del sistema hasta alcanzar un resultado.

En cambio, en la programación funcional se describen los resultados mediante funciones y expresiones.

En Baseball Manager, esta diferencia se aprecia especialmente en la representación del estado del partido.

En lugar de depender de variables globales que se modifican durante la ejecución, el motor utiliza valores que representan el estado actual y funciones que producen nuevos estados.

Esta organización permite separar la definición de las reglas del videojuego de los detalles relacionados con su ejecución.

## 3. Fundamentos de la programación funcional

### 3.1. Funciones matemáticas

Según la conferencia 7, una función es una correspondencia que toma uno o más argumentos y produce un único resultado.

En Haskell, las funciones se definen mediante ecuaciones que establecen cómo obtener el resultado a partir de los argumentos recibidos.

Su forma general es:

```haskell
nombreFuncion argumento1 argumento2 = expresion
```

En Baseball Manager se utilizan funciones para representar las diferentes operaciones del videojuego.

Por ejemplo, en el módulo Aleatorio.hs se define:

```haskell
siguiente :: Int -> (Double, Int)
```

Esta función recibe una semilla entera y devuelve un número pseudoaleatorio junto con una nueva semilla.

Su resultado está determinado por el valor recibido como argumento.

### 3.2. Cálculo lambda

La programación funcional tiene sus fundamentos teóricos en el cálculo lambda, un sistema formal desarrollado por Alonzo Church para estudiar la definición y aplicación de funciones.

En este modelo se distinguen dos operaciones fundamentales:

- Abstracción: definición de una función.
- Aplicación: utilización de una función sobre un argumento.

Una expresión lambda puede representarse de la siguiente manera:

```haskell
\x -> x + 5
```

Esta expresión representa una función anónima que recibe un valor y devuelve su suma con cinco.

En el proyecto, este mecanismo aparece en diferentes operaciones de procesamiento de listas y selección de alternativas.

Por ejemplo:

```haskell
map
    (\l -> (l, pesoLanzamientoCPU estado bateador lanzador l))
    lanzamientosDisponibles
```

La función anónima recibe un tipo de lanzamiento y construye una pareja formada por dicho lanzamiento y su peso correspondiente.

## 4. Transparencia referencial

La transparencia referencial establece que el resultado de aplicar una función sobre determinados argumentos depende exclusivamente de los valores de entrada.

Esta propiedad implica que una función pura no modifica información externa ni produce efectos colaterales.

La conferencia 8 destaca que la transparencia referencial facilita la depuración, la verificación y las pruebas individuales de las funciones.

En Baseball Manager, esta propiedad se aplica principalmente en los módulos que contienen la lógica del videojuego.

Por ejemplo:

```haskell
frecuencia :: Eq a => a -> [a] -> Double

frecuencia _ [] = 0

frecuencia elemento lista =
    fromIntegral (length (filter (== elemento) lista))
    / fromIntegral (length lista)
```

La función calcula la frecuencia de un elemento dentro de una lista.

Para unos mismos argumentos, el resultado siempre será el mismo.

No depende de variables globales, de operaciones anteriores ni de modificaciones externas.

Otro ejemplo es el generador pseudoaleatorio:

```haskell
siguiente :: Int -> (Double, Int)
```

Aunque genera valores pseudoaleatorios, sigue siendo una función pura, ya que el resultado depende exclusivamente de la semilla recibida.

Si se proporciona la misma semilla, se obtiene el mismo resultado.

Esta característica permite reproducir secuencias de resultados y facilita la comprobación de las operaciones del generador.

## 5. Inmutabilidad y ausencia de asignaciones destructivas

La programación funcional no utiliza la asignación destructiva de variables como mecanismo habitual de actualización de información.

Cuando se obtiene un valor, este no se modifica posteriormente. En su lugar, se construyen nuevos valores a partir de los anteriores.

En Baseball Manager, el estado del partido se representa mediante el tipo EstadoJuego.

Este contiene información como:

- Inning actual.
- Conteo de bolas y strikes.
- Cantidad de outs.
- Ocupación de las bases.
- Marcador.
- Equipos participantes.
- Dificultad seleccionada.
- Historial de decisiones.
- Semilla pseudoaleatoria.

Cuando ocurre una jugada, se obtiene un nuevo estado que representa la situación posterior del encuentro.

La información anterior no se modifica directamente.

Esta forma de trabajo facilita el seguimiento de las transformaciones del partido y evita depender de modificaciones ocultas de variables globales.

## 6. Recursividad

La recursividad es uno de los mecanismos fundamentales de definición de funciones en los lenguajes funcionales.

Consiste en definir una función mediante su propia aplicación, estableciendo uno o varios casos que permiten determinar cuándo termina el proceso.

En Baseball Manager se utiliza en diferentes partes del sistema.

### 6.1. Generación de números pseudoaleatorios

El módulo Aleatorio.hs define una función recursiva para generar una lista potencialmente infinita de valores pseudoaleatorios.

```haskell
aleatorios :: Int -> [Double]

aleatorios semilla =
    let (v, s') = siguiente semilla
    in v : aleatorios s'
```

En cada llamada se obtiene un nuevo valor y una nueva semilla, que se utiliza para generar el siguiente elemento de la lista.

La expresión `:` permite construir la lista incorporando el valor actual al resultado de la llamada recursiva.

### 6.2. Desarrollo del partido

También se utiliza recursividad en la ejecución interactiva del encuentro.

La función `jugarPartido` del módulo Interfaz.hs recibe el estado actual y continúa el desarrollo del partido mientras no se haya determinado un ganador.

Su implementación es:

```haskell
jugarPartido :: EstadoJuego -> IO ()
jugarPartido estado

    | partidoTerminado estado =
        mostrarFinPartido estado

    | otherwise = do

        siguienteEstado <-
            if humanoEstaBateando estado

                then turnoBateoHumano estado

                else turnoPicheoHumano estado

        case siguienteEstado of

            Nothing -> do

                putStrLn ""
                putStrLn "El partido no pudo continuar."

                pausar

            Just nuevoEstado ->
                jugarPartido nuevoEstado
```

La función vuelve a ejecutarse utilizando el nuevo estado del partido como argumento.

Cuando se cumple la condición de finalización, se muestra el resultado del encuentro y termina la recursión.

De esta manera, la recursividad permite representar el ciclo de juego sin recurrir a un bucle imperativo tradicional.

## 7. Sistema de tipos

Haskell posee un sistema de tipos estático y fuerte.

Esto significa que las expresiones tienen tipos asociados y que el compilador comprueba la compatibilidad entre ellos antes de ejecutar el programa.

El lenguaje también incorpora inferencia de tipos, permitiendo deducir determinados tipos sin que el programador tenga que declararlos explícitamente en todas las expresiones.

En Baseball Manager se utilizan declaraciones de tipos para representar las entidades y operaciones del videojuego.

Por ejemplo:

```haskell
data Zona
    = FueraArriba
    | Alta
    | Media
    | Baja
    | FueraAbajo
    deriving (Show, Eq, Enum, Bounded)
```

Esta declaración establece los cinco valores posibles del tipo Zona.

Otro ejemplo es:

```haskell
data Resultado
    = Strike
    | Bola
    | Foul
    | Out
    | Sencillo
    | Doble
    | Triple
    | HomeRun
    deriving (Show, Eq)
```

El tipo Resultado permite representar explícitamente los diferentes resultados posibles de un lanzamiento.

La utilización de tipos específicos evita representar estas situaciones mediante valores numéricos o cadenas de texto sin restricciones.

## 8. Tipos algebraicos y correspondencia de patrones

Los tipos algebraicos permiten definir nuevos tipos de datos mediante constructores que representan sus diferentes valores posibles.

En el proyecto se utilizan para representar:

- Zonas de lanzamiento.
- Zonas de swing.
- Tipos de lanzamiento.
- Resultados.
- Dificultades.
- Habilidades especiales.
- Participantes del encuentro.

También se utiliza correspondencia de patrones para definir el comportamiento de las funciones dependiendo de los valores recibidos.

Por ejemplo:

```haskell
zonaDelSwing :: ZonaSwing -> Zona

zonaDelSwing SwingAlto  = Alta
zonaDelSwing SwingMedio = Media
zonaDelSwing SwingBajo  = Baja
```

Cada patrón determina el resultado correspondiente a una variante del tipo ZonaSwing.

Otro ejemplo aparece en la selección del comportamiento de la CPU:

```haskell
case dificultad estado of

    Facil ->
        ...

    Normal ->
        ...

    Dificil ->
        ...
```

La correspondencia de patrones permite expresar las diferentes estrategias sin necesidad de utilizar estructuras de selección basadas en cadenas de texto.

## 9. Polimorfismo

El polimorfismo permite definir funciones que pueden trabajar con diferentes tipos de datos, siempre que estos satisfagan las restricciones necesarias.

En Haskell se utilizan variables de tipo para representar los tipos que pueden tomar los argumentos y resultados de una función.

Un ejemplo presente en Baseball Manager es:

```haskell
frecuencia :: Eq a => a -> [a] -> Double
```

La variable de tipo `a` indica que la función puede trabajar con diferentes tipos de elementos.

La restricción `Eq a` establece que el tipo utilizado debe pertenecer a la clase Eq, ya que la función necesita comparar elementos para determinar sus apariciones.

Por tanto, esta misma función puede utilizarse para calcular la frecuencia de zonas, tipos de lanzamiento o decisiones del bateador.

Otro ejemplo es el tipo State:

```haskell
newtype State s a =
    State { runState :: s -> (a, s) }
```

Este tipo es polimórfico porque puede representar transformaciones sobre diferentes tipos de estado y producir resultados de diferentes tipos.

## 10. Funciones de orden superior

Según la conferencia 8, una función de orden superior es aquella que recibe una función como argumento o devuelve una función como resultado.

Haskell permite tratar las funciones como elementos de primera clase, por lo que pueden utilizarse dentro de otras funciones.

En Baseball Manager se utilizan diferentes funciones de orden superior para procesar listas.

### 10.1. Función filter

La función filter recibe un predicado y una lista, devolviendo únicamente los elementos que satisfacen dicho predicado.

En el módulo CPU.hs se utiliza para eliminar las alternativas que tienen un peso no positivo:

```haskell
opcionesValidas =
    filter
        (\(_, peso) -> peso > 0)
        opciones
```

La función anónima comprueba el peso de cada alternativa y permite conservar solamente aquellas que pueden participar en la selección.

### 10.2. Función map

La función map recibe una función y una lista, aplicando la primera a todos los elementos de la segunda.

En Baseball Manager se utiliza para construir las alternativas ponderadas de selección.

```haskell
opciones =
    map
        (\l ->
            (l, pesoLanzamientoCPU
                estado bateador lanzador l))
        lanzamientosDisponibles
```

De esta manera, cada tipo de lanzamiento se transforma en una pareja que contiene el lanzamiento y su peso correspondiente.

### 10.3. Combinación de funciones

El uso conjunto de funciones de orden superior permite construir operaciones más complejas a partir de otras más sencillas.

Por ejemplo, en la función frecuencia se combina filter con length para contar las apariciones de un elemento.

```haskell
length (filter (== elemento) lista)
```

Primero se seleccionan los elementos que coinciden con el valor buscado y posteriormente se calcula la cantidad de elementos de la lista resultante.

## 11. Funciones anónimas

Las funciones anónimas son funciones que se definen sin asignarles un nombre explícito.

En Haskell se representan mediante expresiones lambda.

En Baseball Manager aparecen principalmente durante el procesamiento de listas y la selección de alternativas.

Por ejemplo:

```haskell
\(_, peso) -> peso > 0
```

Esta expresión representa un predicado que recibe una pareja y comprueba si su segundo componente es positivo.

Otro ejemplo es:

```haskell
\zona ->
    (zona, pesoZonaCPU estado bateador zona)
```

Esta función permite asociar cada zona con el peso calculado por la inteligencia artificial.

La utilización de funciones anónimas permite expresar operaciones específicas directamente en el lugar donde son necesarias.

## 12. Currificación y aplicación parcial

La currificación consiste en representar funciones de varios argumentos mediante funciones que reciben sus argumentos uno a uno y pueden devolver otras funciones.

Haskell utiliza este modelo de manera natural.

Por ejemplo, la función:

```haskell
frecuencia :: Eq a => a -> [a] -> Double
```

Puede recibir primero un elemento y posteriormente una lista.

Si se proporciona solamente el primer argumento, se obtiene una nueva función que espera recibir la lista.

Por ejemplo:

```haskell
frecuencia FueraArriba
```

Esta expresión representa una función que espera una lista de zonas y devuelve la frecuencia de FueraArriba.

La aplicación parcial permite reutilizar funciones sin tener que definir una nueva función completa para cada situación.

En el proyecto también se aprecia en expresiones como:

```haskell
filter (== elemento) lista
```

El operador de igualdad se aplica parcialmente para construir un predicado que compara cada elemento con el valor buscado.

## 13. Evaluación perezosa

La evaluación perezosa es una característica de Haskell que consiste en evaluar los argumentos de una función solamente cuando son necesarios para obtener el resultado.

Según la conferencia 9, esta estrategia permite trabajar con estructuras de datos potencialmente infinitas sin necesidad de calcular todos sus elementos previamente.

En Baseball Manager, el módulo Aleatorio.hs define una lista potencialmente infinita mediante la función:

```haskell
aleatorios :: Int -> [Double]

aleatorios semilla =
    let (v, s') = siguiente semilla
    in v : aleatorios s'
```

La lista no necesita calcularse completamente para poder utilizar sus primeros elementos.

Por ejemplo, sería posible solicitar solamente una cantidad determinada de valores:

```haskell
take 5 (aleatorios 12345)
```

De esta forma se obtienen los primeros cinco elementos sin necesidad de generar toda la secuencia.

En el sistema de decisiones del videojuego también se utiliza la generación explícita de valores pseudoaleatorios mediante una semilla que se actualiza y se transmite entre operaciones.

Es importante distinguir entre la definición de la lista infinita y el mecanismo de generación de valores que se utiliza directamente en las decisiones del partido.

## 14. Clases de tipos

Las clases de tipos permiten establecer conjuntos de operaciones que pueden utilizarse sobre diferentes tipos de datos.

En Haskell, una clase define un conjunto de funciones que deben proporcionar los tipos que declaran ser instancias de ella.

En Baseball Manager se utilizan diferentes clases de tipos.

### 14.1. Clase Eq

Permite comparar valores mediante operaciones de igualdad y desigualdad.

Se utiliza, entre otras cosas, para comparar zonas, resultados, habilidades y decisiones.

En el proyecto aparece mediante declaraciones como:

```haskell
deriving (Show, Eq)
```

También se utiliza como restricción en la función frecuencia:

```haskell
frecuencia :: Eq a => a -> [a] -> Double
```

### 14.2. Clase Show

Permite obtener una representación textual de los valores.

Se utiliza para mostrar información de los jugadores, equipos y elementos del partido.

### 14.3. Clases Enum y Bounded

Algunos tipos, como Zona y ZonaSwing, también son instancias de las clases Enum y Bounded.

Estas clases permiten trabajar con valores enumerados y conocer sus límites.

En el proyecto se declaran mediante:

```haskell
deriving (Show, Eq, Enum, Bounded)
```

### 14.4. Derivación de instancias

Haskell permite generar automáticamente determinadas instancias de clases de tipos mediante la palabra clave deriving.

En Baseball Manager se utiliza este mecanismo para evitar implementar manualmente operaciones como la comparación y la representación textual de muchos tipos definidos por el usuario.

## 15. Gestión funcional del estado mediante State

Además de los conceptos anteriores, el proyecto incorpora una implementación propia de la mónada State.

Este componente permite representar operaciones que reciben un estado, realizan una transformación y producen un resultado junto con el nuevo estado.

Su definición es:

```haskell
newtype State s a =
    State { runState :: s -> (a, s) }
```

El parámetro `s` representa el tipo del estado, mientras que `a` representa el tipo del resultado.

La implementación incorpora las instancias de tres clases de tipos fundamentales:

- Functor.
- Applicative.
- Monad.

### 15.1. Functor

La instancia Functor permite aplicar una función sobre el resultado de un cómputo sin alterar la transformación del estado.

```haskell
instance Functor (State s) where
    fmap f (State g) =
        State $ \s ->
            let (a, s') = g s
            in (f a, s')
```

### 15.2. Applicative

La instancia Applicative permite combinar cómputos que trabajan sobre el mismo tipo de estado.

```haskell
instance Applicative (State s) where
    pure a = State $ \s -> (a, s)

    State f <*> State g = State $ \s ->
        let (h, s1) = f s
            (a, s2) = g s1
        in (h a, s2)
```

### 15.3. Monad

La instancia Monad permite encadenar operaciones en las que el resultado de un cómputo determina el siguiente.

```haskell
instance Monad (State s) where
    State g >>= f = State $ \s ->
        let (a, s1) = g s
        in runState (f a) s1
```

### 15.4. Operaciones auxiliares

La implementación también incluye las funciones:

```haskell
get :: State s s
get = State $ \s -> (s, s)

put :: s -> State s ()
put s = State $ \_ -> ((), s)

modify :: (s -> s) -> State s ()
modify f = State $ \s -> ((), f s)
```

Estas operaciones permiten obtener el estado actual, establecer uno nuevo y aplicar una transformación sobre él.

### 15.5. Aplicación en el videojuego

En Baseball Manager, State se utiliza para organizar las operaciones que modifican el desarrollo del partido.

Por ejemplo, la interfaz ejecuta operaciones del motor mediante:

```haskell
let (informe, nuevoEstado) =
    runState
        (resolverBateoHumano
            lanzamiento
            decision)
        estadoDecision
```

La operación devuelve un informe de la jugada y el nuevo estado del partido.

De esta forma, las transformaciones del estado permanecen explícitas y no requieren modificar variables globales.

La utilización de State constituye una herramienta adicional de programación funcional aplicada al proyecto, aunque su desarrollo específico no forma parte de los temas centrales explicados en las conferencias 7, 8 y 9.

## 16. Entrada y salida mediante IO

Aunque la lógica del videojuego se encuentra organizada mediante funciones y transformaciones funcionales, el programa necesita comunicarse con el usuario.

Para ello se utiliza el tipo IO de Haskell.

Este permite representar operaciones que interactúan con el exterior, como:

- Leer las opciones seleccionadas por el usuario.
- Mostrar información en la consola.
- Solicitar decisiones de bateo y picheo.
- Mostrar el resultado de los lanzamientos.
- Obtener la semilla inicial a partir del reloj del sistema.

La función principal del programa tiene el tipo:

```haskell
main :: IO ()
```

La utilización de IO permite mantener las operaciones de entrada y salida separadas de las funciones que implementan las reglas del partido.

De esta manera, la lógica del videojuego puede analizarse y verificarse independientemente de la presentación en consola.

## 17. Aplicación de los conceptos en los módulos

La siguiente tabla resume la relación entre los principales conceptos de programación funcional y su aplicación en Baseball Manager.

| Concepto | Módulo o componente |
|---|---|
| Definición de funciones | Todos los módulos |
| Transparencia referencial | Aleatorio, CPU, Lanzamiento y Bases |
| Inmutabilidad | Tipos, Juego y State |
| Recursividad | Aleatorio e Interfaz |
| Tipos algebraicos | Tipos |
| Correspondencia de patrones | CPU, Lanzamiento e Interfaz |
| Polimorfismo | CPU y State |
| Funciones de orden superior | CPU |
| Funciones anónimas | CPU |
| Currificación | CPU |
| Evaluación perezosa | Aleatorio |
| Clases de tipos | Tipos y State |
| Comprensión de listas | Equipos |
| IO | Interfaz y Main |

## 18. Consideraciones sobre los conceptos estudiados

No todos los mecanismos presentados en las conferencias tienen necesariamente una aplicación directa en los módulos del proyecto.

Por ejemplo, la comprensión de listas sí aparece en el módulo Equipos.hs, dentro de la función buscarEquipo, que permite localizar un equipo por su nombre.

Su implementación es:

```haskell
buscarEquipo :: String -> Maybe Equipo

buscarEquipo nombre =
    case [e | e <- equiposDisponibles,
              nombreEquipo e == nombre] of

        (e:_) -> Just e
        []    -> Nothing
```

La expresión `[e | e <- equiposDisponibles, nombreEquipo e == nombre]` recorre los equipos disponibles y conserva aquellos cuyo nombre coincide con el solicitado.

En cambio, no se identifica un uso explícito del operador de composición de funciones `(.)` en los módulos revisados.

Por esta razón, la documentación distingue entre los conceptos que aparecen directamente en el código y aquellos que forman parte del marco teórico de la asignatura.

## 19. Conclusiones

El desarrollo de Baseball Manager permitió aplicar de manera práctica diferentes características de la programación funcional mediante Haskell.

La utilización de funciones puras, tipos algebraicos, recursividad, polimorfismo y evaluación perezosa permitió representar las reglas y operaciones del videojuego de forma estructurada.

Asimismo, la implementación propia de State permitió gestionar las transformaciones del partido manteniendo explícita la evolución de su estado.

La separación entre la lógica funcional y las operaciones de entrada y salida contribuyó a organizar el proyecto en módulos con responsabilidades diferenciadas.

En conjunto, Baseball Manager constituye una aplicación práctica de los fundamentos de la programación funcional estudiados en la asignatura de Programación Declarativa.

## 20. Referencias bibliográficas

- Borbolla Hernández, Hiram. Conferencia 1: Programación Declarativa. Programación Declarativa vs. Programación Imperativa.
- Borbolla Hernández, Hiram. Conferencia 7: Programación Declarativa. Introducción a la Programación Funcional. Definición de Funciones. Tipos y clases de tipos.
- Borbolla Hernández, Hiram. Conferencia 8: Programación Declarativa. Características de la Programación Funcional.
- Borbolla Hernández, Hiram. Conferencia 9: Programación Declarativa. Estrategia de evaluación perezosa. Definición de tipos y clases de tipos.
- Código fuente del proyecto Baseball Manager.