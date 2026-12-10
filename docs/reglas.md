
# Reglas del videojuego

## 1. Introducción

Baseball Manager es un videojuego de simulación de béisbol por turnos en el que el jugador se enfrenta a un equipo controlado por la computadora.

El objetivo principal consiste en conseguir una mayor cantidad de carreras que el equipo contrario al finalizar el partido.

El videojuego adapta las reglas fundamentales del béisbol a un sistema de decisiones por turnos, en el que intervienen los lanzamientos, las decisiones de bateo, los resultados aleatorios y las habilidades especiales de determinados jugadores.

## 2. Configuración del partido

Antes de comenzar un encuentro, el usuario debe establecer los siguientes parámetros:

- Equipo propio: selección de uno de los cinco equipos disponibles.
- Equipo rival: selección de cualquiera de los equipos restantes.
- Dificultad: Fácil, Normal o Difícil.
- Condición: Local o Visitante.

El equipo seleccionado por el usuario será controlado por el jugador humano, mientras que el equipo rival será controlado por la CPU.

La condición de local o visitante determina el orden de participación de ambos equipos.

## 3. Estructura del partido

Cada partido comienza en el primer inning y está organizado en dos mitades:

- Alta del inning: batea el equipo visitante.
- Baja del inning: batea el equipo local.

Cada mitad del inning termina cuando el equipo que se encuentra bateando acumula tres outs.

Al producirse el tercer out:

1. Se reinician las bolas y los strikes.
2. Se eliminan los corredores de las bases.
3. Se finalizan las habilidades correspondientes.
4. Se intercambian las funciones ofensivas y defensivas.

El partido continúa siguiendo esta estructura hasta que se determina un ganador.

## 4. Desarrollo de un turno al bate

Cada bateador participa individualmente frente al pitcher contrario.

Durante su turno recibe lanzamientos y debe decidir cómo responder ante cada uno.

Las decisiones disponibles son:

- Swing alto.
- Swing medio.
- Swing bajo.
- No hacer swing.
- Activar una habilidad especial, cuando esté disponible.

El bateador puede realizar varios swings durante un mismo turno, siempre que no haya completado su turno mediante un resultado definitivo.

Cuando se produce un hit, un out, un ponche o un boleto, el turno al bate finaliza y el siguiente jugador ocupa su lugar en el lineup.

## 5. Conteo de bolas y strikes

El videojuego utiliza un sistema de conteo basado en bolas y strikes.

### 5.1. Bolas

Una bola se registra cuando el lanzamiento se encuentra fuera de la zona de strike y el bateador decide no hacer swing.

Al acumular cuatro bolas, el bateador obtiene una base por bolas o boleto.

En esta situación, los corredores avanzan únicamente cuando están obligados a hacerlo por la ocupación de las bases.

Si las bases están llenas, el bateador recibe la primera base y se anota una carrera.

### 5.2. Strikes

Un strike se registra cuando:

- El bateador no hace swing ante un lanzamiento dentro de la zona de strike.
- El bateador realiza un swing que falla completamente.

Al acumular tres strikes, el bateador queda eliminado mediante un ponche.

### 5.3. Foul

Un foul se produce cuando el bateador consigue contacto con la pelota, pero el resultado corresponde a una pelota fuera del terreno válido.

El foul incrementa el conteo de strikes, pero nunca provoca el tercer strike.

Por tanto, cuando el bateador ya tiene dos strikes, puede seguir conectando fouls sin quedar eliminado por esa acción.

## 6. Resultados del bateo

Cuando el bateador realiza un swing, el resultado puede ser:

- Strike: no consigue hacer contacto.
- Foul: consigue contacto, pero la pelota sale del terreno válido.
- Out: consigue contacto, pero no obtiene un hit.
- Sencillo: consigue llegar a primera base.
- Doble: consigue llegar a segunda base.
- Triple: consigue llegar a tercera base.
- Home Run: conecta un cuadrangular y anota una carrera, además de las correspondientes a los corredores que estuvieran en circulación.

El resultado depende de la zona del lanzamiento, la decisión del bateador, sus atributos, los atributos del pitcher, las habilidades activas y el factor pseudoaleatorio.

## 7. Avance de corredores

El videojuego representa la ocupación de las tres bases mediante valores booleanos.

Cada posición indica si existe un corredor en primera, segunda o tercera base.

Las reglas de avance implementadas son las siguientes:

| Resultado | Consecuencia |
|---|---|
| Sencillo | El bateador llega a primera; los corredores avanzan una base y el corredor de tercera anota. |
| Doble | El bateador llega a segunda; los corredores de segunda y tercera anotan y el corredor de primera avanza a tercera. |
| Triple | El bateador llega a tercera y todos los corredores anteriores anotan. |
| Home Run | El bateador y todos los corredores anotan. |
| Boleto | El bateador recibe primera base y avanzan los corredores que estén obligados. |
| Out | Se registra un out. |

## 8. Condiciones de victoria

El partido tiene una duración mínima de nueve innings.

Al finalizar la novena entrada se aplican las siguientes condiciones:

- Si el equipo local tiene ventaja al terminar la alta del noveno inning, el partido concluye sin jugar la baja.
- Si el equipo local toma ventaja durante la baja del noveno inning o de una entrada posterior, obtiene la victoria inmediatamente.
- Si el equipo visitante conserva la ventaja al terminar la baja, gana el partido.
- Si ambos equipos mantienen el empate, el encuentro continúa mediante entradas adicionales.

El partido finaliza cuando se determina un ganador.

## 9. Sistema de local y visitante

La condición de local o visitante afecta directamente al orden de bateo.

El visitante batea durante las altas de los innings, mientras que el local lo hace durante las bajas.

La selección de esta condición corresponde al usuario antes de comenzar el encuentro.

## 10. Limitaciones y alcance de las reglas

La versión actual de Baseball Manager implementa una adaptación del béisbol tradicional.

Entre sus características se encuentran:

- Lineups de nueve bateadores.
- Un pitcher por equipo.
- Sistema de tres outs por mitad del inning.
- Conteo de bolas y strikes.
- Hits de diferentes tipos.
- Avance de corredores.
- Bases por bolas.
- Entradas adicionales en caso de empate.
- Habilidades especiales.

No se implementan acciones independientes de robo de bases ni sustituciones de jugadores durante el encuentro.

## 11. Conclusión

Las reglas de Baseball Manager buscan conservar los elementos fundamentales del béisbol y adaptarlos a un sistema de simulación por turnos.

La combinación de decisiones estratégicas, atributos individuales y resultados pseudoaleatorios permite desarrollar partidos diferentes, en los que el usuario debe interpretar las situaciones y elegir sus acciones.
