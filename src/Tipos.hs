
module Tipos where

-- Zonas en las que se puede realizar un lanzamiento
data Zona = Alta | Media | Baja | Fuera
    deriving (Show, Eq)

-- Tipos de lanzamiento disponibles
data Lanzamiento = Recta | Curva | Slider
    deriving (Show, Eq)

-- Posibles resultados de un lanzamiento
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

-- Habilidades especiales de los jugadores estrella
data Habilidad
    = BateadorEstrella
    | PitcherEstrella
    | RoboBase
    deriving (Show, Eq)

-- Parte del inning que se está jugando
data MitadInning = AltaInning | BajaInning
    deriving (Show, Eq)

-- Decisiones que puede tomar el bateador
data DecisionBateador
    = Swing Zona
    | NoSwing
    | UsarHabilidad
    deriving (Show, Eq)

-- Datos de un jugador
data Jugador = Jugador
    { nombre    :: String
    , promedio  :: Double
    , poder     :: Double
    , habilidad :: Maybe Habilidad
    } deriving (Show)

-- Datos de un equipo
data Equipo = Equipo
    { nombreEquipo :: String
    , lineup       :: [Jugador]
    , pitcher      :: Jugador
    } deriving (Show)

-- Estado completo del partido
data EstadoJuego = EstadoJuego
    { inning              :: Int
    , mitadInning         :: MitadInning
    , bolas               :: Int
    , strikes             :: Int
    , outs                :: Int
    , bases               :: (Bool, Bool, Bool)
    , marcador            :: (Int, Int)
    , equipoHumano        :: Equipo
    , equipoCPU           :: Equipo
    , indiceBateadorHumano :: Int
    , indiceBateadorCPU    :: Int
    , habilidadUsadaHumano :: Bool
    , habilidadUsadaCPU    :: Bool
    , historial           :: [Resultado]
    , semilla             :: Int
    } deriving (Show)
