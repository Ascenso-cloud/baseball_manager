
# Mecánicas del videojuego

## 1. Introducción

Baseball Manager implementa un sistema de simulación de béisbol basado en decisiones por turnos y resolución pseudoaleatoria.

Cada lanzamiento constituye una situación independiente en la que intervienen los atributos del bateador y del pitcher, el tipo de lanzamiento, la zona seleccionada, la decisión del bateador y las habilidades especiales que se encuentren activas.

El objetivo del sistema es conseguir que las decisiones del usuario tengan una influencia significativa en los resultados, sin eliminar el componente de incertidumbre propio del béisbol.

## 2. Sistema de lanzamientos

El pitcher puede seleccionar entre tres tipos de lanzamiento:

| Lanzamiento | Modificador de velocidad | Modificador de calidad |
|---|---:|---:|
| Recta | +10 | -5 |
| Curva | -15 | +15 |
| Slider | -5 | +8 |

Los modificadores se aplican a los atributos originales del pitcher y los resultados se limitan al intervalo comprendido entre 0 y 100.

### 2.1. Zonas del pitcher

El pitcher dispone de cinco zonas para seleccionar la ubicación del lanzamiento:

1. Fuera arriba.
2. Alta.
3. Media.
4. Baja.
5. Fuera abajo.

Las zonas Fuera arriba y Fuera abajo se consideran exteriores a la zona de strike.

### 2.2. Zonas de swing

El bateador dispone de tres zonas para decidir dónde realizar el swing:

- Swing alto.
- Swing medio.
- Swing bajo.

La distancia entre la zona real del lanzamiento y la zona seleccionada para el swing determina las posibilidades de conseguir contacto.

## 3. Sistema de pistas

Una de las principales mecánicas de Baseball Manager es el sistema de pistas aproximadas.

Antes de decidir si realiza un swing, el bateador conoce el tipo de lanzamiento y recibe una indicación sobre su posible ubicación.

Sin embargo, esta información no revela directamente la zona real.

Las cinco lecturas disponibles son:

| Lectura | Zonas que puede representar |
|---|---|
| Bastante alta | Fuera arriba o alta |
| Ligeramente alta | Alta o media |
| Centrada | Alta, media o baja |
| Ligeramente baja | Media o baja |
| Bastante baja | Baja o fuera abajo |

La lectura constituye una aproximación que puede presentar diferentes grados de desviación respecto a la ubicación real.

### 3.1. Influencia del ojo del bateador

El atributo Ojo determina la fiabilidad de las pistas.

Un bateador con un valor elevado de ojo tiene mayores posibilidades de recibir lecturas que contengan la zona real del lanzamiento.

Por el contrario, un bateador con un ojo reducido presenta una mayor incertidumbre al interpretar las pistas.

La fiabilidad también depende del tipo de lanzamiento:

| Lanzamiento | Probabilidad de lectura fiable |
|---|---|
| Recta | 0.45 + Ojo × 0.0053 |
| Slider | 0.35 + Ojo × 0.006 |
| Curva | 0.25 + Ojo × 0.0065 |

Los valores se limitan al intervalo [0, 1].

El sistema también contempla la posibilidad de que la lectura presente una desviación de dos zonas, cuya probabilidad depende del ojo y del tipo de lanzamiento.

De esta manera, el bateador debe interpretar la información disponible y decidir si confía en ella.

## 4. Decisiones del bateador

Una vez recibida la pista, el bateador puede elegir entre cuatro acciones principales:

- Swing alto.
- Swing medio.
- Swing bajo.
- No hacer swing.

La decisión determina cómo se resolverá el lanzamiento.

### 4.1. No hacer swing

Cuando el bateador decide no realizar un swing:

- Si el lanzamiento está fuera de la zona de strike, se registra una bola.
- Si el lanzamiento está dentro de la zona de strike, se registra un strike.

Esta mecánica permite que el usuario pueda esperar un lanzamiento favorable en lugar de intentar golpear todas las pelotas.

### 4.2. Distancia entre lanzamiento y swing

El sistema calcula la distancia entre la zona real del lanzamiento y la zona seleccionada por el bateador.

Se distinguen tres situaciones:

**Coincidencia exacta:**

El bateador selecciona exactamente la zona del lanzamiento.

Es la situación más favorable para conseguir contacto.

**Zona cercana:**

El bateador selecciona una zona adyacente a la ubicación real.

Existe una posibilidad de contacto, aunque las probabilidades de swing fallido y foul son mayores.

**Zona lejana:**

La distancia entre ambas zonas es de dos o más posiciones.

En este caso no existe posibilidad de contacto y el swing se considera fallido, registrándose un strike.

## 5. Resolución probabilística del swing

Cuando existe una coincidencia exacta o una zona cercana, el resultado se determina mediante diferentes etapas probabilísticas.

### 5.1. Probabilidad de swing fallido

La probabilidad inicial depende de la distancia entre el lanzamiento y el swing:

| Situación | Probabilidad base |
|---|---:|
| Coincidencia exacta | 10% |
| Zona cercana | 30% |
| Zona lejana | 100% |

Esta probabilidad se modifica mediante los atributos del bateador y la velocidad efectiva del lanzamiento.

La expresión utilizada para el ajuste es:

```text
Diferencia = (Velocidad efectiva - Contacto) × 0.0035
```

En los sliders que se encuentran a una zona de distancia se añade una penalización adicional de 0.08.

El resultado se limita al intervalo de 0.02 a 0.90 para las situaciones de contacto potencial.

### 5.2. Probabilidad de foul

Si el bateador consigue contacto, existe una posibilidad de que el resultado sea un foul.

La probabilidad inicial es:

| Situación | Probabilidad base |
|---|---:|
| Coincidencia exacta | 17% |
| Zona cercana | 36% |

El atributo Contacto también modifica esta probabilidad.

Los resultados se limitan al intervalo de 0.05 a 0.70.

### 5.3. Probabilidad de hit

Si el bateador consigue contacto y no produce un foul, se calcula la probabilidad de obtener un hit.

La probabilidad inicial depende de la precisión del swing:

| Situación | Probabilidad base |
|---|---:|
| Coincidencia exacta | 53% |
| Zona cercana | 44% |

Posteriormente se aplican los siguientes modificadores:

- Contacto: modifica la probabilidad en función de la diferencia respecto a 75.
- Poder: incrementa la posibilidad de conseguir un hit.
- Calidad del pitcher: modifica la probabilidad según la calidad efectiva del lanzamiento.

La fórmula general es:

```text
Probabilidad de hit =
    Base
    + (Contacto - 75) × 0.004
    + (Poder - 75) × 0.001
    + (75 - Calidad efectiva) × 0.005
```

El resultado se limita al intervalo de 0.03 a 0.85.

Si no se consigue un hit después de superar las etapas anteriores, se registra un out.

## 6. Determinación del tipo de hit

Cuando el bateador consigue un hit, el sistema determina si el resultado es:

- Sencillo.
- Doble.
- Triple.
- Home Run.

La distribución depende principalmente de:

- El poder del bateador.
- La calidad efectiva del pitcher.
- La distancia entre la zona del lanzamiento y la zona del swing.

Los swings exactos reciben un tratamiento más favorable que los swings realizados en zonas cercanas.

El sistema calcula probabilidades independientes para los extrabases y determina el resultado mediante un número pseudoaleatorio.

## 7. Sistema de habilidades especiales

Baseball Manager incorpora cinco habilidades especiales distribuidas entre los jugadores estrella de los equipos.

### 7.1. Fuerza Sobrehumana — Bruno

Equipo: Los Inhumanos.

Esta habilidad incrementa en 15 puntos porcentuales la probabilidad de conseguir un hit después de haber establecido contacto válido.

Además, cuando se consigue un hit con la habilidad activa, se utiliza la siguiente distribución:

| Resultado | Probabilidad |
|---|---:|
| Home Run | 60% |
| Doble | 30% |
| Triple | 10% |

La habilidad no modifica la probabilidad de conseguir contacto.

Su duración comprende todo el turno al bate de Bruno, incluso si decide no hacer swing en alguno de los lanzamientos.

Solo puede utilizarse una vez durante cada turno al bate y vuelve a estar disponible cuando finaliza dicho turno.

### 7.2. Predicción Absoluta — Neo

Equipo: Los Codificadores.

Esta habilidad permite conocer la zona exacta del lanzamiento actual.

Normalmente, el bateador recibe una pista aproximada, pero al activar Predicción Absoluta obtiene información precisa sobre la ubicación real.

La habilidad elimina la incertidumbre de la pista correspondiente al lanzamiento actual.

Su efecto dura un lanzamiento.

### 7.3. Contacto Celestial — Mateo

Equipo: Estrellas.

Esta habilidad recompensa la precisión del bateador.

Cuando Mateo realiza un swing exactamente en la zona del lanzamiento, se aplica una distribución especial:

| Resultado | Probabilidad |
|---|---:|
| Hit | 90% |
| Foul | 5% |
| Out | 5% |

La habilidad solamente puede aplicar su efecto cuando la distancia entre el swing y el lanzamiento es cero.

Su duración comprende un lanzamiento.

### 7.4. Mordida de Acero — Yordan

Equipo: Los Cocodrilos.

Esta habilidad representa la capacidad defensiva excepcional de Yordan.

Cuando se activa, produce dos modificaciones:

- Incrementa en 45 puntos porcentuales la probabilidad de swing fallido.
- Reduce a la mitad la probabilidad de hit después de un contacto válido.

La habilidad permanece activa durante el siguiente lanzamiento y posteriormente se desactiva.

### 7.5. Cuenta Cero — Elias

Equipo: Los Peregrinos.

Esta habilidad modifica inmediatamente el conteo del bateador contrario.

Al activarse:

- Todas las bolas acumuladas pasan a cero.
- Los strikes permanecen sin cambios.
- Los outs y los corredores no se modifican.
- El marcador permanece intacto.

Se trata de una habilidad de efecto inmediato, por lo que no necesita permanecer activa durante el siguiente lanzamiento.

## 8. Enfrentamiento entre habilidades

El sistema contempla una interacción especial entre Contacto Celestial y Mordida de Acero.

Cuando ambas habilidades se encuentran activas y Mateo acierta exactamente la zona del lanzamiento, se aplica una distribución especial:

| Resultado | Probabilidad |
|---|---:|
| Hit | 45% |
| Strike | 40% |
| Foul | 5% |
| Out | 10% |

Esta interacción evita que Contacto Celestial garantice prácticamente el éxito cuando se enfrenta a la principal habilidad defensiva del videojuego.

## 9. Gestión de las habilidades

Las habilidades poseen diferentes duraciones y condiciones de disponibilidad.

| Habilidad | Duración | Recuperación |
|---|---|---|
| Fuerza Sobrehumana | Todo el turno al bate | Siguiente turno al bate |
| Predicción Absoluta | Un lanzamiento | Siguiente turno al bate |
| Contacto Celestial | Un lanzamiento | Siguiente turno al bate |
| Mordida de Acero | Un lanzamiento | Siguiente inning defensivo |
| Cuenta Cero | Efecto inmediato | Siguiente inning defensivo |

El sistema controla por separado las habilidades utilizadas y las que permanecen activas.

Esto permite evitar activaciones repetidas durante el mismo período de disponibilidad.

## 10. Generación pseudoaleatoria

El videojuego utiliza un generador pseudoaleatorio implementado en el módulo Aleatorio.hs.

El generador recibe una semilla y produce un número pseudoaleatorio junto con una nueva semilla.

La utilización de este mecanismo permite incorporar incertidumbre a los resultados sin abandonar la organización funcional del programa.

La misma semilla y la misma secuencia de operaciones permiten reproducir los mismos resultados pseudoaleatorios.

La semilla inicial se obtiene mediante una operación de entrada y salida gestionada por la interfaz.

## 11. Conclusiones

Las mecánicas de Baseball Manager combinan decisiones estratégicas, atributos individuales y probabilidades para representar los enfrentamientos entre bateadores y pitchers.

El sistema de pistas evita que el usuario conozca directamente la ubicación de cada lanzamiento, mientras que el atributo Ojo introduce diferencias en la fiabilidad de la información disponible.

Las habilidades especiales complementan los atributos de los jugadores estrella y añaden nuevas posibilidades estratégicas.

En conjunto, estas mecánicas permiten construir un sistema de juego en el que cada lanzamiento representa una situación diferente y el resultado depende tanto de las decisiones tomadas como de los factores probabilísticos.
