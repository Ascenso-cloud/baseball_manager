
module CPU where

import Tipos
import Aleatorio
import Lanzamiento (limitar, fueraDeZona, zonasDeLectura)


-- ==========================================
-- FUNCIONES AUXILIARES
-- ==========================================

-- Todas las zonas de lanzamiento disponibles.
zonasDisponibles :: [Zona]
zonasDisponibles =
    [FueraArriba, Alta, Media, Baja, FueraAbajo]

-- Todos los tipos de lanzamiento disponibles.
lanzamientosDisponibles :: [Lanzamiento]
lanzamientosDisponibles =
    [Recta, Curva, Slider]

-- Todas las zonas de swing disponibles.
swingsDisponibles :: [ZonaSwing]
swingsDisponibles =
    [SwingAlto, SwingMedio, SwingBajo]


-- ==========================================
-- ANALISIS DE FRECUENCIAS
-- ==========================================

-- Calcula la frecuencia de un elemento
-- dentro de una lista.
frecuencia :: Eq a => a -> [a] -> Double
frecuencia _ [] = 0
frecuencia elemento lista =
    fromIntegral (length (filter (== elemento) lista))
    / fromIntegral (length lista)

-- Obtiene las ultimas diez decisiones.
ultimasDecisiones :: [a] -> [a]
ultimasDecisiones = take 10

-- Determina si la CPU puede analizar patrones.
puedeAnalizar :: Dificultad -> [a] -> Bool
puedeAnalizar nivel decisiones =
    nivel == Dificil
    && length (ultimasDecisiones decisiones) >= 5


-- ==========================================
-- SELECCION ALEATORIA POR PESOS
-- ==========================================

-- Cada elemento tiene un peso asociado.
-- Los elementos con mayor peso tienen
-- mayor probabilidad de ser seleccionados.
elegirPorPeso :: [(a, Double)] -> Int -> (Maybe a, Int)
elegirPorPeso opciones semillaInicial =
    let opcionesValidas =
            filter (\(_, peso) -> peso > 0) opciones

        pesoTotal =
            sum (map snd opcionesValidas)

        (numero, nuevaSemilla) =
            siguiente semillaInicial

        objetivo =
            numero * pesoTotal

    in
        if pesoTotal <= 0
            then (Nothing, semillaInicial)
            else
                (seleccionar objetivo opcionesValidas,
                 nuevaSemilla)

    where
        seleccionar _ [] = Nothing

        seleccionar valor ((elemento, peso):resto)
            | valor < peso = Just elemento
            | otherwise =
                seleccionar (valor - peso) resto


-- ==========================================
-- ANALISIS DE LA SITUACION DEL PARTIDO
-- ==========================================

-- Comprueba si hay corredores en bases.
hayCorredores :: EstadoJuego -> Bool
hayCorredores estado =
    let (primera, segunda, tercera) = bases estado
    in primera || segunda || tercera

-- Comprueba si hay corredores en posicion
-- anotadora.
hayPosicionAnotadora :: EstadoJuego -> Bool
hayPosicionAnotadora estado =
    let (_, segunda, tercera) = bases estado
    in segunda || tercera

-- Comprueba si las bases estan llenas.
basesLlenas :: EstadoJuego -> Bool
basesLlenas estado =
    bases estado == (True, True, True)

-- Diferencia de carreras a favor de la CPU.
ventajaCPU :: EstadoJuego -> Int
ventajaCPU estado =
    let (carrerasHumano, carrerasCPU) = marcador estado
    in carrerasCPU - carrerasHumano

-- Determina si el partido se encuentra
-- en una situacion de alta presion.
situacionCritica :: EstadoJuego -> Bool
situacionCritica estado =
    inning estado >= 7
    && abs (ventajaCPU estado) <= 2


-- ==========================================
-- CPU COMO PITCHER
-- SELECCION DEL TIPO DE LANZAMIENTO
-- ==========================================

-- Peso inicial de cada tipo de lanzamiento.
pesoLanzamientoBase :: Lanzamiento -> Double
pesoLanzamientoBase Recta  = 40
pesoLanzamientoBase Curva  = 30
pesoLanzamientoBase Slider = 30

-- Ajuste segun los atributos del bateador.
ajusteLanzamientoBateador :: Bateador
                          -> Lanzamiento
                          -> Double

ajusteLanzamientoBateador bateador lanzamiento =
    case lanzamiento of

        Recta ->
            if contacto bateador < 60
                then 20
                else 0

        Curva ->
            (if poder bateador >= 80
                then 15
                else 0)
            +
            (if ojo bateador < 60
                then 20
                else 0)

        Slider ->
            (if ojo bateador < 70
                then 15
                else 0)
            +
            (if poder bateador >= 85
                then 10
                else 0)

-- Ajuste segun las fortalezas del pitcher.
ajusteLanzamientoPitcher :: Pitcher
                         -> Lanzamiento
                         -> Double

ajusteLanzamientoPitcher lanzador lanzamiento =
    case lanzamiento of

        Recta ->
            if velocidadLanzamiento lanzador
                >= calidadLanzamiento lanzador
                then 15
                else 0

        Curva ->
            if calidadLanzamiento lanzador >= 85
                then 15
                else 0

        Slider ->
            if calidadLanzamiento lanzador >= 80
                then 10
                else 0

-- Ajuste segun el conteo.
ajusteLanzamientoConteo :: EstadoJuego
                       -> Lanzamiento
                       -> Double

ajusteLanzamientoConteo estado lanzamiento
    | bolas estado == 3 =
        case lanzamiento of
            Recta  -> 15
            Curva  -> -10
            Slider -> 0

    | strikes estado == 2 =
        case lanzamiento of
            Recta  -> 5
            Curva  -> 10
            Slider -> 15

    | otherwise = 0

-- Calcula el peso definitivo.
pesoLanzamientoCPU :: EstadoJuego
                   -> Bateador
                   -> Pitcher
                   -> Lanzamiento
                   -> Double

pesoLanzamientoCPU estado bateador lanzador lanzamiento =
    let pesoBase =
            pesoLanzamientoBase lanzamiento

        ajusteConteo =
            ajusteLanzamientoConteo estado lanzamiento

        ajusteAvanzado =
            if dificultad estado == Facil
                then 0
                else
                    ajusteLanzamientoBateador
                        bateador lanzamiento
                    +
                    ajusteLanzamientoPitcher
                        lanzador lanzamiento

    in max 1
        (pesoBase + ajusteConteo + ajusteAvanzado)

-- Selecciona el tipo de lanzamiento de la CPU.
elegirLanzamientoCPU :: EstadoJuego
                     -> Bateador
                     -> Pitcher
                     -> Int
                     -> (Lanzamiento, Int)

elegirLanzamientoCPU estado bateador lanzador semillaInicial =
    let opciones =
            map
                (\l ->
                    (l, pesoLanzamientoCPU
                        estado bateador lanzador l))
                lanzamientosDisponibles

        (resultado, nuevaSemilla) =
            elegirPorPeso opciones semillaInicial

    in
        case resultado of
            Just lanzamiento ->
                (lanzamiento, nuevaSemilla)

            Nothing ->
                (Recta, nuevaSemilla)


-- ==========================================
-- CPU COMO PITCHER
-- SELECCION DE LA ZONA
-- ==========================================

-- Peso inicial de las zonas.
pesoZonaBase :: Zona -> Double
pesoZonaBase FueraArriba = 15
pesoZonaBase Alta       = 25
pesoZonaBase Media      = 20
pesoZonaBase Baja       = 25
pesoZonaBase FueraAbajo = 15

-- Ajusta la zona segun las bolas y strikes.
ajusteZonaConteo :: EstadoJuego -> Zona -> Double
ajusteZonaConteo estado zona

    | bolas estado == 3 =
        if fueraDeZona zona
            then -25
            else 25

    | strikes estado == 2 =
        if fueraDeZona zona
            then 15
            else 0

    | bolas estado == 2 =
        if fueraDeZona zona
            then -5
            else 10

    | otherwise = 0

-- Ajusta la zona segun las circunstancias
-- del partido.
ajusteZonaSituacion :: EstadoJuego
                   -> Bateador
                   -> Zona
                   -> Double

ajusteZonaSituacion estado bateador zona =
    let ajusteBases =
            if basesLlenas estado
                then
                    if fueraDeZona zona
                        then -12
                        else 12
                else 0

        ajustePoder =
            if poder bateador >= 85 && zona == Media
                then -12
                else 0

        ajustePresion =
            if situacionCritica estado
                && hayPosicionAnotadora estado
                && zona == Media
                then -10
                else 0

        ajusteOuts =
            if outs estado == 2
                && strikes estado == 2
                && fueraDeZona zona
                then 8
                else 0

    in ajusteBases
        + ajustePoder
        + ajustePresion
        + ajusteOuts


-- ==========================================
-- ADAPTACION DEFENSIVA DE LA CPU DIFICIL
-- ==========================================

-- Analiza las decisiones recientes del
-- bateador humano.
ajusteZonaPatrones :: EstadoJuego -> Zona -> Double
ajusteZonaPatrones estado zona =
    let decisiones =
            ultimasDecisiones
                (filter (/= UsarHabilidad)
                    (historialSwingsHumano estado))

        frecuenciaAlta =
            frecuencia (Swing SwingAlto) decisiones

        frecuenciaMedia =
            frecuencia (Swing SwingMedio) decisiones

        frecuenciaBaja =
            frecuencia (Swing SwingBajo) decisiones

        frecuenciaNoSwing =
            frecuencia NoSwing decisiones

        agresividad =
            1 - frecuenciaNoSwing

        ajusteAltura =
            case zona of
                FueraArriba ->
                    25 * frecuenciaBaja

                Alta ->
                    25 * frecuenciaBaja

                Media ->
                    -15 * frecuenciaMedia

                Baja ->
                    25 * frecuenciaAlta

                FueraAbajo ->
                    25 * frecuenciaAlta

        ajusteAgresividad =
            if fueraDeZona zona
                then
                    if agresividad >= 0.75
                        then 20
                        else -10
                else
                    if frecuenciaNoSwing >= 0.50
                        then 15
                        else 0

    in
        if puedeAnalizar
            (dificultad estado) decisiones
            && bolas estado < 3

            then ajusteAltura + ajusteAgresividad

            else 0


-- ==========================================
-- SELECCION FINAL DE LA ZONA
-- ==========================================

pesoZonaCPU :: EstadoJuego
            -> Bateador
            -> Zona
            -> Double

pesoZonaCPU estado bateador zona =
    let pesoBase =
            pesoZonaBase zona

        ajusteConteo =
            ajusteZonaConteo estado zona

        ajusteSituacion =
            if dificultad estado == Facil
                then 0
                else ajusteZonaSituacion
                    estado bateador zona

        ajustePatrones =
            ajusteZonaPatrones estado zona

        pesoFinal =
            pesoBase
            + ajusteConteo
            + ajusteSituacion
            + ajustePatrones

    in
        if bolas estado == 3 && fueraDeZona zona
            then 0
            else max 1 pesoFinal

-- Selecciona la zona del lanzamiento.
elegirZonaCPU :: EstadoJuego
               -> Bateador
               -> Int
               -> (Zona, Int)

elegirZonaCPU estado bateador semillaInicial =
    let opciones =
            map
                (\zona ->
                    (zona, pesoZonaCPU estado bateador zona))
                zonasDisponibles

        (resultado, nuevaSemilla) =
            elegirPorPeso opciones semillaInicial

    in
        case resultado of
            Just zona ->
                (zona, nuevaSemilla)

            Nothing ->
                (Media, nuevaSemilla)

-- Selecciona el lanzamiento y la zona.
lanzarCPU :: EstadoJuego
          -> Bateador
          -> Pitcher
          -> Int
          -> ((Lanzamiento, Zona), Int)

lanzarCPU estado bateador lanzador semillaInicial =
    let (lanzamiento, semilla1) =
            elegirLanzamientoCPU
                estado bateador lanzador semillaInicial

        (zona, semilla2) =
            elegirZonaCPU
                estado bateador semilla1

    in ((lanzamiento, zona), semilla2)


-- ==========================================
-- CPU COMO BATEADOR
-- INTERPRETACION DE PISTAS
-- ==========================================

-- Peso de cada swing segun la pista recibida.
pesoSwingLectura :: LecturaLanzamiento
                 -> ZonaSwing
                 -> Double

pesoSwingLectura lectura swing =
    case lectura of

        BastanteAlta ->
            case swing of
                SwingAlto  -> 80
                SwingMedio -> 15
                SwingBajo  -> 5

        LigeramenteAlta ->
            case swing of
                SwingAlto  -> 55
                SwingMedio -> 40
                SwingBajo  -> 5

        Centrada ->
            case swing of
                SwingAlto  -> 20
                SwingMedio -> 60
                SwingBajo  -> 20

        LigeramenteBaja ->
            case swing of
                SwingAlto  -> 5
                SwingMedio -> 40
                SwingBajo  -> 55

        BastanteBaja ->
            case swing of
                SwingAlto  -> 5
                SwingMedio -> 15
                SwingBajo  -> 80

-- Convierte una zona de swing en una
-- zona de lanzamiento equivalente.
zonaDelSwing :: ZonaSwing -> Zona
zonaDelSwing SwingAlto  = Alta
zonaDelSwing SwingMedio = Media
zonaDelSwing SwingBajo  = Baja


-- ==========================================
-- ADAPTACION OFENSIVA DE LA CPU DIFICIL
-- ==========================================

-- Analiza las zonas utilizadas anteriormente
-- por el pitcher humano.
ajusteSwingPatrones :: EstadoJuego
                    -> LecturaLanzamiento
                    -> ZonaSwing
                    -> Double

ajusteSwingPatrones estado lectura swing =
    let zonasAnteriores =
            ultimasDecisiones
                (historialZonasHumano estado)

        zona =
            zonaDelSwing swing

        tendencia =
            frecuencia zona zonasAnteriores

        compatible =
            zona `elem` zonasDeLectura lectura

    in
        if puedeAnalizar
            (dificultad estado) zonasAnteriores

            then
                if compatible
                    then tendencia * 35
                    else tendencia * 10

            else 0

-- Calcula el peso definitivo de un swing.
pesoSwingCPU :: EstadoJuego
             -> LecturaLanzamiento
             -> ZonaSwing
             -> Double

pesoSwingCPU estado lectura swing =
    let pesoBase =
            pesoSwingLectura lectura swing

        ajustePatrones =
            ajusteSwingPatrones estado lectura swing

    in
        case dificultad estado of

            Facil ->
                pesoBase * 0.55 + 15

            Normal ->
                pesoBase

            Dificil ->
                pesoBase + ajustePatrones


-- ==========================================
-- DECISION DE HACER SWING
-- ==========================================

-- Agresividad inicial segun la pista.
agresividadLectura :: LecturaLanzamiento -> Double
agresividadLectura BastanteAlta    = 0.40
agresividadLectura LigeramenteAlta = 0.75
agresividadLectura Centrada        = 0.85
agresividadLectura LigeramenteBaja = 0.75
agresividadLectura BastanteBaja    = 0.40

-- Determina si la pista es extrema.
lecturaExtrema :: LecturaLanzamiento -> Bool
lecturaExtrema BastanteAlta = True
lecturaExtrema BastanteBaja = True
lecturaExtrema _           = False

-- Ajusta la agresividad segun el conteo.
ajusteAgresividadConteo :: EstadoJuego -> Double
ajusteAgresividadConteo estado
    | strikes estado == 2 = 0.22
    | bolas estado == 3   = -0.28
    | bolas estado == 2   = -0.10
    | otherwise           = 0

-- Ajusta la agresividad segun los atributos
-- de los jugadores.
ajusteAgresividadAtributos :: Bateador
                           -> Pitcher
                           -> LecturaLanzamiento
                           -> Double

ajusteAgresividadAtributos bateador lanzador lectura =
    let ajusteContacto =
            (fromIntegral (contacto bateador) - 75)
            * 0.002

        ajusteCalidad =
            (75 - fromIntegral
                (calidadLanzamiento lanzador))
            * 0.001

        ajusteOjo =
            if lecturaExtrema lectura
                then
                    -(fromIntegral (ojo bateador) * 0.001)
                else 0

    in ajusteContacto + ajusteCalidad + ajusteOjo

-- Ajusta la agresividad segun el partido.
ajusteAgresividadSituacion :: EstadoJuego
                          -> LecturaLanzamiento
                          -> Double

ajusteAgresividadSituacion estado lectura =
    let ajusteCorredores =
            if hayPosicionAnotadora estado
                && not (lecturaExtrema lectura)
                then 0.08
                else 0

        ajusteMarcador =
            if situacionCritica estado
                && ventajaCPU estado < 0
                && not (lecturaExtrema lectura)
                then 0.08
                else 0

        ajusteOuts =
            if outs estado == 2
                && hayCorredores estado
                && not (lecturaExtrema lectura)
                then 0.04
                else 0

    in ajusteCorredores
        + ajusteMarcador
        + ajusteOuts


-- ==========================================
-- ANALISIS DE LOS LANZAMIENTOS HUMANOS
-- ==========================================

-- Ajusta la agresividad de la CPU dificil
-- segun los lanzamientos anteriores.
ajusteAgresividadPatrones :: EstadoJuego
                          -> LecturaLanzamiento
                          -> Double

ajusteAgresividadPatrones estado lectura =
    let zonasAnteriores =
            ultimasDecisiones
                (historialZonasHumano estado)

        lanzamientosAnteriores =
            ultimasDecisiones
                (historialLanzamientosHumano estado)

        frecuenciaFuera =
            frecuencia FueraArriba zonasAnteriores
            +
            frecuencia FueraAbajo zonasAnteriores

        frecuenciaCurva =
            frecuencia Curva lanzamientosAnteriores

        frecuenciaSlider =
            frecuencia Slider lanzamientosAnteriores

        frecuenciaRompientes =
            frecuenciaCurva + frecuenciaSlider

        ajusteZona =
            if puedeAnalizar
                (dificultad estado) zonasAnteriores

                then
                    if lecturaExtrema lectura
                        then
                            if frecuenciaFuera >= 0.40
                                then -0.15
                                else 0
                        else
                            if frecuenciaFuera <= 0.15
                                then 0.08
                                else 0

                else 0

        ajusteTipo =
            if puedeAnalizar
                (dificultad estado) lanzamientosAnteriores
                && frecuenciaRompientes >= 0.65
                && lecturaExtrema lectura

                then -0.08

                else 0

    in ajusteZona + ajusteTipo

-- Probabilidad final de que la CPU haga swing.
probabilidadSwingCPU :: EstadoJuego
                     -> Bateador
                     -> Pitcher
                     -> LecturaLanzamiento
                     -> Double

probabilidadSwingCPU estado bateador lanzador lectura =
    let agresividadBase =
            agresividadLectura lectura

        ajusteConteo =
            ajusteAgresividadConteo estado

        ajusteAvanzado =
            if dificultad estado == Facil
                then 0
                else
                    ajusteAgresividadAtributos
                        bateador lanzador lectura
                    +
                    ajusteAgresividadSituacion
                        estado lectura

        ajustePatrones =
            ajusteAgresividadPatrones estado lectura

        probabilidad =
            agresividadBase
            + ajusteConteo
            + ajusteAvanzado
            + ajustePatrones

    in limitar 0.05 0.98 probabilidad


-- ==========================================
-- DECISION FINAL DEL BATEADOR CPU
-- ==========================================

-- Ajuste por el tipo de lanzamiento conocido por el bateador.
-- Los lanzamientos rompientes generan mas cautela en pistas extremas.
ajusteAgresividadTipo :: EstadoJuego
                      -> Bateador
                      -> Lanzamiento
                      -> LecturaLanzamiento
                      -> Double
ajusteAgresividadTipo estado bateador lanzamiento lectura
    | dificultad estado == Facil = 0
    | otherwise =
        case lanzamiento of
            Recta -> if lecturaExtrema lectura then 0 else 0.03
            Curva -> if lecturaExtrema lectura then -0.06 * factorOjo else -0.02
            Slider -> if lecturaExtrema lectura then -0.04 * factorOjo else -0.01
    where
        factorOjo = 1 - fromIntegral (ojo bateador) / 200

-- La lectura exacta solo se entrega mediante Prediccion Absoluta.
decidirBateoCPU :: EstadoJuego
                -> Bateador
                -> Pitcher
                -> InformacionLanzamiento
                -> Int
                -> (DecisionBateador, Int)

decidirBateoCPU estado bateador lanzador informacion semillaInicial =
    case informacion of
        LecturaExacta _ zona ->
            (decisionExacta zona, semillaInicial)

        LecturaNormal lanzamiento lectura ->
            let (numero, semilla1) = siguiente semillaInicial

                probabilidad = limitar 0.05 0.98
                    (probabilidadSwingCPU estado bateador lanzador lectura
                    + ajusteAgresividadTipo estado bateador lanzamiento lectura)

                opciones = map
                    (\swing -> (swing, pesoSwingCPU estado lectura swing))
                    swingsDisponibles

            in if numero >= probabilidad
                then (NoSwing, semilla1)
                else
                    let (resultado, semilla2) =
                            elegirPorPeso opciones semilla1
                    in case resultado of
                        Just swing -> (Swing swing, semilla2)
                        Nothing -> (Swing SwingMedio, semilla2)

    where
        decisionExacta FueraArriba = NoSwing
        decisionExacta Alta = Swing SwingAlto
        decisionExacta Media = Swing SwingMedio
        decisionExacta Baja = Swing SwingBajo
        decisionExacta FueraAbajo = NoSwing


-- ==========================================
-- HABILIDADES DEL BATEADOR CPU
-- ==========================================

-- Determina la probabilidad de activar
-- una habilidad ofensiva.
probabilidadHabilidadBateador :: EstadoJuego
                               -> Bateador
                               -> LecturaLanzamiento
                               -> Double

probabilidadHabilidadBateador estado bateador lectura
    | habilidadBateadorUsadaCPU estado = 0

    | otherwise =
        case habilidadBateador bateador of

            Nothing -> 0

            Just habilidad ->
                case dificultad estado of

                    Facil -> 0.12

                    Normal ->
                        probabilidadEstrategica habilidad

                    Dificil ->
                        limitar 0 0.95
                            (probabilidadEstrategica habilidad
                                + bonoCritico)

    where
        bonoCritico =
            if situacionCritica estado
                then 0.20
                else 0.05

        probabilidadEstrategica FuerzaSobrehumana
            | hayPosicionAnotadora estado = 0.80
            | hayCorredores estado = 0.60
            | not (lecturaExtrema lectura) = 0.30
            | otherwise = 0.10

        probabilidadEstrategica PrediccionAbsoluta
            | strikes estado == 2 = 0.85
            | lecturaExtrema lectura = 0.70
            | situacionCritica estado = 0.60
            | otherwise = 0.15

        probabilidadEstrategica ContactoCelestial
            | hayPosicionAnotadora estado = 0.85
            | strikes estado == 2 = 0.55
            | not (lecturaExtrema lectura) = 0.35
            | otherwise = 0.10

-- Decide si se activa la habilidad ofensiva.
usarHabilidadBateadorCPU :: EstadoJuego
                        -> Bateador
                        -> LecturaLanzamiento
                        -> Int
                        -> (Bool, Int)

usarHabilidadBateadorCPU estado bateador lectura semillaInicial =
    let probabilidad =
            probabilidadHabilidadBateador
                estado bateador lectura

        (numero, nuevaSemilla) =
            siguiente semillaInicial

    in
        if probabilidad <= 0

            then (False, semillaInicial)

            else
                (numero < probabilidad, nuevaSemilla)


-- ==========================================
-- HABILIDADES DEL PITCHER CPU
-- ==========================================

-- Determina la probabilidad de activar
-- una habilidad defensiva.
probabilidadHabilidadPitcher :: EstadoJuego
                              -> Pitcher
                              -> Double

probabilidadHabilidadPitcher estado lanzador
    | habilidadPitcherUsadaCPU estado = 0

    | otherwise =
        case habilidadPitcher lanzador of

            Nothing -> 0

            Just habilidad ->
                case dificultad estado of

                    Facil ->
                        case habilidad of

                            MordidaDeAcero ->
                                0.10

                            CuentaCero ->
                                if bolas estado >= 2
                                    then 0.15
                                    else 0

                    Normal ->
                        probabilidadEstrategica habilidad

                    Dificil ->
                        let base =
                                probabilidadEstrategica
                                    habilidad

                            bono =
                                if situacionCritica estado
                                    then 0.15
                                    else 0.05

                        in
                            if base == 0
                                then 0
                                else limitar 0 0.95
                                    (base + bono)

    where
        probabilidadEstrategica MordidaDeAcero
            | strikes estado == 2 = 0.85
            | hayPosicionAnotadora estado = 0.40
            | otherwise = 0.10

        probabilidadEstrategica CuentaCero
            | bolas estado == 3 && strikes estado == 2 = 0.95
            | bolas estado == 3 = 0.90
            | bolas estado == 2 && strikes estado == 2 = 0.45
            | bolas estado == 2 = 0.30
            | otherwise = 0

-- Decide si se activa la habilidad defensiva.
usarHabilidadPitcherCPU :: EstadoJuego
                       -> Pitcher
                       -> Int
                       -> (Bool, Int)

usarHabilidadPitcherCPU estado lanzador semillaInicial =
    let probabilidad =
            probabilidadHabilidadPitcher estado lanzador

        (numero, nuevaSemilla) =
            siguiente semillaInicial

    in
        if probabilidad <= 0

            then (False, semillaInicial)

            else
                (numero < probabilidad, nuevaSemilla)
