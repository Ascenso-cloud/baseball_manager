
module Equipos where

import Tipos

-- ==========================================
-- FUNCIONES AUXILIARES
-- ==========================================

-- Crear un bateador
crearBateador :: String -> Int -> Int -> Maybe HabilidadBateador -> Bateador
crearBateador nombre cont pot hab =
    Bateador nombre cont pot hab

-- Crear un pitcher
crearPitcher :: String -> Int -> Int -> Maybe HabilidadPitcher -> Pitcher
crearPitcher nombre vel calidad hab =
    Pitcher nombre vel calidad hab


-- ==========================================
-- 1. LOS COCODRILOS
-- Especialidad: dominio del picheo
-- ==========================================

cocodrilos :: Equipo
cocodrilos = Equipo
    { nombreEquipo = "Los Cocodrilos"

    , lineup =
        [ crearBateador "Kaito" 57 48 Nothing
        , crearBateador "Malik" 54 55 Nothing
        , crearBateador "Enzo" 62 61 Nothing
        , crearBateador "Idris" 50 58 Nothing
        , crearBateador "Thiago" 59 45 Nothing
        , crearBateador "Zaire" 52 52 Nothing
        , crearBateador "Kenji" 48 43 Nothing
        , crearBateador "Soren" 46 39 Nothing
        , crearBateador "Zuko" 44 47 Nothing
        ]

    , pitcher =
        crearPitcher "Yordan" 96 97 (Just MordidaDeAcero)
    }


-- ==========================================
-- 2. LOS INHUMANOS
-- Especialidad: poder ofensivo
-- ==========================================

inhumanos :: Equipo
inhumanos = Equipo
    { nombreEquipo = "Los Inhumanos"

    , lineup =
        [ crearBateador "Ragnar" 70 78 Nothing
        , crearBateador "Bruno" 76 99 (Just FuerzaSobrehumana)
        , crearBateador "Magnus" 65 94 Nothing
        , crearBateador "Darius" 62 91 Nothing
        , crearBateador "Axel" 68 86 Nothing
        , crearBateador "Tyson" 61 83 Nothing
        , crearBateador "Koa" 58 76 Nothing
        , crearBateador "Balthazar" 55 72 Nothing
        , crearBateador "Draven" 60 80 Nothing
        ]

    , pitcher =
        crearPitcher "Esteban" 82 75 Nothing
    }


-- ==========================================
-- 3. LOS CODIFICADORES
-- Especialidad: talento ofensivo concentrado
-- ==========================================

codificadores :: Equipo
codificadores = Equipo
    { nombreEquipo = "Los Codificadores"

    , lineup =
        [ crearBateador "Akira" 94 82 Nothing
        , crearBateador "Neo" 98 91 (Just PrediccionAbsoluta)
        , crearBateador "Dante" 92 85 Nothing
        , crearBateador "Leon" 60 57 Nothing
        , crearBateador "Hiro" 56 49 Nothing
        , crearBateador "Ezio" 53 45 Nothing
        , crearBateador "Axl" 49 42 Nothing
        , crearBateador "Nox" 42 38 Nothing
        , crearBateador "Josue" 35 32 Nothing
        ]

    , pitcher =
        crearPitcher "Ricardo" 78 80 Nothing
    }


-- ==========================================
-- 4. ESTRELLAS
-- Especialidad: contacto y consistencia
-- ==========================================

estrellas :: Equipo
estrellas = Equipo
    { nombreEquipo = "Estrellas"

    , lineup =
        [ crearBateador "Lorenzo" 91 48 Nothing
        , crearBateador "Mateo" 96 58 (Just ContactoCelestial)
        , crearBateador "Kai" 93 52 Nothing
        , crearBateador "Emil" 90 45 Nothing
        , crearBateador "Noam" 88 43 Nothing
        , crearBateador "Milan" 86 50 Nothing
        , crearBateador "Elian" 84 40 Nothing
        , crearBateador "Luka" 82 46 Nothing
        , crearBateador "Nadir" 80 42 Nothing
        ]

    , pitcher =
        crearPitcher "Julian" 73 76 Nothing
    }


-- ==========================================
-- 5. LOS PEREGRINOS
-- Especialidad: equilibrio y profundidad
-- ==========================================

peregrinos :: Equipo
peregrinos = Equipo
    { nombreEquipo = "Los Peregrinos"

    , lineup =
        [ crearBateador "Adrian" 78 66 Nothing
        , crearBateador "Cassian" 76 61 Nothing
        , crearBateador "Elio" 82 68 Nothing
        , crearBateador "Rafael" 74 64 Nothing
        , crearBateador "Kenzo" 73 59 Nothing
        , crearBateador "Lucian" 80 63 Nothing
        , crearBateador "Mika" 70 57 Nothing
        , crearBateador "Sacha" 72 62 Nothing
        , crearBateador "Iker" 75 55 Nothing
        ]

    , pitcher =
        crearPitcher "Elias" 84 91 (Just CuentaCero)
    }


-- ==========================================
-- LISTA DE EQUIPOS DISPONIBLES
-- ==========================================

equiposDisponibles :: [Equipo]
equiposDisponibles =
    [ cocodrilos
    , inhumanos
    , codificadores
    , estrellas
    , peregrinos
    ]


-- ==========================================
-- BUSCAR EQUIPO POR NOMBRE
-- ==========================================

buscarEquipo :: String -> Maybe Equipo
buscarEquipo nombre =
    case [e | e <- equiposDisponibles,
              nombreEquipo e == nombre] of
        (e:_) -> Just e
        []    -> Nothing
