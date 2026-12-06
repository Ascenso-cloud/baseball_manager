
module Tipos where

-- ==========================================
-- TIPOS BASICOS DEL JUEGO
-- ==========================================

-- Zonas de lanzamiento
data Zona = Alta | Media | Baja | Fuera
    deriving (Show, Eq)

-- Tipos de lanzamiento
data Lanzamiento = Recta | Curva | Slider
    deriving (Show, Eq)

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
data MitadInning = AltaInning | BajaInning
    deriving (Show, Eq)

-- Decisiones del bateador
data DecisionBateador
    = Swing Zona
    | NoSwing
    | UsarHabilidad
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


-- ==========================================
-- JUGADORES
-- ==========================================

-- Bateadores
data Bateador = Bateador
    { nombreBateador    :: String
    , contacto          :: Int
    , poder             :: Int
    , habilidadBateador :: Maybe HabilidadBateador
    } deriving (Show, Eq)

-- Pitchers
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

    -- Posicion actual en cada lineup
    , indiceBateadorHumano :: Int
    , indiceBateadorCPU :: Int

    -- Control de habilidades de bateadores
    , habilidadBateadorUsadaHumano :: Bool
    , habilidadBateadorUsadaCPU :: Bool

    -- Control de habilidades de pitchers
    , habilidadPitcherUsadaHumano :: Bool
    , habilidadPitcherUsadaCPU :: Bool

    -- Historial de resultados
    , historial :: [Resultado]

    -- Semilla del generador pseudoaleatorio
    , semilla :: Int
    } deriving (Show, Eq)
