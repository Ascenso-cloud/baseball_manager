
module Lanzamiento where

import Tipos
import Aleatorio
import Habilidades

-- ==========================================
-- FUNCIONES AUXILIARES
-- ==========================================

-- Limita un valor a un intervalo determinado.
limitar :: Double -> Double -> Double -> Double
limitar minimo maximo valor =
    max minimo (min maximo valor)

-- Determina si un lanzamiento esta fuera
-- de la zona de strike.
fueraDeZona :: Zona -> Bool
fueraDeZona FueraArriba = True
fueraDeZona FueraAbajo  = True
fueraDeZona _          = False

-- Calcula la distancia entre la zona real
-- del lanzamiento y la zona del swing.
distanciaZonas :: Zona -> ZonaSwing -> Int
distanciaZonas zona swing =
    abs (fromEnum zona - (fromEnum swing + 1))


-- ==========================================
-- MODIFICADORES DE LOS LANZAMIENTOS
-- ==========================================

-- Devuelve los modificadores de velocidad
-- y calidad correspondientes al lanzamiento.
modificadoresLanzamiento :: Lanzamiento -> (Int, Int)
modificadoresLanzamiento Recta  = (10, -5)
modificadoresLanzamiento Curva  = (-15, 15)
modificadoresLanzamiento Slider = (-5, 8)

-- Calcula la velocidad efectiva del lanzamiento.
velocidadEfectiva :: Pitcher -> Lanzamiento -> Double
velocidadEfectiva lanzador lanzamiento =
    let (modVelocidad, _) =
            modificadoresLanzamiento lanzamiento

        velocidad =
            velocidadLanzamiento lanzador + modVelocidad

    in limitar 0 100 (fromIntegral velocidad)

-- Calcula la calidad efectiva del lanzamiento.
calidadEfectiva :: Pitcher -> Lanzamiento -> Double
calidadEfectiva lanzador lanzamiento =
    let (_, modCalidad) =
            modificadoresLanzamiento lanzamiento

        calidad =
            calidadLanzamiento lanzador + modCalidad

    in limitar 0 100 (fromIntegral calidad)


-- ==========================================
-- SISTEMA DE PISTAS
-- ==========================================

-- Lista de todas las pistas posibles.
lecturasDisponibles :: [LecturaLanzamiento]
lecturasDisponibles =
    [ BastanteAlta
    , LigeramenteAlta
    , Centrada
    , LigeramenteBaja
    , BastanteBaja
    ]

-- Zonas comprendidas dentro de cada pista.
zonasDeLectura :: LecturaLanzamiento -> [Zona]
zonasDeLectura BastanteAlta =
    [FueraArriba, Alta]

zonasDeLectura LigeramenteAlta =
    [Alta, Media]

zonasDeLectura Centrada =
    [Alta, Media, Baja]

zonasDeLectura LigeramenteBaja =
    [Media, Baja]

zonasDeLectura BastanteBaja =
    [Baja, FueraAbajo]

-- Calcula la distancia minima entre la zona
-- real y las zonas comprendidas en la pista.
distanciaLectura :: Zona -> LecturaLanzamiento -> Int
distanciaLectura zona lectura =
    minimum
        (map
            (\z -> abs (fromEnum zona - fromEnum z))
            (zonasDeLectura lectura)
        )

-- Obtiene las pistas que tienen una distancia
-- determinada respecto a la zona real.
lecturasPorDistancia :: Zona -> Int -> [LecturaLanzamiento]
lecturasPorDistancia zona distancia =
    filter
        (\lectura -> distanciaLectura zona lectura == distancia)
        lecturasDisponibles


-- ==========================================
-- FIABILIDAD DE LAS PISTAS
-- ==========================================

-- Probabilidad de que la pista contenga
-- la zona real del lanzamiento.
probabilidadLecturaFiable :: Bateador -> Lanzamiento -> Double
probabilidadLecturaFiable bateador lanzamiento =
    let valorOjo =
            limitar 0 100 (fromIntegral (ojo bateador))

        probabilidad =
            case lanzamiento of
                Recta  -> 0.45 + valorOjo * 0.0053
                Slider -> 0.35 + valorOjo * 0.006
                Curva  -> 0.25 + valorOjo * 0.0065

    in limitar 0 1 probabilidad

-- Probabilidad de que una lectura presente
-- una desviacion de dos zonas.
probabilidadErrorDoble :: Bateador -> Lanzamiento -> Double
probabilidadErrorDoble bateador lanzamiento =
    let valorOjo =
            limitar 0 100 (fromIntegral (ojo bateador))

        probabilidad =
            case lanzamiento of
                Recta  -> 0.10 - valorOjo * 0.0014
                Slider -> 0.25 - valorOjo * 0.003
                Curva  -> 0.30 - valorOjo * 0.003

    in limitar 0 1 probabilidad

-- Selecciona un elemento de una lista
-- utilizando un numero pseudoaleatorio.
-- Devuelve Nothing si la lista esta vacia.
elegirAleatorio :: [a] -> Double -> Maybe a
elegirAleatorio [] _ = Nothing
elegirAleatorio elementos numero =
    let cantidad = length elementos

        indice =
            max 0
                (min (cantidad - 1)
                    (floor (numero * fromIntegral cantidad)))

    in Just (elementos !! indice)

-- Genera una pista aproximada utilizando
-- el ojo y el tipo de lanzamiento.
generarLectura :: Bateador
               -> Lanzamiento
               -> Zona
               -> Int
               -> (LecturaLanzamiento, Int)

generarLectura bateador lanzamiento zona semillaInicial =
    let (numero1, semilla1) =
            siguiente semillaInicial

        (numero2, semilla2) =
            siguiente semilla1

        probFiable =
            probabilidadLecturaFiable bateador lanzamiento

        probErrorDoble =
            probabilidadErrorDoble bateador lanzamiento

        distancia =
            if numero1 < probFiable
                then 0
                else if numero1 < 1 - probErrorDoble
                    then 1
                    else 2

        posibles =
            lecturasPorDistancia zona distancia

        fiables =
            lecturasPorDistancia zona 0

        lectura =
            case elegirAleatorio posibles numero2 of
                Just pista -> pista
                Nothing ->
                    case elegirAleatorio
                        (lecturasPorDistancia zona 1)
                        numero2 of
                        Just pista -> pista
                        Nothing ->
                            case elegirAleatorio fiables numero2 of
                                Just pista -> pista
                                Nothing    -> Centrada

    in (lectura, semilla2)

-- Convierte una pista en un mensaje
-- que posteriormente mostrara Interfaz.hs.
mostrarLectura :: LecturaLanzamiento -> String
mostrarLectura BastanteAlta =
    "La pelota parece venir bastante alta."

mostrarLectura LigeramenteAlta =
    "La pelota parece venir ligeramente alta."

mostrarLectura Centrada =
    "La pelota parece venir centrada."

mostrarLectura LigeramenteBaja =
    "La pelota parece venir ligeramente baja."

mostrarLectura BastanteBaja =
    "La pelota parece venir bastante baja."


-- ==========================================
-- PROBABILIDAD DE SWING FALLIDO
-- ==========================================

probabilidadSwingFallido :: Bateador
                        -> Pitcher
                        -> Lanzamiento
                        -> Int
                        -> Double

probabilidadSwingFallido bateador lanzador lanzamiento distancia

    | distancia >= 2 = 1

    | otherwise =
        let base =
                if distancia == 0
                    then 0.10
                    else 0.30

            valorContacto =
                fromIntegral (contacto bateador)

            velocidad =
                velocidadEfectiva lanzador lanzamiento

            diferencia =
                (velocidad - valorContacto) * 0.0035

            bonoSlider =
                if lanzamiento == Slider && distancia == 1
                    then 0.08
                    else 0

        in limitar 0.02 0.90
            (base + diferencia + bonoSlider)


-- ==========================================
-- PROBABILIDAD DE FOUL
-- ==========================================

-- Esta probabilidad se aplica solamente
-- si el bateador consiguio hacer contacto.
probabilidadFoul :: Bateador -> Int -> Double
probabilidadFoul bateador distancia =
    let base =
            if distancia == 0
                then 0.17
                else 0.36

        valorContacto =
            fromIntegral (contacto bateador)

        modificador =
            (75 - valorContacto) * 0.002

    in limitar 0.05 0.70
        (base + modificador)


-- ==========================================
-- PROBABILIDAD DE HIT
-- ==========================================

-- Esta probabilidad se aplica cuando
-- el bateador conecta en terreno valido.
probabilidadHit :: Bateador
                -> Pitcher
                -> Lanzamiento
                -> Int
                -> Double

probabilidadHit bateador lanzador lanzamiento distancia =
    let base =
            if distancia == 0
                then 0.53
                else 0.44

        valorContacto =
            fromIntegral (contacto bateador)

        valorPoder =
            fromIntegral (poder bateador)

        calidad =
            calidadEfectiva lanzador lanzamiento

        modContacto =
            (valorContacto - 75) * 0.004

        modPoder =
            (valorPoder - 75) * 0.001

        modCalidad =
            (75 - calidad) * 0.005

    in limitar 0.03 0.85
        (base + modContacto + modPoder + modCalidad)


-- ==========================================
-- DETERMINAR EL TIPO DE HIT
-- ==========================================

-- Se ejecuta solamente cuando el bateador
-- ha conseguido un hit.
determinarTipoHit :: Bateador
                  -> Pitcher
                  -> Lanzamiento
                  -> Int
                  -> Double
                  -> Resultado

determinarTipoHit bateador lanzador lanzamiento distancia numero =
    let valorPoder =
            fromIntegral (poder bateador)

        calidad =
            calidadEfectiva lanzador lanzamiento

        penalizacionZona =
            if distancia == 0
                then 1.0
                else 0.60

        probHomeRun =
            limitar 0.005 0.40
                ((0.03 + valorPoder * 0.0025
                    - (calidad - 75) * 0.001)
                    * penalizacionZona)

        probTriple =
            limitar 0.005 0.05
                ((0.015 + valorPoder * 0.00025)
                    * penalizacionZona)

        probDoble =
            limitar 0.04 0.30
                ((0.08 + valorPoder * 0.002)
                    * penalizacionZona)

    in
        if numero < probHomeRun
            then HomeRun

        else if numero < probHomeRun + probTriple
            then Triple

        else if numero < probHomeRun + probTriple + probDoble
            then Doble

        else Sencillo


-- ==========================================
-- RESOLVER UN SWING
-- ==========================================

resolverSwing :: Bateador
              -> Pitcher
              -> Lanzamiento
              -> Zona
              -> ZonaSwing
              -> Maybe HabilidadBateador
              -> Maybe HabilidadPitcher
              -> Int
              -> (Resultado, Int)

resolverSwing bateador lanzador lanzamiento zona swing ofensiva defensiva semillaInicial
    | distancia >= 2 = (Strike, semillaInicial)

    | choqueDeHabilidades ofensiva defensiva distancia =
        resolverEspecial resultadoChoqueCelestial

    | contactoCelestialAplicable ofensiva distancia =
        resolverEspecial resultadoContactoCelestial

    | otherwise =
        if numero1 < probFallo
            then (Strike, semilla1)
        else if numero2 < probFoul
            then (Foul, semilla2)
        else if numero3 >= probHit
            then (Out, semilla3)
        else (tipoHit numero4, semilla4)

    where
        distancia = distanciaZonas zona swing

        (numero1, semilla1) = siguiente semillaInicial
        (numero2, semilla2) = siguiente semilla1
        (numero3, semilla3) = siguiente semilla2
        (numero4, semilla4) = siguiente semilla3

        probFallo = aplicarMordidaDeAceroFallo defensiva
            (probabilidadSwingFallido bateador lanzador lanzamiento distancia)

        probFoul = probabilidadFoul bateador distancia

        probHit = modificarProbabilidadHit ofensiva defensiva
            (probabilidadHit bateador lanzador lanzamiento distancia)

        tipoHit numero =
            case tipoHitFuerzaSobrehumana ofensiva numero of
                Just resultado -> resultado
                Nothing -> determinarTipoHit
                    bateador lanzador lanzamiento distancia numero

        resolverEspecial determinarResultado =
            case determinarResultado numero1 of
                Just resultado -> (resultado, semilla1)
                Nothing -> (tipoHit numero2, semilla2)


-- ==========================================
-- RESOLVER UN LANZAMIENTO COMPLETO
-- ==========================================

resolverLanzamiento :: Bateador
                    -> Pitcher
                    -> Lanzamiento
                    -> Zona
                    -> DecisionBateador
                    -> Maybe HabilidadBateador
                    -> Maybe HabilidadPitcher
                    -> Int
                    -> Maybe (Resultado, Int)

resolverLanzamiento bateador lanzador lanzamiento zona decision ofensiva defensiva semillaInicial =
    case decision of
        NoSwing ->
            if fueraDeZona zona
                then Just (Bola, semillaInicial)
                else Just (Strike, semillaInicial)

        Swing zonaSwing ->
            Just (resolverSwing bateador lanzador lanzamiento zona
                zonaSwing ofensiva defensiva semillaInicial)

        UsarHabilidad -> Nothing
