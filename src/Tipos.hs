
module Tipos where

-- ==========================================
-- TIPOS BASICOS DEL JUEGO
-- ==========================================

-- Zonas disponibles para el pitcher
data Zona
    = FueraArriba
    | Alta
    | Media
    | Baja
    | FueraAbajo
    deriving (Show, Eq, Enum, Bounded)

-- Zonas disponibles para el swing del bateador
data ZonaSwing
    = SwingAlto
    | SwingMedio
    | SwingBajo
    deriving (Show, Eq, Enum, Bounded)

-- Tipos de lanzamiento
data Lanzamiento
    = Recta
    | Curva
    | Slider
    deriving (Show, Eq)

-- Pistas aproximadas sobre el lanzamiento
data LecturaLanzamiento
    = BastanteAlta
    | LigeramenteAlta
    | Centrada
    | LigeramenteBaja
    | BastanteBaja
    deriving (Show, Eq, Enum, Bounded)

-- Resultados posibles de un lanzamiento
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

-- Mitad del inning
data MitadInning
    = AltaInning
    | BajaInning
    deriving (Show, Eq)

-- Decisiones del bateador
data DecisionBateador
    = Swing ZonaSwing
    | NoSwing
    | UsarHabilidad
    deriving (Show, Eq)

-- Identifica a los participantes del partido
data Participante
    = Humano
    | Computadora
    deriving (Show, Eq)


-- ==========================================
-- DIFICULTAD DE LA CPU
-- ==========================================

data Dificultad
    = Facil
    | Normal
    | Dificil
    deriving (Show, Eq)


-- ==========================================
-- HABILIDADES ESPECIALES
-- ==========================================

-- Habilidades de los bateadores
data HabilidadBateador
    = FuerzaSobrehumana
    | PrediccionAbsoluta
    | ContactoCelestial
    deriving (Show, Eq)

-- Habilidades de los pitchers
data HabilidadPitcher
    = MordidaDeAcero
    | CuentaCero
    deriving (Show, Eq)

-- Informacion disponible para el bateador
-- antes de tomar su decision.
data InformacionLanzamiento
    = LecturaNormal Lanzamiento LecturaLanzamiento
    | LecturaExacta Lanzamiento Zona
    deriving (Show, Eq)


-- ==========================================
-- JUGADORES
-- ==========================================

-- Bateadores
-- Todos los atributos tienen valores de 0 a 100.
data Bateador = Bateador
    { nombreBateador    :: String
    , contacto          :: Int
    , poder             :: Int
    , ojo               :: Int
    , habilidadBateador :: Maybe HabilidadBateador
    } deriving (Show, Eq)

-- Pitchers
-- Todos los atributos tienen valores de 0 a 100.
data Pitcher = Pitcher
    { nombrePitcher        :: String
    , velocidadLanzamiento :: Int
    , calidadLanzamiento   :: Int
    , habilidadPitcher     :: Maybe HabilidadPitcher
    } deriving (Show, Eq)


-- ==========================================
-- EQUIPOS
-- ==========================================

data Equipo = Equipo
    { nombreEquipo :: String
    , lineup       :: [Bateador]
    , pitcher      :: Pitcher
    } deriving (Show, Eq)


-- ==========================================
-- ESTADO DEL PARTIDO
-- ==========================================

data EstadoJuego = EstadoJuego
    { inning :: Int
    , mitadInning :: MitadInning

    -- Conteo del bateador
    , bolas :: Int
    , strikes :: Int

    -- Situacion defensiva
    , outs :: Int
    , bases :: (Bool, Bool, Bool)

    -- Marcador (humano, CPU)
    , marcador :: (Int, Int)

    -- Equipos participantes
    , equipoHumano :: Equipo
    , equipoCPU :: Equipo

    -- Participante que juega como local
    , equipoLocal :: Participante

    -- Dificultad seleccionada para la CPU
    , dificultad :: Dificultad

    -- Posicion actual en cada lineup
    , indiceBateadorHumano :: Int
    , indiceBateadorCPU :: Int

    -- Control de habilidades usadas por bateadores
    , habilidadBateadorUsadaHumano :: Bool
    , habilidadBateadorUsadaCPU :: Bool

    -- Control de habilidades usadas por pitchers
    , habilidadPitcherUsadaHumano :: Bool
    , habilidadPitcherUsadaCPU :: Bool

    -- Habilidades ofensivas actualmente activas
    , habilidadBateadorActivaHumano :: Maybe HabilidadBateador
    , habilidadBateadorActivaCPU :: Maybe HabilidadBateador

    -- Habilidades defensivas actualmente activas
    , habilidadPitcherActivaHumano :: Maybe HabilidadPitcher
    , habilidadPitcherActivaCPU :: Maybe HabilidadPitcher

    -- Historial de resultados de los lanzamientos
    , historial :: [Resultado]

    -- Historial de decisiones ofensivas del humano
    , historialSwingsHumano :: [DecisionBateador]

    -- Historial de zonas de lanzamiento del humano
    , historialZonasHumano :: [Zona]

    -- Historial de tipos de lanzamiento del humano
    , historialLanzamientosHumano :: [Lanzamiento]

    -- Semilla del generador pseudoaleatorio
    , semilla :: Int
    } deriving (Show, Eq)
