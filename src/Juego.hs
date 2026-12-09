
module Juego where

import Tipos
import State
import Bases
import Lanzamiento
import Habilidades
import CPU


-- ==========================================
-- TIPOS AUXILIARES DEL MOTOR
-- ==========================================

-- Representa un lanzamiento que ya fue
-- seleccionado, pero aun no fue resuelto.
data LanzamientoPendiente = LanzamientoPendiente
    { tipoPendiente :: Lanzamiento
    , zonaPendiente :: Zona
    , lecturaPendiente :: LecturaLanzamiento
    } deriving (Show, Eq)

-- Indica que ocurrio con el turno al bate.
data EventoTurno
    = ContinuaTurno
    | Ponche
    | Boleto
    | TurnoCompletado
    deriving (Show, Eq)

-- Informacion obtenida al resolver un lanzamiento.
data InformeLanzamiento = InformeLanzamiento
    { resultadoLanzamiento :: Resultado
    , eventoTurno :: EventoTurno
    , carrerasAnotadas :: Int
    } deriving (Show, Eq)


-- ==========================================
-- INICIALIZACION DEL PARTIDO
-- ==========================================

inicializarJuego :: Equipo
                 -> Equipo
                 -> Participante
                 -> Dificultad
                 -> Int
                 -> EstadoJuego

inicializarJuego humano computadora local nivel semillaInicial =
    EstadoJuego
        { inning = 1
        , mitadInning = AltaInning

        , bolas = 0
        , strikes = 0
        , outs = 0

        , bases = (False, False, False)
        , marcador = (0, 0)

        , equipoHumano = humano
        , equipoCPU = computadora
        , equipoLocal = local

        , dificultad = nivel

        , indiceBateadorHumano = 0
        , indiceBateadorCPU = 0

        , habilidadBateadorUsadaHumano = False
        , habilidadBateadorUsadaCPU = False

        , habilidadPitcherUsadaHumano = False
        , habilidadPitcherUsadaCPU = False

        , habilidadBateadorActivaHumano = Nothing
        , habilidadBateadorActivaCPU = Nothing

        , habilidadPitcherActivaHumano = Nothing
        , habilidadPitcherActivaCPU = Nothing

        , historial = []

        , historialSwingsHumano = []
        , historialZonasHumano = []
        , historialLanzamientosHumano = []

        , semilla = semillaInicial
        }


-- ==========================================
-- PARTICIPANTES ACTUALES
-- ==========================================

-- Obtiene el participante visitante.
equipoVisitante :: EstadoJuego -> Participante
equipoVisitante estado =
    rivalDe (equipoLocal estado)

-- Determina quien esta bateando.
participanteBateador :: EstadoJuego -> Participante
participanteBateador estado =
    case mitadInning estado of
        AltaInning -> equipoVisitante estado
        BajaInning -> equipoLocal estado

-- Determina quien esta lanzando.
participantePitcher :: EstadoJuego -> Participante
participantePitcher estado =
    rivalDe (participanteBateador estado)

-- Obtiene el bateador actual.
bateadorActual :: EstadoJuego -> Maybe Bateador
bateadorActual estado =
    obtenerBateadorActual
        (participanteBateador estado)
        estado

-- Obtiene el pitcher actual.
pitcherActual :: EstadoJuego -> Pitcher
pitcherActual estado =
    obtenerPitcherActual
        (participantePitcher estado)
        estado

-- Comprueba si el humano esta bateando.
humanoEstaBateando :: EstadoJuego -> Bool
humanoEstaBateando estado =
    participanteBateador estado == Humano

-- Comprueba si el humano esta lanzando.
humanoEstaLanzando :: EstadoJuego -> Bool
humanoEstaLanzando estado =
    participantePitcher estado == Humano


-- ==========================================
-- MARCADOR
-- ==========================================

carrerasParticipante :: Participante
                      -> EstadoJuego
                      -> Int

carrerasParticipante Humano estado =
    fst (marcador estado)

carrerasParticipante Computadora estado =
    snd (marcador estado)

carrerasLocal :: EstadoJuego -> Int
carrerasLocal estado =
    carrerasParticipante
        (equipoLocal estado)
        estado

carrerasVisitante :: EstadoJuego -> Int
carrerasVisitante estado =
    carrerasParticipante
        (equipoVisitante estado)
        estado

-- Suma carreras al participante indicado.
sumarCarreras :: Participante
              -> Int
              -> EstadoJuego
              -> EstadoJuego

sumarCarreras participante cantidad estado =
    let (humano, computadora) = marcador estado

        nuevasCarreras = max 0 cantidad

        nuevoMarcador =
            case participante of

                Humano ->
                    (humano + nuevasCarreras, computadora)

                Computadora ->
                    (humano, computadora + nuevasCarreras)

    in estado
        { marcador = nuevoMarcador }


-- ==========================================
-- ROTACION DE BATEADORES
-- ==========================================

-- Calcula el siguiente indice de un lineup.
siguienteIndice :: Equipo -> Int -> Int
siguienteIndice equipo indice =
    let cantidad = length (lineup equipo)

    in if cantidad == 0
        then 0
        else (indice + 1) `mod` cantidad

-- Avanza al siguiente bateador del equipo.
avanzarBateador :: Participante
                 -> EstadoJuego
                 -> EstadoJuego

avanzarBateador Humano estado =
    estado
        { indiceBateadorHumano =
            siguienteIndice
                (equipoHumano estado)
                (indiceBateadorHumano estado)
        }

avanzarBateador Computadora estado =
    estado
        { indiceBateadorCPU =
            siguienteIndice
                (equipoCPU estado)
                (indiceBateadorCPU estado)
        }

-- Reinicia el conteo del bateador.
reiniciarConteo :: EstadoJuego -> EstadoJuego
reiniciarConteo estado =
    estado
        { bolas = 0
        , strikes = 0
        }

-- Finaliza el turno al bate.
-- Reinicia la habilidad y avanza el lineup.
finalizarTurnoBateador :: Participante
                        -> EstadoJuego
                        -> EstadoJuego

finalizarTurnoBateador participante estado =
    let estadoSinHabilidad =
            reiniciarHabilidadBateador
                participante estado

        estadoConSiguienteBateador =
            avanzarBateador
                participante estadoSinHabilidad

    in reiniciarConteo estadoConSiguienteBateador


-- ==========================================
-- CONDICIONES DE VICTORIA
-- ==========================================

-- Devuelve Nothing si el partido continua.
-- Devuelve Just participante si hay ganador.

ganadorPartido :: EstadoJuego -> Maybe Participante
ganadorPartido estado

    | inning estado < 9 =
        Nothing

    -- El local gana inmediatamente si toma
    -- ventaja en la baja del noveno o despues.
    | mitadInning estado == BajaInning
        && local > visitante =
            Just (equipoLocal estado)

    -- No se juega la baja del noveno
    -- si el local ya tiene ventaja.
    | mitadInning estado == AltaInning
        && outs estado >= 3
        && local > visitante =
            Just (equipoLocal estado)

    -- El visitante gana si conserva
    -- su ventaja al terminar la baja.
    | mitadInning estado == BajaInning
        && outs estado >= 3
        && visitante > local =
            Just (equipoVisitante estado)

    | otherwise =
        Nothing

    where
        local = carrerasLocal estado
        visitante = carrerasVisitante estado

-- Comprueba si el partido ha terminado.
partidoTerminado :: EstadoJuego -> Bool
partidoTerminado estado =
    case ganadorPartido estado of
        Nothing -> False
        Just _  -> True


-- ==========================================
-- CAMBIOS DE INNING
-- ==========================================

-- Limpia el conteo y las bases.
limpiarMitadInning :: EstadoJuego -> EstadoJuego
limpiarMitadInning estado =
    estado
        { bolas = 0
        , strikes = 0
        , outs = 0
        , bases = (False, False, False)
        }

-- Cambia de mitad del inning.
cambiarMitadInning :: EstadoJuego -> EstadoJuego
cambiarMitadInning estado

    | partidoTerminado estado =
        estado

    | outs estado < 3 =
        estado

    | otherwise =
        let participante =
                participanteBateador estado

            estadoSinHabilidades =
                finalizarHabilidadesMitadInning
                    participante estado

            estadoLimpio =
                limpiarMitadInning estadoSinHabilidades

        in
            case mitadInning estado of

                AltaInning ->
                    estadoLimpio
                        { mitadInning = BajaInning }

                BajaInning ->
                    estadoLimpio
                        { mitadInning = AltaInning
                        , inning = inning estado + 1
                        }

-- Comprueba si corresponde cambiar de mitad.
comprobarCambioInning :: EstadoJuego -> EstadoJuego
comprobarCambioInning estado
    | outs estado >= 3 =
        cambiarMitadInning estado

    | otherwise =
        estado


-- ==========================================
-- GESTION DE RESULTADOS
-- ==========================================

-- Procesa un strike.
procesarStrike :: EstadoJuego
                -> (EstadoJuego, EventoTurno)

procesarStrike estado

    | strikes estado >= 2 =
        ( registrarOut estado
        , Ponche
        )

    | otherwise =
        ( estado
            { strikes = strikes estado + 1 }
        , ContinuaTurno
        )

-- Procesa un foul.
-- Un foul nunca provoca el tercer strike.
procesarFoul :: EstadoJuego
              -> (EstadoJuego, EventoTurno)

procesarFoul estado =
    ( estado
        { strikes = min 2 (strikes estado + 1) }
    , ContinuaTurno
    )

-- Procesa una bola o un boleto.
procesarBola :: EstadoJuego
              -> (EstadoJuego, EventoTurno)

procesarBola estado

    | bolas estado >= 3 =
        let (estadoConBases, carreras) =
                avanzarPorBoleto estado

            nuevoEstado =
                sumarCarreras
                    (participanteBateador estado)
                    carreras
                    estadoConBases

        in (nuevoEstado, Boleto)

    | otherwise =
        ( estado
            { bolas = bolas estado + 1 }
        , ContinuaTurno
        )

-- Procesa hits y outs por contacto.
procesarContacto :: Resultado
                  -> EstadoJuego
                  -> (EstadoJuego, EventoTurno)

procesarContacto resultado estado =
    let (estadoConBases, carreras) =
            avanzarBases resultado estado

        nuevoEstado =
            sumarCarreras
                (participanteBateador estado)
                carreras
                estadoConBases

    in (nuevoEstado, TurnoCompletado)

-- Procesa cualquier resultado del lanzamiento.
procesarResultado :: Resultado
                   -> EstadoJuego
                   -> (EstadoJuego, EventoTurno)

procesarResultado resultado estado =
    case resultado of

        Strike ->
            procesarStrike estado

        Bola ->
            procesarBola estado

        Foul ->
            procesarFoul estado

        Out ->
            procesarContacto Out estado

        Sencillo ->
            procesarContacto Sencillo estado

        Doble ->
            procesarContacto Doble estado

        Triple ->
            procesarContacto Triple estado

        HomeRun ->
            procesarContacto HomeRun estado


-- ==========================================
-- HISTORIALES DEL PARTIDO
-- ==========================================

-- Registra el resultado de cada lanzamiento
-- y las decisiones humanas correspondientes.
--
-- Se llama exclusivamente despues
-- de resolver el lanzamiento.

registrarHistoriales :: Participante
                      -> Lanzamiento
                      -> Zona
                      -> DecisionBateador
                      -> Resultado
                      -> EstadoJuego
                      -> EstadoJuego

registrarHistoriales participante lanzamiento zona decision resultado estado =
    let estadoConResultado =
            estado
                { historial =
                    resultado : historial estado
                }

    in
        case participante of

            Humano ->
                if decision == UsarHabilidad
                    then estadoConResultado

                    else estadoConResultado
                        { historialSwingsHumano =
                            take 10
                                (decision :
                                    historialSwingsHumano estado)
                        }

            Computadora ->
                estadoConResultado

                    { historialZonasHumano =
                        take 10
                            (zona :
                                historialZonasHumano estado)

                    , historialLanzamientosHumano =
                        take 10
                            (lanzamiento :
                                historialLanzamientosHumano estado)
                    }


-- ==========================================
-- INFORMACION DEL LANZAMIENTO
-- ==========================================

-- Devuelve exclusivamente la informacion
-- que el bateador tiene derecho a conocer.
informacionParaBateador :: EstadoJuego
                        -> LanzamientoPendiente
                        -> InformacionLanzamiento

informacionParaBateador estado pendiente =
    obtenerInformacionLanzamiento
        (participanteBateador estado)
        estado
        (tipoPendiente pendiente)
        (zonaPendiente pendiente)
        (lecturaPendiente pendiente)


-- ==========================================
-- ACTIVACION DE HABILIDADES HUMANAS
-- ==========================================

-- Activa la habilidad defensiva del humano.
-- Debe ejecutarse antes de preparar el lanzamiento.

activarHabilidadPitcherHumano :: State EstadoJuego Bool
activarHabilidadPitcherHumano = do
    estado <- get

    if partidoTerminado estado
        || not (humanoEstaLanzando estado)

        then return False

        else
            case activarHabilidadPitcher Humano estado of

                Nothing ->
                    return False

                Just nuevoEstado -> do
                    put nuevoEstado
                    return True

-- Activa la habilidad ofensiva del humano
-- sin consumir el lanzamiento pendiente.

activarHabilidadBateadorHumano :: LanzamientoPendiente
                                -> State EstadoJuego
                                    (Maybe InformacionLanzamiento)

activarHabilidadBateadorHumano pendiente = do
    estado <- get

    if partidoTerminado estado
        || not (humanoEstaBateando estado)

        then return Nothing

        else
            case activarHabilidadBateador Humano estado of

                Nothing ->
                    return Nothing

                Just nuevoEstado -> do
                    put nuevoEstado

                    return
                        (Just
                            (informacionParaBateador
                                nuevoEstado pendiente))


-- ==========================================
-- ACTIVACION DE HABILIDADES CPU
-- ==========================================

-- La CPU decide si activa una habilidad
-- defensiva antes de elegir el lanzamiento.

activarHabilidadPitcherCPU :: State EstadoJuego Bool
activarHabilidadPitcherCPU = do
    estado <- get

    if partidoTerminado estado
        || participantePitcher estado /= Computadora

        then return False

        else do
            let lanzador =
                    pitcherActual estado

                (usar, nuevaSemilla) =
                    usarHabilidadPitcherCPU
                        estado
                        lanzador
                        (semilla estado)

                estadoActualizado =
                    estado
                        { semilla = nuevaSemilla }

            put estadoActualizado

            if not usar

                then return False

                else
                    case activarHabilidadPitcher
                        Computadora estadoActualizado of

                        Nothing ->
                            return False

                        Just nuevoEstado -> do
                            put nuevoEstado
                            return True

-- La CPU decide si activa una habilidad
-- ofensiva despues de recibir la pista.

activarHabilidadBateadorCPU :: LanzamientoPendiente
                             -> State EstadoJuego Bool

activarHabilidadBateadorCPU pendiente = do
    estado <- get

    if partidoTerminado estado
        || participanteBateador estado /= Computadora

        then return False

        else
            case bateadorActual estado of

                Nothing ->
                    return False

                Just bateador -> do

                    let (usar, nuevaSemilla) =
                            usarHabilidadBateadorCPU
                                estado
                                bateador
                                (lecturaPendiente pendiente)
                                (semilla estado)

                        estadoActualizado =
                            estado
                                { semilla = nuevaSemilla }

                    put estadoActualizado

                    if not usar

                        then return False

                        else
                            case activarHabilidadBateador
                                Computadora estadoActualizado of

                                Nothing ->
                                    return False

                                Just nuevoEstado -> do
                                    put nuevoEstado
                                    return True


-- ==========================================
-- PREPARACION DE LANZAMIENTOS
-- ==========================================

-- Genera una unica pista para el lanzamiento.
-- Todavia no modifica bolas, strikes ni outs.

prepararLanzamiento :: Lanzamiento
                    -> Zona
                    -> State EstadoJuego
                        (Maybe LanzamientoPendiente)

prepararLanzamiento lanzamiento zona = do
    estado <- get

    if partidoTerminado estado

        then return Nothing

        else
            case bateadorActual estado of

                Nothing ->
                    return Nothing

                Just bateador -> do

                    let (lectura, nuevaSemilla) =
                            generarLectura
                                bateador
                                lanzamiento
                                zona
                                (semilla estado)

                    modify
                        (\e ->
                            e { semilla = nuevaSemilla })

                    return
                        (Just
                            (LanzamientoPendiente
                                lanzamiento zona lectura))


-- ==========================================
-- PREPARAR LANZAMIENTO DEL HUMANO
-- ==========================================

prepararLanzamientoHumano :: Lanzamiento
                          -> Zona
                          -> State EstadoJuego
                              (Maybe LanzamientoPendiente)

prepararLanzamientoHumano lanzamiento zona = do
    estado <- get

    if humanoEstaLanzando estado
        && not (partidoTerminado estado)

        then prepararLanzamiento lanzamiento zona

        else return Nothing


-- ==========================================
-- PREPARAR LANZAMIENTO DE LA CPU
-- ==========================================

prepararLanzamientoCPU :: State EstadoJuego
                          (Maybe LanzamientoPendiente)

prepararLanzamientoCPU = do
    estado <- get

    if participantePitcher estado /= Computadora
        || partidoTerminado estado

        then return Nothing

        else
            case bateadorActual estado of

                Nothing ->
                    return Nothing

                Just bateador -> do

                    -- Primero decide si utiliza
                    -- su habilidad defensiva.
                    _ <- activarHabilidadPitcherCPU

                    estadoActual <- get

                    let lanzador =
                            pitcherActual estadoActual

                        ((lanzamiento, zona), nuevaSemilla) =
                            lanzarCPU
                                estadoActual
                                bateador
                                lanzador
                                (semilla estadoActual)

                    modify
                        (\e ->
                            e { semilla = nuevaSemilla })

                    prepararLanzamiento lanzamiento zona


-- ==========================================
-- RESOLUCION DEL LANZAMIENTO
-- ==========================================

-- Integra todas las mecanicas del juego.
-- El lanzamiento debe haberse preparado
-- previamente y se resuelve una sola vez.

jugarTurno :: LanzamientoPendiente
           -> DecisionBateador
           -> State EstadoJuego
               (Maybe InformeLanzamiento)

jugarTurno pendiente decision = do
    estado <- get

    if partidoTerminado estado
        || decision == UsarHabilidad

        then return Nothing

        else
            case bateadorActual estado of

                Nothing ->
                    return Nothing

                Just bateador -> do

                    let participante =
                            participanteBateador estado

                        defensor =
                            participantePitcher estado

                        lanzador =
                            pitcherActual estado

                        ofensiva =
                            obtenerHabilidadBateadorActiva
                                participante estado

                        defensiva =
                            obtenerHabilidadPitcherActiva
                                defensor estado

                        resolucion =
                            resolverLanzamiento
                                bateador
                                lanzador
                                (tipoPendiente pendiente)
                                (zonaPendiente pendiente)
                                decision
                                ofensiva
                                defensiva
                                (semilla estado)

                    case resolucion of

                        Nothing ->
                            return Nothing

                        Just (resultado, nuevaSemilla) -> do

                            let estadoConSemilla =
                                    estado
                                        { semilla = nuevaSemilla }

                                estadoConHistorial =
                                    registrarHistoriales
                                        participante
                                        (tipoPendiente pendiente)
                                        (zonaPendiente pendiente)
                                        decision
                                        resultado
                                        estadoConSemilla

                                (estadoConResultado, evento) =
                                    procesarResultado
                                        resultado
                                        estadoConHistorial

                                estadoSinHabilidadesTemporales =
                                    finalizarHabilidadesLanzamiento
                                        participante
                                        estadoConResultado

                                estadoConTurno =
                                    if evento == ContinuaTurno

                                        then estadoSinHabilidadesTemporales

                                        else finalizarTurnoBateador
                                            participante
                                            estadoSinHabilidadesTemporales

                                estadoFinal =
                                    comprobarCambioInning
                                        estadoConTurno

                                carreras =
                                    carrerasParticipante
                                        participante estadoFinal
                                    -
                                    carrerasParticipante
                                        participante estado

                            put estadoFinal

                            return
                                (Just
                                    (InformeLanzamiento
                                        resultado
                                        evento
                                        carreras))


-- ==========================================
-- RESOLVER BATEO DEL HUMANO
-- ==========================================

resolverBateoHumano :: LanzamientoPendiente
                     -> DecisionBateador
                     -> State EstadoJuego
                         (Maybe InformeLanzamiento)

resolverBateoHumano pendiente decision = do
    estado <- get

    if humanoEstaBateando estado
        && not (partidoTerminado estado)

        then jugarTurno pendiente decision

        else return Nothing


-- ==========================================
-- RESOLVER BATEO DE LA CPU
-- ==========================================

resolverBateoCPU :: LanzamientoPendiente
                  -> State EstadoJuego
                      (Maybe InformeLanzamiento)

resolverBateoCPU pendiente = do
    estado <- get

    if participanteBateador estado /= Computadora
        || partidoTerminado estado

        then return Nothing

        else
            case bateadorActual estado of

                Nothing ->
                    return Nothing

                Just bateador -> do

                    -- Decide si activa su habilidad
                    -- usando solamente la pista.
                    _ <- activarHabilidadBateadorCPU pendiente

                    estadoActual <- get

                    let informacion =
                            informacionParaBateador
                                estadoActual pendiente

                        lanzador =
                            pitcherActual estadoActual

                        (decision, nuevaSemilla) =
                            decidirBateoCPU
                                estadoActual
                                bateador
                                lanzador
                                informacion
                                (semilla estadoActual)

                    modify
                        (\e ->
                            e { semilla = nuevaSemilla })

                    jugarTurno pendiente decision
