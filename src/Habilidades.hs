
module Habilidades where

import Tipos


-- ==========================================
-- FUNCIONES AUXILIARES
-- ==========================================

-- Devuelve el participante contrario.
rivalDe :: Participante -> Participante
rivalDe Humano      = Computadora
rivalDe Computadora = Humano

-- Obtiene el equipo de un participante.
obtenerEquipo :: Participante -> EstadoJuego -> Equipo
obtenerEquipo Humano estado =
    equipoHumano estado

obtenerEquipo Computadora estado =
    equipoCPU estado

-- Obtiene el indice del bateador actual.
obtenerIndiceBateador :: Participante -> EstadoJuego -> Int
obtenerIndiceBateador Humano estado =
    indiceBateadorHumano estado

obtenerIndiceBateador Computadora estado =
    indiceBateadorCPU estado

-- Obtiene el bateador actual de forma segura.
obtenerBateadorActual :: Participante
                      -> EstadoJuego
                      -> Maybe Bateador

obtenerBateadorActual participante estado =
    let equipo =
            obtenerEquipo participante estado

        indice =
            obtenerIndiceBateador participante estado

    in
        if indice < 0
            then Nothing
            else
                case drop indice (lineup equipo) of
                    []         -> Nothing
                    bateador:_ -> Just bateador

-- Obtiene el pitcher de un participante.
obtenerPitcherActual :: Participante
                     -> EstadoJuego
                     -> Pitcher

obtenerPitcherActual participante estado =
    pitcher (obtenerEquipo participante estado)

-- Limita una probabilidad al intervalo [0, 1].
limitarProbabilidad :: Double -> Double
limitarProbabilidad valor =
    max 0 (min 1 valor)


-- ==========================================
-- CONSULTAR HABILIDADES UTILIZADAS
-- ==========================================

-- Comprueba si el bateador ya utilizo
-- su habilidad durante el turno actual.
bateadorUsoHabilidad :: Participante
                     -> EstadoJuego
                     -> Bool

bateadorUsoHabilidad Humano estado =
    habilidadBateadorUsadaHumano estado

bateadorUsoHabilidad Computadora estado =
    habilidadBateadorUsadaCPU estado

-- Comprueba si el pitcher ya utilizo
-- su habilidad durante el inning actual.
pitcherUsoHabilidad :: Participante
                    -> EstadoJuego
                    -> Bool

pitcherUsoHabilidad Humano estado =
    habilidadPitcherUsadaHumano estado

pitcherUsoHabilidad Computadora estado =
    habilidadPitcherUsadaCPU estado


-- ==========================================
-- CONSULTAR HABILIDADES ACTIVAS
-- ==========================================

-- Obtiene la habilidad ofensiva activa.
obtenerHabilidadBateadorActiva :: Participante
                               -> EstadoJuego
                               -> Maybe HabilidadBateador

obtenerHabilidadBateadorActiva Humano estado =
    habilidadBateadorActivaHumano estado

obtenerHabilidadBateadorActiva Computadora estado =
    habilidadBateadorActivaCPU estado

-- Obtiene la habilidad defensiva activa.
obtenerHabilidadPitcherActiva :: Participante
                              -> EstadoJuego
                              -> Maybe HabilidadPitcher

obtenerHabilidadPitcherActiva Humano estado =
    habilidadPitcherActivaHumano estado

obtenerHabilidadPitcherActiva Computadora estado =
    habilidadPitcherActivaCPU estado


-- ==========================================
-- MODIFICAR HABILIDADES UTILIZADAS
-- ==========================================

marcarHabilidadBateadorUsada :: Participante
                             -> Bool
                             -> EstadoJuego
                             -> EstadoJuego

marcarHabilidadBateadorUsada Humano valor estado =
    estado
        { habilidadBateadorUsadaHumano = valor }

marcarHabilidadBateadorUsada Computadora valor estado =
    estado
        { habilidadBateadorUsadaCPU = valor }


marcarHabilidadPitcherUsada :: Participante
                            -> Bool
                            -> EstadoJuego
                            -> EstadoJuego

marcarHabilidadPitcherUsada Humano valor estado =
    estado
        { habilidadPitcherUsadaHumano = valor }

marcarHabilidadPitcherUsada Computadora valor estado =
    estado
        { habilidadPitcherUsadaCPU = valor }


-- ==========================================
-- MODIFICAR HABILIDADES ACTIVAS
-- ==========================================

establecerHabilidadBateadorActiva :: Participante
                                  -> Maybe HabilidadBateador
                                  -> EstadoJuego
                                  -> EstadoJuego

establecerHabilidadBateadorActiva Humano habilidad estado =
    estado
        { habilidadBateadorActivaHumano = habilidad }

establecerHabilidadBateadorActiva Computadora habilidad estado =
    estado
        { habilidadBateadorActivaCPU = habilidad }


establecerHabilidadPitcherActiva :: Participante
                                 -> Maybe HabilidadPitcher
                                 -> EstadoJuego
                                 -> EstadoJuego

establecerHabilidadPitcherActiva Humano habilidad estado =
    estado
        { habilidadPitcherActivaHumano = habilidad }

establecerHabilidadPitcherActiva Computadora habilidad estado =
    estado
        { habilidadPitcherActivaCPU = habilidad }


-- ==========================================
-- DISPONIBILIDAD DE HABILIDADES
-- ==========================================

-- Comprueba si el bateador actual posee
-- una habilidad y todavia puede utilizarla.
puedeUsarHabilidadBateador :: Participante
                           -> EstadoJuego
                           -> Bool

puedeUsarHabilidadBateador participante estado

    | bateadorUsoHabilidad participante estado =
        False

    | otherwise =
        case obtenerBateadorActual participante estado of

            Nothing -> False

            Just bateador ->
                case habilidadBateador bateador of
                    Nothing -> False
                    Just _  -> True

-- Comprueba si el pitcher posee una habilidad
-- y todavia puede utilizarla.
puedeUsarHabilidadPitcher :: Participante
                          -> EstadoJuego
                          -> Bool

puedeUsarHabilidadPitcher participante estado

    | pitcherUsoHabilidad participante estado =
        False

    | otherwise =
        case habilidadPitcher
            (obtenerPitcherActual participante estado) of

            Nothing -> False
            Just _  -> True


-- ==========================================
-- ACTIVACION DE HABILIDADES OFENSIVAS
-- ==========================================

-- Activa la habilidad del bateador actual.
-- Devuelve Nothing si no puede utilizarla.
--
-- El participante recibido debe ser el
-- que actualmente se encuentra bateando.

activarHabilidadBateador :: Participante
                          -> EstadoJuego
                          -> Maybe EstadoJuego

activarHabilidadBateador participante estado

    | not (puedeUsarHabilidadBateador participante estado) =
        Nothing

    | otherwise =
        case obtenerBateadorActual participante estado of

            Nothing -> Nothing

            Just bateador ->
                case habilidadBateador bateador of

                    Nothing -> Nothing

                    Just habilidad ->
                        let estadoUsada =
                                marcarHabilidadBateadorUsada
                                    participante
                                    True
                                    estado

                            estadoActivo =
                                establecerHabilidadBateadorActiva
                                    participante
                                    (Just habilidad)
                                    estadoUsada

                        in Just estadoActivo


-- ==========================================
-- ACTIVACION DE HABILIDADES DEFENSIVAS
-- ==========================================

-- Activa la habilidad del pitcher actual.
-- Cuenta Cero se aplica inmediatamente.
-- Mordida de Acero permanece activa
-- hasta finalizar el siguiente lanzamiento.
--
-- El participante recibido debe ser el
-- que actualmente se encuentra lanzando.

activarHabilidadPitcher :: Participante
                         -> EstadoJuego
                         -> Maybe EstadoJuego

activarHabilidadPitcher participante estado

    | not (puedeUsarHabilidadPitcher participante estado) =
        Nothing

    | otherwise =
        let lanzador =
                obtenerPitcherActual participante estado

        in
            case habilidadPitcher lanzador of

                Nothing -> Nothing

                Just habilidad ->
                    let estadoUsada =
                            marcarHabilidadPitcherUsada
                                participante
                                True
                                estado

                    in
                        case habilidad of

                            CuentaCero ->
                                Just (aplicarCuentaCero estadoUsada)

                            MordidaDeAcero ->
                                Just
                                    (establecerHabilidadPitcherActiva
                                        participante
                                        (Just MordidaDeAcero)
                                        estadoUsada)


-- ==========================================
-- ELIAS: CUENTA CERO
-- ==========================================

-- Elimina todas las bolas del conteo.
-- Conserva los strikes, outs, corredores
-- y marcador del partido.

aplicarCuentaCero :: EstadoJuego -> EstadoJuego
aplicarCuentaCero estado =
    estado
        { bolas = 0 }


-- ==========================================
-- NEO: PREDICCION ABSOLUTA
-- ==========================================

-- Determina si Prediccion Absoluta
-- se encuentra activa.

prediccionAbsolutaActiva :: Participante
                         -> EstadoJuego
                         -> Bool

prediccionAbsolutaActiva participante estado =
    obtenerHabilidadBateadorActiva participante estado
        == Just PrediccionAbsoluta

-- Genera la informacion que puede conocer
-- el bateador antes de tomar una decision.
--
-- Sin la habilidad recibe solamente
-- el tipo de lanzamiento y la pista.
--
-- Con la habilidad recibe el tipo
-- y la zona exacta del lanzamiento.

obtenerInformacionLanzamiento :: Participante
                               -> EstadoJuego
                               -> Lanzamiento
                               -> Zona
                               -> LecturaLanzamiento
                               -> InformacionLanzamiento

obtenerInformacionLanzamiento participante estado lanzamiento zona lectura

    | prediccionAbsolutaActiva participante estado =
        LecturaExacta lanzamiento zona

    | otherwise =
        LecturaNormal lanzamiento lectura


-- ==========================================
-- YORDAN: MORDIDA DE ACERO
-- ==========================================

-- Aumenta en 45 puntos porcentuales
-- la probabilidad de swing fallido.

aplicarMordidaDeAceroFallo :: Maybe HabilidadPitcher
                           -> Double
                           -> Double

aplicarMordidaDeAceroFallo habilidad probabilidad =

    case habilidad of

        Just MordidaDeAcero ->
            limitarProbabilidad (probabilidad + 0.45)

        _ ->
            probabilidad

-- Reduce a la mitad la probabilidad
-- de hit tras un contacto valido.

aplicarMordidaDeAceroHit :: Maybe HabilidadPitcher
                         -> Double
                         -> Double

aplicarMordidaDeAceroHit habilidad probabilidad =

    case habilidad of

        Just MordidaDeAcero ->
            limitarProbabilidad (probabilidad * 0.50)

        _ ->
            probabilidad


-- ==========================================
-- BRUNO: FUERZA SOBREHUMANA
-- ==========================================

-- Aumenta en 15 puntos porcentuales
-- la probabilidad de hit tras contacto valido.
-- No modifica la probabilidad de contacto.

aplicarFuerzaSobrehumanaHit :: Maybe HabilidadBateador
                            -> Double
                            -> Double

aplicarFuerzaSobrehumanaHit habilidad probabilidad =

    case habilidad of

        Just FuerzaSobrehumana ->
            limitarProbabilidad (probabilidad + 0.15)

        _ ->
            probabilidad

-- Si Fuerza Sobrehumana esta activa
-- y se consigue un hit:
--
-- 60% Home Run
-- 30% Doble
-- 10% Triple
--
-- Devuelve Nothing cuando la habilidad
-- no esta activa, para utilizar entonces
-- la distribucion normal de hits.

tipoHitFuerzaSobrehumana :: Maybe HabilidadBateador
                          -> Double
                          -> Maybe Resultado

tipoHitFuerzaSobrehumana habilidad numero =

    case habilidad of

        Just FuerzaSobrehumana

            | numero < 0.60 ->
                Just HomeRun

            | numero < 0.90 ->
                Just Doble

            | otherwise ->
                Just Triple

        _ ->
            Nothing


-- ==========================================
-- MATEO: CONTACTO CELESTIAL
-- ==========================================

-- Distribucion especial cuando Mateo
-- acierta exactamente la zona:
--
-- 90% Hit
--  5% Foul
--  5% Out
--
-- Nothing indica que se ha conseguido
-- un hit y falta determinar su tipo.
--
-- Esta funcion solo debe utilizarse
-- cuando Contacto Celestial esta activa
-- y la distancia del swing es cero.

resultadoContactoCelestial :: Double -> Maybe Resultado
resultadoContactoCelestial numero

    | numero < 0.90 =
        Nothing

    | numero < 0.95 =
        Just Foul

    | otherwise =
        Just Out


-- ==========================================
-- ENFRENTAMIENTO DE HABILIDADES
-- ==========================================

-- Contacto Celestial contra Mordida de Acero.
-- Se aplica cuando Mateo acierta la zona
-- exacta y ambas habilidades estan activas.
--
-- 45% Hit
-- 40% Strike fallido
--  5% Foul
-- 10% Out
--
-- Nothing indica que falta determinar
-- el tipo de hit conseguido.

resultadoChoqueCelestial :: Double -> Maybe Resultado
resultadoChoqueCelestial numero

    | numero < 0.45 =
        Nothing

    | numero < 0.85 =
        Just Strike

    | numero < 0.90 =
        Just Foul

    | otherwise =
        Just Out

-- Comprueba si Contacto Celestial
-- puede aplicar su efecto especial.

contactoCelestialAplicable :: Maybe HabilidadBateador
                            -> Int
                            -> Bool

contactoCelestialAplicable habilidad distancia =
    habilidad == Just ContactoCelestial
    && distancia == 0

-- Comprueba si coinciden Contacto Celestial
-- y Mordida de Acero con un swing exacto.

choqueDeHabilidades :: Maybe HabilidadBateador
                     -> Maybe HabilidadPitcher
                     -> Int
                     -> Bool

choqueDeHabilidades habilidadOfensiva habilidadDefensiva distancia =
    contactoCelestialAplicable habilidadOfensiva distancia
    && habilidadDefensiva == Just MordidaDeAcero

-- Aplica los modificadores normales
-- de las habilidades a la probabilidad de hit.
--
-- Primero se aplica Fuerza Sobrehumana.
-- Despues se aplica Mordida de Acero.
--
-- Contacto Celestial utiliza su propia
-- distribucion especial.

modificarProbabilidadHit :: Maybe HabilidadBateador
                          -> Maybe HabilidadPitcher
                          -> Double
                          -> Double

modificarProbabilidadHit habilidadOfensiva habilidadDefensiva probabilidad =
    aplicarMordidaDeAceroHit
        habilidadDefensiva
        (aplicarFuerzaSobrehumanaHit
            habilidadOfensiva
            probabilidad)


-- ==========================================
-- FINALIZACION DE UN LANZAMIENTO
-- ==========================================

-- Desactiva las habilidades ofensivas
-- que solamente duran un lanzamiento.
--
-- Fuerza Sobrehumana permanece activa
-- hasta finalizar el turno al bate.

finalizarHabilidadBateadorLanzamiento :: Participante
                                       -> EstadoJuego
                                       -> EstadoJuego

finalizarHabilidadBateadorLanzamiento participante estado =

    case obtenerHabilidadBateadorActiva participante estado of

        Just FuerzaSobrehumana ->
            estado

        Just PrediccionAbsoluta ->
            establecerHabilidadBateadorActiva
                participante Nothing estado

        Just ContactoCelestial ->
            establecerHabilidadBateadorActiva
                participante Nothing estado

        Nothing ->
            estado

-- Desactiva la habilidad del pitcher
-- despues de resolver un lanzamiento.

finalizarHabilidadPitcherLanzamiento :: Participante
                                      -> EstadoJuego
                                      -> EstadoJuego

finalizarHabilidadPitcherLanzamiento participante estado =
    establecerHabilidadPitcherActiva
        participante Nothing estado

-- Gestiona todas las habilidades activas
-- despues de resolver un lanzamiento.
--
-- El participante recibido es el bateador.
-- Su rival es el pitcher.

finalizarHabilidadesLanzamiento :: Participante
                                 -> EstadoJuego
                                 -> EstadoJuego

finalizarHabilidadesLanzamiento participante estado =
    let estadoBateador =
            finalizarHabilidadBateadorLanzamiento
                participante
                estado

        estadoPitcher =
            finalizarHabilidadPitcherLanzamiento
                (rivalDe participante)
                estadoBateador

    in estadoPitcher


-- ==========================================
-- FINALIZACION DEL TURNO AL BATE
-- ==========================================

-- Desactiva cualquier habilidad ofensiva
-- y restablece su disponibilidad para
-- el siguiente turno del equipo.

reiniciarHabilidadBateador :: Participante
                            -> EstadoJuego
                            -> EstadoJuego

reiniciarHabilidadBateador participante estado =
    let estadoSinHabilidad =
            establecerHabilidadBateadorActiva
                participante
                Nothing
                estado

    in marcarHabilidadBateadorUsada
        participante
        False
        estadoSinHabilidad


-- ==========================================
-- FINALIZACION DEL INNING DEFENSIVO
-- ==========================================

-- Desactiva cualquier habilidad defensiva
-- y restablece su disponibilidad para
-- el siguiente inning del pitcher.

reiniciarHabilidadPitcher :: Participante
                           -> EstadoJuego
                           -> EstadoJuego

reiniciarHabilidadPitcher participante estado =
    let estadoSinHabilidad =
            establecerHabilidadPitcherActiva
                participante
                Nothing
                estado

    in marcarHabilidadPitcherUsada
        participante
        False
        estadoSinHabilidad

-- Finaliza las habilidades de ambos
-- participantes al terminar una mitad
-- del inning.
--
-- El participante recibido es el equipo
-- que estaba bateando.

finalizarHabilidadesMitadInning :: Participante
                                 -> EstadoJuego
                                 -> EstadoJuego

finalizarHabilidadesMitadInning participante estado =
    let estadoBateador =
            reiniciarHabilidadBateador
                participante
                estado

        estadoPitcher =
            reiniciarHabilidadPitcher
                (rivalDe participante)
                estadoBateador

    in estadoPitcher


-- ==========================================
-- NOMBRES DE LAS HABILIDADES
-- ==========================================

-- Funciones que posteriormente utilizaremos
-- para mostrar las habilidades en Interfaz.hs.

nombreHabilidadBateador :: HabilidadBateador -> String

nombreHabilidadBateador FuerzaSobrehumana =
    "Fuerza Sobrehumana"

nombreHabilidadBateador PrediccionAbsoluta =
    "Prediccion Absoluta"

nombreHabilidadBateador ContactoCelestial =
    "Contacto Celestial"


nombreHabilidadPitcher :: HabilidadPitcher -> String

nombreHabilidadPitcher MordidaDeAcero =
    "Mordida de Acero"

nombreHabilidadPitcher CuentaCero =
    "Cuenta Cero"


-- ==========================================
-- DESCRIPCIONES DE LAS HABILIDADES
-- ==========================================

descripcionHabilidadBateador :: HabilidadBateador -> String

descripcionHabilidadBateador FuerzaSobrehumana =
    "Aumenta la probabilidad de hit y garantiza extrabases durante el turno si consigue un hit."

descripcionHabilidadBateador PrediccionAbsoluta =
    "Revela la zona exacta y el tipo del lanzamiento actual."

descripcionHabilidadBateador ContactoCelestial =
    "Si acierta exactamente la zona, obtiene un 90% de probabilidad de hit, salvo choque de habilidades."


descripcionHabilidadPitcher :: HabilidadPitcher -> String

descripcionHabilidadPitcher MordidaDeAcero =
    "Aumenta la probabilidad de swing fallido y reduce la probabilidad de hit del siguiente lanzamiento."

descripcionHabilidadPitcher CuentaCero =
    "Elimina todas las bolas del conteo rival conservando los strikes."
