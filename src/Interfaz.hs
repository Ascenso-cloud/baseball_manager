
module Interfaz where

import Tipos
import Equipos
import Juego
import Habilidades
import Lanzamiento (mostrarLectura)
import State (runState)

import System.IO (hFlush, stdout)
import Text.Read (readMaybe)
import Data.Time.Clock.POSIX (getPOSIXTime)
import Control.Monad (forM_, when)


-- ==========================================
-- FUNCIONES GENERALES DE CONSOLA
-- ==========================================

separador :: IO ()
separador =
    putStrLn (replicate 56 '=')

separadorPequeno :: IO ()
separadorPequeno =
    putStrLn (replicate 56 '-')

limpiarPantalla :: IO ()
limpiarPantalla =
    putStr "\ESC[2J\ESC[H"

pausar :: IO ()
pausar = do
    putStrLn ""
    putStr "Presiona ENTER para continuar..."
    hFlush stdout
    _ <- getLine
    return ()

-- Solicita una opcion numerica y valida
-- que se encuentre dentro del rango permitido.

leerOpcion :: Int -> Int -> IO Int
leerOpcion minimo maximo = do
    putStr "Selecciona una opcion: "
    hFlush stdout

    entrada <- getLine

    case readMaybe entrada :: Maybe Int of

        Just numero
            | numero >= minimo
                && numero <= maximo ->
                    return numero

        _ -> do
            putStrLn "Opcion incorrecta. Intenta nuevamente."
            leerOpcion minimo maximo

-- Permite seleccionar un elemento de una lista
-- evitando indices invalidos.

seleccionarElemento :: [a] -> Int -> Maybe a
seleccionarElemento elementos posicion
    | posicion < 1 = Nothing

    | otherwise =
        case drop (posicion - 1) elementos of
            (elemento:_) -> Just elemento
            []           -> Nothing


-- ==========================================
-- GENERACION DE SEMILLA INICIAL
-- ==========================================

-- La unica parte impura de la generacion
-- pseudoaleatoria es obtener la semilla inicial.
-- El motor continuara utilizando Aleatorio.hs.

generarSemillaInicial :: IO Int
generarSemillaInicial = do
    tiempo <- getPOSIXTime

    let microsegundos =
            floor (tiempo * 1000000) :: Integer

        semillaInicial =
            microsegundos `mod` (2 ^ (31 :: Int))

    return (fromIntegral semillaInicial)


-- ==========================================
-- TITULO PRINCIPAL
-- ==========================================

mostrarTitulo :: IO ()
mostrarTitulo = do
    separador
    putStrLn "                 BASEBALL MANAGER"
    putStrLn "           EL DIAMANTE ES TU TERRITORIO"
    separador


-- ==========================================
-- MENU PRINCIPAL
-- ==========================================

menuPrincipal :: IO ()
menuPrincipal = do
    limpiarPantalla
    mostrarTitulo

    putStrLn ""
    putStrLn "1. Jugar partido"
    putStrLn "2. Consultar equipos"
    putStrLn "3. Consultar reglas"
    putStrLn "4. Salir"
    putStrLn ""

    opcion <- leerOpcion 1 4

    case opcion of

        1 -> do
            configurarPartido
            menuPrincipal

        2 -> do
            menuConsultarEquipos
            menuPrincipal

        3 -> do
            mostrarReglas
            pausar
            menuPrincipal

        4 -> do
            putStrLn ""
            separador
            putStrLn "Gracias por jugar Baseball Manager."
            separador

        _ ->
            menuPrincipal


-- ==========================================
-- INFORMACION DE LOS EQUIPOS
-- ==========================================

descripcionEquipo :: Equipo -> String
descripcionEquipo equipo =
    case nombreEquipo equipo of

        "Los Cocodrilos" ->
            "Dominio defensivo y picheo de elite."

        "Los Inhumanos" ->
            "Poder ofensivo y capacidad de conectar jonrones."

        "Los Codificadores" ->
            "Tres bateadores de elite y un lineup irregular."

        "Estrellas" ->
            "Contacto elevado y consistencia ofensiva."

        "Los Peregrinos" ->
            "Disciplina, paciencia y equilibrio colectivo."

        _ ->
            "Equipo de Baseball Manager."


-- ==========================================
-- MOSTRAR HABILIDADES
-- ==========================================

mostrarHabilidadBateador :: Maybe HabilidadBateador -> String
mostrarHabilidadBateador Nothing =
    "Ninguna"

mostrarHabilidadBateador (Just habilidad) =
    nombreHabilidadBateador habilidad

mostrarHabilidadPitcher :: Maybe HabilidadPitcher -> String
mostrarHabilidadPitcher Nothing =
    "Ninguna"

mostrarHabilidadPitcher (Just habilidad) =
    nombreHabilidadPitcher habilidad


-- ==========================================
-- MOSTRAR JUGADORES
-- ==========================================

mostrarBateador :: Bateador -> IO ()
mostrarBateador bateador = do

    putStrLn
        ("Nombre: " ++ nombreBateador bateador)

    putStrLn
        ("Contacto: " ++ show (contacto bateador)
        ++ " | Poder: " ++ show (poder bateador)
        ++ " | Ojo: " ++ show (ojo bateador))

    putStrLn
        ("Habilidad: "
        ++ mostrarHabilidadBateador
            (habilidadBateador bateador))

    case habilidadBateador bateador of
        Nothing ->
            return ()

        Just habilidad ->
            putStrLn
                (descripcionHabilidadBateador habilidad)

mostrarPitcher :: Pitcher -> IO ()
mostrarPitcher lanzador = do

    putStrLn
        ("Nombre: " ++ nombrePitcher lanzador)

    putStrLn
        ("Velocidad: "
        ++ show (velocidadLanzamiento lanzador)
        ++ " | Calidad: "
        ++ show (calidadLanzamiento lanzador))

    putStrLn
        ("Habilidad: "
        ++ mostrarHabilidadPitcher
            (habilidadPitcher lanzador))

    case habilidadPitcher lanzador of
        Nothing ->
            return ()

        Just habilidad ->
            putStrLn
                (descripcionHabilidadPitcher habilidad)


-- ==========================================
-- MOSTRAR PLANTILLA COMPLETA
-- ==========================================

mostrarEquipo :: Equipo -> IO ()
mostrarEquipo equipo = do

    limpiarPantalla
    separador

    putStrLn (nombreEquipo equipo)
    putStrLn (descripcionEquipo equipo)

    separador

    putStrLn ""
    putStrLn "LINEUP:"
    putStrLn ""

    forM_
        (zip [1 :: Int ..] (lineup equipo))
        (\(posicion, bateador) -> do

            putStrLn
                ("Posicion " ++ show posicion)

            mostrarBateador bateador
            separadorPequeno
        )

    putStrLn ""
    putStrLn "PITCHER TITULAR:"
    putStrLn ""

    mostrarPitcher (pitcher equipo)

    separador


-- ==========================================
-- LISTAR EQUIPOS
-- ==========================================

listarEquipos :: [Equipo] -> IO ()
listarEquipos equipos =
    forM_
        (zip [1 :: Int ..] equipos)
        (\(numero, equipo) ->

            putStrLn
                (show numero
                ++ ". "
                ++ nombreEquipo equipo
                ++ " - "
                ++ descripcionEquipo equipo)
        )


-- ==========================================
-- CONSULTAR EQUIPOS
-- ==========================================

menuConsultarEquipos :: IO ()
menuConsultarEquipos = do

    limpiarPantalla
    mostrarTitulo

    putStrLn ""
    putStrLn "EQUIPOS DISPONIBLES:"
    putStrLn ""

    listarEquipos equiposDisponibles

    let opcionVolver =
            length equiposDisponibles + 1

    putStrLn
        (show opcionVolver ++ ". Volver")

    putStrLn ""

    opcion <- leerOpcion 1 opcionVolver

    if opcion == opcionVolver

        then return ()

        else
            case seleccionarElemento
                    equiposDisponibles opcion of

                Nothing ->
                    menuConsultarEquipos

                Just equipo -> do
                    mostrarEquipo equipo
                    pausar
                    menuConsultarEquipos


-- ==========================================
-- REGLAS DEL JUEGO
-- ==========================================

mostrarReglas :: IO ()
mostrarReglas = do

    limpiarPantalla
    mostrarTitulo

    putStrLn ""
    putStrLn "REGLAS GENERALES:"
    putStrLn ""

    putStrLn "1. Cada partido tiene nueve innings."
    putStrLn "2. El equipo visitante batea primero."
    putStrLn "3. Tres outs terminan una mitad del inning."
    putStrLn "4. Tres strikes producen un ponche."
    putStrLn "5. Cuatro bolas producen un boleto."
    putStrLn "6. Un foul no puede producir el tercer strike."
    putStrLn "7. Si hay empate, se juegan extrainnings."
    putStrLn "8. No existen robos de bases."
    putStrLn "9. Cada equipo dispone de nueve bateadores"
    putStrLn "   y un pitcher."

    separadorPequeno

    putStrLn "MECANICAS DE LANZAMIENTO:"
    putStrLn ""

    putStrLn "Tipos de lanzamiento:"
    putStrLn "- Recta"
    putStrLn "- Curva"
    putStrLn "- Slider"

    putStrLn ""
    putStrLn "Zonas de lanzamiento:"
    putStrLn "- Fuera arriba"
    putStrLn "- Alta"
    putStrLn "- Media"
    putStrLn "- Baja"
    putStrLn "- Fuera abajo"

    separadorPequeno

    putStrLn "MECANICAS DE BATEO:"
    putStrLn ""

    putStrLn "El bateador conoce el tipo de lanzamiento."
    putStrLn "Recibe una lectura aproximada de su altura."
    putStrLn "El atributo Ojo influye en la precision"
    putStrLn "de dicha lectura."

    putStrLn ""
    putStrLn "El bateador puede elegir:"
    putStrLn "- Swing alto"
    putStrLn "- Swing medio"
    putStrLn "- Swing bajo"
    putStrLn "- No hacer swing"

    separadorPequeno

    putStrLn "HABILIDADES ESPECIALES:"
    putStrLn ""

    putStrLn "Los bateadores pueden utilizar su habilidad"
    putStrLn "una vez por turno al bate."

    putStrLn ""
    putStrLn "Los pitchers pueden utilizar su habilidad"
    putStrLn "una vez por inning defensivo."

    separador


-- ==========================================
-- SELECCION DE EQUIPO
-- ==========================================

seleccionarEquipo :: String -> [Equipo] -> IO Equipo
seleccionarEquipo mensaje equipos = do

    putStrLn ""
    putStrLn mensaje
    putStrLn ""

    listarEquipos equipos

    putStrLn ""

    opcion <- leerOpcion 1 (length equipos)

    case seleccionarElemento equipos opcion of

        Nothing ->
            seleccionarEquipo mensaje equipos

        Just equipo ->
            return equipo


-- ==========================================
-- SELECCION DE DIFICULTAD
-- ==========================================

seleccionarDificultad :: IO Dificultad
seleccionarDificultad = do

    separadorPequeno

    putStrLn "Selecciona la dificultad:"
    putStrLn ""

    putStrLn "1. Facil"
    putStrLn "   CPU con decisiones basicas."

    putStrLn ""
    putStrLn "2. Normal"
    putStrLn "   CPU que analiza atributos y situaciones."

    putStrLn ""
    putStrLn "3. Dificil"
    putStrLn "   CPU adaptativa que analiza tus decisiones."

    putStrLn ""

    opcion <- leerOpcion 1 3

    case opcion of

        1 -> return Facil
        2 -> return Normal
        3 -> return Dificil
        _ -> seleccionarDificultad


-- ==========================================
-- SELECCION DE LOCAL O VISITANTE
-- ==========================================

seleccionarCondicion :: IO Participante
seleccionarCondicion = do

    separadorPequeno

    putStrLn "Selecciona tu condicion:"
    putStrLn ""

    putStrLn "1. Local"
    putStrLn "   Bateas en la baja de cada inning."

    putStrLn ""
    putStrLn "2. Visitante"
    putStrLn "   Bateas en la alta de cada inning."

    putStrLn ""

    opcion <- leerOpcion 1 2

    case opcion of

        1 -> return Humano

        2 -> return Computadora

        _ -> seleccionarCondicion


-- ==========================================
-- CONFIGURACION DEL PARTIDO
-- ==========================================

configurarPartido :: IO ()
configurarPartido = do

    limpiarPantalla
    mostrarTitulo

    humano <-
        seleccionarEquipo
            "Selecciona tu equipo:"
            equiposDisponibles

    let equiposRivales =
            filter
                (\equipo ->
                    nombreEquipo equipo /= nombreEquipo humano)
                equiposDisponibles

    computadora <-
        seleccionarEquipo
            "Selecciona el equipo rival:"
            equiposRivales

    nivel <- seleccionarDificultad

    local <- seleccionarCondicion

    semillaInicial <- generarSemillaInicial

    let estadoInicial =
            inicializarJuego
                humano
                computadora
                local
                nivel
                semillaInicial

    mostrarPresentacionPartido estadoInicial

    pausar

    jugarPartido estadoInicial


-- ==========================================
-- PRESENTACION DEL PARTIDO
-- ==========================================

mostrarPresentacionPartido :: EstadoJuego -> IO ()
mostrarPresentacionPartido estado = do

    limpiarPantalla
    separador

    putStrLn "                NUEVO PARTIDO"

    separador

    putStrLn ""

    putStrLn
        ("Tu equipo: "
        ++ nombreEquipo (equipoHumano estado))

    putStrLn
        ("Rival: "
        ++ nombreEquipo (equipoCPU estado))

    putStrLn
        ("Dificultad: "
        ++ show (dificultad estado))

    putStrLn
        ("Condicion: "
        ++ if equipoLocal estado == Humano
            then "Local"
            else "Visitante")

    putStrLn ""
    separadorPequeno

    putStrLn
        ("Visitante: "
        ++ nombreEquipo
            (obtenerEquipo
                (equipoVisitante estado)
                estado))

    putStrLn
        ("Local: "
        ++ nombreEquipo
            (obtenerEquipo
                (equipoLocal estado)
                estado))

    separador

    putStrLn "             QUE COMIENCE EL JUEGO"

    separador


-- ==========================================
-- REPRESENTACION DEL MARCADOR
-- ==========================================

mostrarMarcador :: EstadoJuego -> IO ()
mostrarMarcador estado = do

    let visitante =
            obtenerEquipo
                (equipoVisitante estado)
                estado

        local =
            obtenerEquipo
                (equipoLocal estado)
                estado

    separador

    putStrLn "                     MARCADOR"

    separadorPequeno

    putStrLn
        ("VISITANTE: "
        ++ nombreEquipo visitante
        ++ " | "
        ++ show (carrerasVisitante estado))

    putStrLn
        ("LOCAL:     "
        ++ nombreEquipo local
        ++ " | "
        ++ show (carrerasLocal estado))

    separadorPequeno

    putStrLn
        ("INNING: "
        ++ show (inning estado)
        ++ " | "
        ++ mostrarMitad (mitadInning estado))

    putStrLn
        ("DIFICULTAD: "
        ++ show (dificultad estado))

    when (inning estado > 9)
        (putStrLn "EXTRAINNINGS")

mostrarMitad :: MitadInning -> String
mostrarMitad AltaInning = "ALTA"
mostrarMitad BajaInning = "BAJA"


-- ==========================================
-- REPRESENTACION DEL DIAMANTE
-- ==========================================

-- X representa una base ocupada.
-- O representa una base desocupada.

representarBase :: Bool -> String
representarBase True  = "[X]"
representarBase False = "[O]"

mostrarDiamante :: EstadoJuego -> IO ()
mostrarDiamante estado = do

    let (primera, segunda, tercera) =
            bases estado

    putStrLn ""

    putStrLn
        ("                       "
        ++ representarBase segunda)

    putStrLn "                         2B"
    putStrLn "                       /    \\"
    putStrLn "                     /        \\"

    putStrLn
        ("            "
        ++ representarBase tercera
        ++ "                 "
        ++ representarBase primera)

    putStrLn "             3B                  1B"
    putStrLn "                 \\           /"
    putStrLn "                   \\       /"
    putStrLn "                     \\   /"
    putStrLn "                       [H]"

    putStrLn ""

    putStrLn "       [X] Ocupada     [O] Libre"

    putStrLn ""


-- ==========================================
-- REPRESENTACION DEL CONTEO
-- ==========================================

indicadores :: Int -> Int -> String
indicadores total cantidad =
    unwords
        (replicate ocupados "[X]"
        ++ replicate restantes "[ ]")

    where
        ocupados =
            max 0 (min total cantidad)

        restantes =
            total - ocupados

mostrarConteo :: EstadoJuego -> IO ()
mostrarConteo estado = do

    separadorPequeno

    putStrLn
        ("BOLAS:   "
        ++ indicadores 3 (bolas estado)
        ++ " (" ++ show (bolas estado) ++ ")")

    putStrLn
        ("STRIKES: "
        ++ indicadores 2 (strikes estado)
        ++ " (" ++ show (strikes estado) ++ ")")

    putStrLn
        ("OUTS:    "
        ++ indicadores 3 (outs estado)
        ++ " (" ++ show (outs estado) ++ ")")

    separadorPequeno


-- ==========================================
-- MOSTRAR JUGADORES ACTUALES
-- ==========================================

mostrarJugadoresActuales :: EstadoJuego -> IO ()
mostrarJugadoresActuales estado = do

    let lanzador =
            pitcherActual estado

    case bateadorActual estado of

        Nothing ->
            putStrLn "No hay bateador disponible."

        Just bateador -> do

            putStrLn
                ("BATEADOR: "
                ++ nombreBateador bateador)

            putStrLn
                ("Contacto: "
                ++ show (contacto bateador)
                ++ " | Poder: "
                ++ show (poder bateador)
                ++ " | Ojo: "
                ++ show (ojo bateador))

            putStrLn
                ("Habilidad: "
                ++ mostrarHabilidadBateador
                    (habilidadBateador bateador))

    putStrLn ""

    putStrLn
        ("PITCHER: "
        ++ nombrePitcher lanzador)

    putStrLn
        ("Velocidad: "
        ++ show (velocidadLanzamiento lanzador)
        ++ " | Calidad: "
        ++ show (calidadLanzamiento lanzador))

    putStrLn
        ("Habilidad: "
        ++ mostrarHabilidadPitcher
            (habilidadPitcher lanzador))

    separadorPequeno


-- ==========================================
-- MOSTRAR HABILIDADES ACTIVAS
-- ==========================================

mostrarHabilidadesActivas :: EstadoJuego -> IO ()
mostrarHabilidadesActivas estado = do

    let ofensiva =
            obtenerHabilidadBateadorActiva
                (participanteBateador estado)
                estado

        defensiva =
            obtenerHabilidadPitcherActiva
                (participantePitcher estado)
                estado

    case ofensiva of

        Nothing ->
            return ()

        Just habilidad ->
            putStrLn
                ("HABILIDAD OFENSIVA ACTIVA: "
                ++ nombreHabilidadBateador habilidad)

    case defensiva of

        Nothing ->
            return ()

        Just habilidad ->
            putStrLn
                ("HABILIDAD DEFENSIVA ACTIVA: "
                ++ nombreHabilidadPitcher habilidad)


-- ==========================================
-- MOSTRAR ESTADO COMPLETO
-- ==========================================

mostrarEstadoJuego :: EstadoJuego -> IO ()
mostrarEstadoJuego estado = do

    limpiarPantalla

    mostrarMarcador estado

    putStrLn ""

    if humanoEstaBateando estado

        then putStrLn "           ESTAS BATEANDO"

        else putStrLn "           ESTAS LANZANDO"

    mostrarDiamante estado

    mostrarConteo estado

    mostrarJugadoresActuales estado

    mostrarHabilidadesActivas estado


-- ==========================================
-- NOMBRES DE LAS ZONAS
-- ==========================================

mostrarZona :: Zona -> String
mostrarZona FueraArriba = "Fuera arriba"
mostrarZona Alta        = "Alta"
mostrarZona Media       = "Media"
mostrarZona Baja        = "Baja"
mostrarZona FueraAbajo  = "Fuera abajo"


-- ==========================================
-- INFORMACION PARA EL BATEADOR
-- ==========================================

mostrarInformacionLanzamiento
    :: InformacionLanzamiento
    -> IO ()

mostrarInformacionLanzamiento informacion = do

    separadorPequeno

    case informacion of

        LecturaNormal lanzamiento lectura -> do

            putStrLn
                ("Tipo de lanzamiento: "
                ++ show lanzamiento)

            putStrLn
                ("Lectura: "
                ++ mostrarLectura lectura)

        LecturaExacta lanzamiento zona -> do

            putStrLn "PREDICCION ABSOLUTA ACTIVADA"

            putStrLn
                ("Tipo de lanzamiento: "
                ++ show lanzamiento)

            putStrLn
                ("Zona exacta: "
                ++ mostrarZona zona)

    separadorPequeno


-- ==========================================
-- MENU DE BATEO
-- ==========================================

menuBateo :: EstadoJuego
          -> LanzamientoPendiente
          -> IO (DecisionBateador, EstadoJuego)

menuBateo estado pendiente = do

    mostrarEstadoJuego estado

    mostrarInformacionLanzamiento
        (informacionParaBateador estado pendiente)

    putStrLn ""
    putStrLn "1. Swing alto"
    putStrLn "2. Swing medio"
    putStrLn "3. Swing bajo"
    putStrLn "4. No hacer swing"

    let disponible =
            puedeUsarHabilidadBateador
                Humano estado

    when disponible $ do

        case bateadorActual estado of

            Nothing ->
                return ()

            Just bateador ->
                putStrLn
                    ("5. Activar "
                    ++ mostrarHabilidadBateador
                        (habilidadBateador bateador))

    putStrLn ""

    opcion <-
        leerOpcion
            1
            (if disponible then 5 else 4)

    case opcion of

        1 ->
            return (Swing SwingAlto, estado)

        2 ->
            return (Swing SwingMedio, estado)

        3 ->
            return (Swing SwingBajo, estado)

        4 ->
            return (NoSwing, estado)

        5 -> do

            let (resultado, nuevoEstado) =
                    runState
                        (activarHabilidadBateadorHumano
                            pendiente)
                        estado

            case resultado of

                Nothing -> do

                    putStrLn
                        "No puedes activar esta habilidad."

                    pausar

                    menuBateo nuevoEstado pendiente

                Just _ -> do

                    putStrLn
                        "Habilidad activada correctamente."

                    pausar

                    -- Se mantiene el mismo lanzamiento
                    -- para evitar generar una nueva pista.

                    menuBateo nuevoEstado pendiente

        _ ->
            menuBateo estado pendiente


-- ==========================================
-- SELECCION DEL TIPO DE LANZAMIENTO
-- ==========================================

seleccionarLanzamiento :: IO Lanzamiento
seleccionarLanzamiento = do

    putStrLn ""
    putStrLn "Selecciona el lanzamiento:"
    putStrLn ""

    putStrLn "1. Recta"
    putStrLn "2. Curva"
    putStrLn "3. Slider"

    putStrLn ""

    opcion <- leerOpcion 1 3

    case opcion of

        1 -> return Recta
        2 -> return Curva
        3 -> return Slider

        _ -> seleccionarLanzamiento


-- ==========================================
-- SELECCION DE ZONA DE LANZAMIENTO
-- ==========================================

seleccionarZona :: IO Zona
seleccionarZona = do

    putStrLn ""
    putStrLn "Selecciona la zona:"
    putStrLn ""

    putStrLn "       +-------------------+"
    putStrLn "       |  1. Fuera arriba  |"
    putStrLn "       +-------------------+"
    putStrLn "       |  2. Alta          |"
    putStrLn "       +-------------------+"
    putStrLn "       |  3. Media         |"
    putStrLn "       +-------------------+"
    putStrLn "       |  4. Baja          |"
    putStrLn "       +-------------------+"
    putStrLn "       |  5. Fuera abajo   |"
    putStrLn "       +-------------------+"

    putStrLn ""

    opcion <- leerOpcion 1 5

    case opcion of

        1 -> return FueraArriba
        2 -> return Alta
        3 -> return Media
        4 -> return Baja
        5 -> return FueraAbajo

        _ -> seleccionarZona


-- ==========================================
-- MENU DE PICHEO
-- ==========================================

menuPicheo :: EstadoJuego
           -> IO (Lanzamiento, Zona, EstadoJuego)

menuPicheo estado = do

    mostrarEstadoJuego estado

    let disponible =
            puedeUsarHabilidadPitcher
                Humano estado

        lanzador =
            pitcherActual estado

    putStrLn ""
    putStrLn "1. Realizar lanzamiento"

    when disponible $

        putStrLn
            ("2. Activar "
            ++ mostrarHabilidadPitcher
                (habilidadPitcher lanzador))

    putStrLn ""

    opcion <-
        leerOpcion
            1
            (if disponible then 2 else 1)

    case opcion of

        1 -> do

            lanzamiento <-
                seleccionarLanzamiento

            zona <-
                seleccionarZona

            return (lanzamiento, zona, estado)

        2 -> do

            let (activada, nuevoEstado) =
                    runState
                        activarHabilidadPitcherHumano
                        estado

            if activada

                then do

                    putStrLn
                        "Habilidad activada correctamente."

                    pausar

                    menuPicheo nuevoEstado

                else do

                    putStrLn
                        "No puedes activar esta habilidad."

                    pausar

                    menuPicheo nuevoEstado

        _ ->
            menuPicheo estado


-- ==========================================
-- DESCRIPCIONES DE RESULTADOS
-- ==========================================

descripcionResultado :: Resultado -> String
descripcionResultado Strike =
    "STRIKE!"

descripcionResultado Bola =
    "BOLA!"

descripcionResultado Foul =
    "FOUL!"

descripcionResultado Out =
    "OUT! El bateador ha sido retirado."

descripcionResultado Sencillo =
    "HIT SENCILLO!"

descripcionResultado Doble =
    "DOBLE!"

descripcionResultado Triple =
    "TRIPLE!"

descripcionResultado HomeRun =
    "HOME RUN!"


-- ==========================================
-- MOSTRAR DECISION DEL BATEADOR
-- ==========================================

mostrarDecision :: DecisionBateador -> String
mostrarDecision (Swing SwingAlto) =
    "Swing alto"

mostrarDecision (Swing SwingMedio) =
    "Swing medio"

mostrarDecision (Swing SwingBajo) =
    "Swing bajo"

mostrarDecision NoSwing =
    "No hacer swing"

mostrarDecision UsarHabilidad =
    "Activar habilidad"


-- ==========================================
-- MOSTRAR RESULTADO DEL LANZAMIENTO
-- ==========================================

mostrarInforme :: EstadoJuego
               -> LanzamientoPendiente
               -> Maybe DecisionBateador
               -> InformeLanzamiento
               -> EstadoJuego
               -> IO ()

mostrarInforme anterior pendiente decision informe nuevo = do

    limpiarPantalla

    separador

    putStrLn "             RESULTADO DE LA JUGADA"

    separador

    putStrLn ""

    putStrLn
        ("Pitcher: "
        ++ nombrePitcher (pitcherActual anterior))

    case bateadorActual anterior of

        Nothing ->
            return ()

        Just bateador ->
            putStrLn
                ("Bateador: "
                ++ nombreBateador bateador)

    putStrLn ""

    putStrLn
        ("Lanzamiento: "
        ++ show (tipoPendiente pendiente))

    putStrLn
        ("Zona real: "
        ++ mostrarZona (zonaPendiente pendiente))

    case decision of

        Nothing ->
            return ()

        Just accion ->
            putStrLn
                ("Decision: "
                ++ mostrarDecision accion)

    separadorPequeno

    putStrLn ""

    putStrLn
        (descripcionResultado
            (resultadoLanzamiento informe))

    case eventoTurno informe of

        ContinuaTurno ->
            return ()

        Ponche ->
            putStrLn "PONCHE! Tercer strike."

        Boleto ->
            putStrLn "BASE POR BOLAS!"

        TurnoCompletado ->
            return ()

    when (carrerasAnotadas informe > 0) $ do

        putStrLn ""

        putStrLn
            ("CARRERAS ANOTADAS: "
            ++ show (carrerasAnotadas informe))

    putStrLn ""

    mostrarMarcador nuevo

    mostrarDiamante nuevo

    mostrarConteo nuevo

    mostrarCambioInning anterior nuevo


-- ==========================================
-- NOTIFICAR CAMBIO DE INNING
-- ==========================================

mostrarCambioInning :: EstadoJuego
                    -> EstadoJuego
                    -> IO ()

mostrarCambioInning anterior nuevo = do

    let cambio =
            inning anterior /= inning nuevo
            || mitadInning anterior /= mitadInning nuevo

    when cambio $ do

        separador

        putStrLn "         FIN DE LA MITAD DEL INNING"

        putStrLn ""

        putStrLn
            ("Comienza la "
            ++ mostrarMitad (mitadInning nuevo)
            ++ " del inning "
            ++ show (inning nuevo))

        separador


-- ==========================================
-- TURNO OFENSIVO DEL HUMANO
-- ==========================================

turnoBateoHumano :: EstadoJuego -> IO (Maybe EstadoJuego)
turnoBateoHumano estado = do

    -- La CPU selecciona su lanzamiento y puede
    -- activar previamente su habilidad defensiva.

    let (pendiente, estadoPreparado) =
            runState
                prepararLanzamientoCPU
                estado

    case pendiente of

        Nothing -> do

            putStrLn
                "Error: no se pudo preparar el lanzamiento."

            return Nothing

        Just lanzamiento -> do

            -- El jugador recibe la informacion
            -- correspondiente y decide como batear.

            (decision, estadoDecision) <-
                menuBateo
                    estadoPreparado
                    lanzamiento

            -- Se resuelve exactamente el mismo
            -- lanzamiento que habia sido preparado.

            let (informe, nuevoEstado) =
                    runState
                        (resolverBateoHumano
                            lanzamiento
                            decision)
                        estadoDecision

            case informe of

                Nothing -> do

                    putStrLn
                        "Error: no se pudo resolver el bateo."

                    return Nothing

                Just resultado -> do

                    mostrarInforme
                        estadoDecision
                        lanzamiento
                        (Just decision)
                        resultado
                        nuevoEstado

                    pausar

                    return (Just nuevoEstado)


-- ==========================================
-- TURNO DEFENSIVO DEL HUMANO
-- ==========================================

turnoPicheoHumano :: EstadoJuego -> IO (Maybe EstadoJuego)
turnoPicheoHumano estado = do

    -- El usuario selecciona su lanzamiento.
    -- Puede utilizar su habilidad previamente.

    (lanzamiento, zona, estadoDecision) <-
        menuPicheo estado

    -- Se genera la lectura que recibira la CPU.

    let (pendiente, estadoPreparado) =
            runState
                (prepararLanzamientoHumano
                    lanzamiento zona)
                estadoDecision

    case pendiente of

        Nothing -> do

            putStrLn
                "Error: no se pudo preparar el lanzamiento."

            return Nothing

        Just lanzamientoPendiente -> do

            -- La CPU decide si activa su habilidad,
            -- si hace swing y en que zona.

            let (informe, nuevoEstado) =
                    runState
                        (resolverBateoCPU
                            lanzamientoPendiente)
                        estadoPreparado

            case informe of

                Nothing -> do

                    putStrLn
                        "Error: no se pudo resolver el bateo rival."

                    return Nothing

                Just resultado -> do

                    mostrarInforme
                        estadoPreparado
                        lanzamientoPendiente
                        Nothing
                        resultado
                        nuevoEstado

                    pausar

                    return (Just nuevoEstado)


-- ==========================================
-- BUCLE PRINCIPAL DEL PARTIDO
-- ==========================================

-- El bucle interactivo utiliza recursividad.
-- Cada iteracion recibe un nuevo EstadoJuego.
--
-- La interfaz no modifica directamente los
-- campos del estado. Todas las transformaciones
-- se realizan mediante Juego.hs.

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


-- ==========================================
-- MOSTRAR FIN DEL PARTIDO
-- ==========================================

mostrarFinPartido :: EstadoJuego -> IO ()
mostrarFinPartido estado = do

    limpiarPantalla

    separador

    putStrLn "                  FIN DEL PARTIDO"

    separador

    mostrarMarcador estado

    putStrLn ""

    case ganadorPartido estado of

        Nothing ->

            putStrLn "No se pudo determinar un ganador."

        Just Humano -> do

            separador

            putStrLn "                   VICTORIA!"

            putStrLn
                ("Ganador: "
                ++ nombreEquipo (equipoHumano estado))

            putStrLn
                "Has derrotado al equipo rival."

            separador

        Just Computadora -> do

            separador

            putStrLn "                   DERROTA"

            putStrLn
                ("Ganador: "
                ++ nombreEquipo (equipoCPU estado))

            putStrLn
                "El equipo rival ha ganado el partido."

            separador

    putStrLn ""

    putStrLn
        ("Innings disputados: "
        ++ show (inning estado))

    putStrLn
        ("Lanzamientos totales: "
        ++ show (length (historial estado)))

    putStrLn
        ("Dificultad: "
        ++ show (dificultad estado))

    separador

    pausar
