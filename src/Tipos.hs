module Tipos where

data Zona = Alta | Media | Baja deriving (Show, Eq)
data Lanzamiento = Recta | Curva | Slider deriving (Show, Eq)
data Resultado = Strike | Bola | Foul | Out | Sencillo | Doble | Triple | HomeRun
  deriving (Show, Eq)

data Habilidad = BateadorEstrella | PitcherEstrella | RoboBase
  deriving (Show, Eq)

data Jugador = Jugador
  { nombre    :: String
  , promedio  :: Double
  , poder     :: Double
  , habilidad :: Maybe Habilidad
  } deriving (Show)

data Equipo = Equipo
  { nombreEquipo :: String
  , lineup       :: [Jugador]
  , pitcher      :: Jugador
  } deriving (Show)

data EstadoJuego = EstadoJuego
  { inning   :: Int
  , bolas    :: Int
  , strikes  :: Int
  , outs     :: Int
  , bases    :: (Bool, Bool, Bool)
  , marcador :: (Int, Int)
  , semilla  :: Int
  } deriving (Show)