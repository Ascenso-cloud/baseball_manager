
# Inteligencia artificial

## 1. Introducción

Baseball Manager incorpora un sistema de inteligencia artificial que permite disputar partidos contra un equipo controlado por la computadora (CPU).

La CPU participa tanto en la fase ofensiva como en la defensiva. Sus decisiones se realizan mediante funciones que analizan la información disponible durante el partido y seleccionan acciones de acuerdo con diferentes criterios.

El comportamiento de la inteligencia artificial está organizado en tres niveles de dificultad:

- Fácil.
- Normal.
- Difícil.

Cada nivel introduce diferentes grados de análisis y adaptación, con el propósito de ofrecer experiencias de juego diferenciadas.

## 2. Funcionamiento general de la CPU

La CPU debe tomar decisiones dependiendo de su participación en el partido.

Cuando actúa como pitcher, necesita seleccionar:

- El tipo de lanzamiento.
- La zona del lanzamiento.
- El momento de utilizar una habilidad defensiva.

Cuando actúa como bateador, debe decidir:

- Si realiza un swing o espera el lanzamiento.
- La zona en la que realizará el swing.
- El momento de utilizar una habilidad ofensiva.

Las decisiones se realizan considerando información como:

- Los atributos del bateador.
- Los atributos del pitcher.
- El conteo de bolas y strikes.
- La cantidad de outs.
- La ocupación de las bases.
- El marcador.
- El inning actual.
- La lectura aproximada del lanzamiento.
- Las decisiones anteriores del usuario, cuando la dificultad lo permite.

## 3. Sistema de selección por pesos

Una de las principales características de la inteligencia artificial es el empleo de un sistema de selección aleatoria ponderada.

En lugar de asignar la misma probabilidad a todas las alternativas, cada opción recibe un peso que representa su importancia relativa.

La función encargada de realizar esta selección es:

```haskell
elegirPorPeso :: [(a, Double)] -> Int -> (Maybe a, Int)
```

Su funcionamiento consiste en:

1. Eliminar las opciones cuyos pesos no sean positivos.
2. Calcular la suma de los pesos restantes.
3. Generar un número pseudoaleatorio.
4. Utilizar ese número para seleccionar una alternativa proporcionalmente a su peso.
5. Devolver la opción seleccionada junto con la nueva semilla.

De esta forma, una alternativa con mayor peso tendrá más posibilidades de ser elegida, aunque no necesariamente será seleccionada en todas las ocasiones.

El mecanismo permite introducir variabilidad en las decisiones de la computadora sin perder el control sobre sus criterios estratégicos.

## 4. CPU en función de la dificultad

### 4.1. Dificultad Fácil

La dificultad Fácil presenta un comportamiento básico y menos elaborado.

Cuando la CPU actúa como pitcher, utiliza pesos iniciales para seleccionar el tipo de lanzamiento y la zona.

Los pesos iniciales de los tipos de lanzamiento son:

| Tipo | Peso |
|---|---:|
| Recta | 40 |
| Curva | 30 |
| Slider | 30 |

Para las zonas se utilizan los siguientes pesos:

| Zona | Peso |
|---|---:|
| Fuera arriba | 15 |
| Alta | 25 |
| Media | 20 |
| Baja | 25 |
| Fuera abajo | 15 |

La dificultad Fácil conserva los ajustes correspondientes al conteo, pero no incorpora los ajustes avanzados basados en los atributos del bateador, las características del pitcher o las situaciones particulares del partido para estas selecciones.

Cuando actúa como bateador, la CPU interpreta las pistas recibidas y utiliza pesos modificados para elegir la zona del swing.

También aplica una probabilidad de realizar swing basada principalmente en la lectura y el conteo.

En este nivel no se incorporan los ajustes avanzados por atributos y situación ni el análisis de patrones del usuario.

### 4.2. Dificultad Normal

La dificultad Normal incorpora un análisis más elaborado de las circunstancias del partido.

Cuando actúa como pitcher, la CPU modifica los pesos de selección considerando:

- Los atributos del bateador contrario.
- La velocidad y calidad del pitcher.
- El conteo de bolas y strikes.
- La ocupación de las bases.
- La cantidad de outs.
- La situación del marcador y del inning.

Por ejemplo, puede modificar la selección de un lanzamiento en función del poder del bateador contrario o de la calidad de su propio pitcher.

Cuando actúa como bateador, la CPU considera:

- La pista recibida.
- El tipo de lanzamiento.
- El atributo de contacto.
- El atributo de ojo.
- La calidad del pitcher.
- El conteo.
- La presencia de corredores en posición anotadora.
- Las circunstancias del partido.

La CPU también modifica su agresividad dependiendo de la situación.

Por ejemplo, con dos strikes puede aumentar su disposición a realizar swing, mientras que con tres bolas puede adoptar una actitud más conservadora.

Este nivel ofrece decisiones más relacionadas con el contexto del encuentro que las de la dificultad Fácil.

### 4.3. Dificultad Difícil

La dificultad Difícil incorpora los mecanismos de análisis de la dificultad Normal y añade una característica adicional: la adaptación a los patrones de juego del usuario.

Para ello, utiliza los historiales almacenados en el estado del partido.

Entre los historiales disponibles se encuentran:

- `historialSwingsHumano`.
- `historialZonasHumano`.
- `historialLanzamientosHumano`.

La CPU analiza las decisiones recientes y modifica los pesos de sus alternativas para aprovechar las tendencias identificadas.

El sistema necesita disponer de al menos cinco decisiones para comenzar a realizar el análisis de patrones y considera como máximo las diez decisiones recientes.

#### Adaptación defensiva

Cuando la CPU actúa como pitcher, analiza las decisiones ofensivas anteriores del usuario.

Puede identificar tendencias como:

- Preferencia por los swings altos.
- Preferencia por los swings medios.
- Preferencia por los swings bajos.
- Frecuencia con la que el usuario decide no hacer swing.

Con esta información modifica los pesos de selección de las zonas de lanzamiento.

Por ejemplo, si el usuario realiza frecuentemente swings altos, la CPU puede aumentar el peso de las zonas bajas y exteriores inferiores para intentar aprovechar esa tendencia.

#### Adaptación ofensiva

Cuando la CPU actúa como bateador, analiza los lanzamientos anteriores realizados por el usuario.

Para ello considera:

- La frecuencia con la que el usuario selecciona lanzamientos fuera de la zona.
- La frecuencia de utilización de curvas.
- La frecuencia de utilización de sliders.

También analiza las pistas recibidas y la compatibilidad entre estas y las zonas de swing disponibles.

De esta forma puede modificar su agresividad y los pesos de selección de sus swings.

#### Adaptación según el contexto

La adaptación también considera las circunstancias del encuentro.

El sistema puede incorporar ajustes adicionales cuando el partido se encuentra en una situación crítica, especialmente durante las entradas finales y cuando existe poca diferencia en el marcador.

## 5. Análisis de las decisiones anteriores

El módulo CPU.hs contiene funciones específicas para analizar frecuencias dentro de los historiales.

Una de ellas es:

```haskell
frecuencia :: Eq a => a -> [a] -> Double

frecuencia _ [] = 0

frecuencia elemento lista =
    fromIntegral (length (filter (== elemento) lista))
    / fromIntegral (length lista)
```

Esta función calcula la proporción de apariciones de un elemento dentro de una lista.

Por ejemplo, permite determinar qué porcentaje de las decisiones recientes del usuario corresponde a swings altos.

Para limitar el análisis se utiliza:

```haskell
ultimasDecisiones :: [a] -> [a]

ultimasDecisiones = take 10
```

Además, se comprueba que la dificultad seleccionada sea Difícil y que existan al menos cinco decisiones disponibles:

```haskell
puedeAnalizar :: Dificultad -> [a] -> Bool

puedeAnalizar nivel decisiones =
    nivel == Dificil
    && length (ultimasDecisiones decisiones) >= 5
```

Estas funciones permiten mantener el análisis de patrones limitado a un conjunto reciente de decisiones, evitando que el comportamiento de la CPU dependa exclusivamente de toda la historia del partido.

## 6. Uso de las habilidades especiales por la CPU

La inteligencia artificial también dispone de mecanismos para decidir cuándo utilizar las habilidades especiales de sus jugadores.

La decisión depende de la habilidad disponible, la dificultad y las circunstancias del partido.

En el caso de las habilidades defensivas, la CPU considera situaciones como:

- La cantidad de strikes.
- La cantidad de bolas.
- La presencia de corredores en posición anotadora.
- La existencia de situaciones críticas.

En las dificultades Normal y Difícil, la selección de estas habilidades incorpora criterios estratégicos más elaborados.

La dificultad Difícil también puede incrementar la probabilidad de utilización de una habilidad cuando se presenta una situación crítica.

El sistema respeta las condiciones de disponibilidad y utilización establecidas para cada habilidad.

## 7. Representación de la inteligencia artificial mediante funciones

La inteligencia artificial se implementa mediante un conjunto de funciones que separan las diferentes responsabilidades de decisión.

Entre las principales se encuentran:

| Función | Responsabilidad |
|---|---|
| `elegirPorPeso` | Selección aleatoria ponderada. |
| `elegirLanzamientoCPU` | Selección del tipo de lanzamiento. |
| `elegirZonaCPU` | Selección de la zona del lanzamiento. |
| `lanzarCPU` | Coordinación de la selección del lanzamiento y su zona. |
| `pesoSwingLectura` | Asignación de pesos a los swings según la pista. |
| `probabilidadSwingCPU` | Cálculo de la probabilidad de realizar swing. |
| `decidirBateoCPU` | Determinación de la decisión ofensiva. |
| `ajusteZonaPatrones` | Adaptación defensiva a las decisiones del usuario. |
| `ajusteSwingPatrones` | Adaptación ofensiva a los lanzamientos del usuario. |
| `ajusteAgresividadPatrones` | Ajuste de la agresividad según tendencias anteriores. |

La separación de estas funciones permite modificar los criterios de decisión sin tener que reescribir todo el comportamiento de la computadora.

## 8. Características y limitaciones

El sistema de inteligencia artificial presenta las siguientes características:

- Utiliza decisiones probabilísticas ponderadas.
- Considera los atributos de los jugadores.
- Analiza el conteo y las circunstancias del encuentro.
- Diferencia su comportamiento según la dificultad.
- Registra decisiones anteriores durante el partido.
- Incorpora adaptación basada en frecuencias y patrones.
- Utiliza números pseudoaleatorios para evitar decisiones completamente predecibles.

Es importante señalar que la adaptación de la dificultad Difícil se basa en reglas y análisis de frecuencias. No utiliza técnicas de aprendizaje automático ni entrena un modelo.

Asimismo, el historial utilizado pertenece al estado del partido y no constituye un sistema de aprendizaje persistente entre diferentes encuentros.

## 9. Conclusiones

La inteligencia artificial de Baseball Manager combina selección probabilística, análisis de atributos y evaluación de situaciones para representar el comportamiento de un equipo controlado por la computadora.

La existencia de tres dificultades permite ofrecer diferentes niveles de complejidad.

Mientras que la dificultad Fácil utiliza criterios básicos, la Normal incorpora análisis de atributos y situaciones, y la Difícil añade adaptación a los patrones recientes del usuario.

Esta organización proporciona una base modular para futuras mejoras de la inteligencia artificial sin modificar directamente las reglas fundamentales del videojuego.
