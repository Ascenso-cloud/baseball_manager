
module Equipos where

import Tipos

-- ==========================================
-- FUNCIONES AUXILIARES
-- ==========================================

-- Crear un bateador: nombre, contacto, poder,
-- ojo y habilidad especial.
crearBateador :: String -> Int -> Int -> Int -> Maybe HabilidadBateador -> Bateador
crearBateador nombre cont pot ojoBat hab =
    Bateador nombre cont pot ojoBat hab

-- Crear un pitcher: nombre, velocidad,
-- calidad y habilidad especial.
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
        [ crearBateador "Kaito"   57 48 78 Nothing
        , crearBateador "Malik"   54 55 68 Nothing
        , crearBateador "Enzo"    62 61 75 Nothing
        , crearBateador "Idris"   50 58 58 Nothing
        , crearBateador "Thiago"  59 45 80 Nothing
        , crearBateador "Zaire"   52 52 65 Nothing
        , crearBateador "Kenji"   48 43 89 Nothing
        , crearBateador "Soren"   46 39 55 Nothing
        , crearBateador "Zuko"    44 47 62 Nothing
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
        [ crearBateador "Ragnar"    70 78 65 Nothing
        , crearBateador "Bruno"     76 99 48 (Just FuerzaSobrehumana)
        , crearBateador "Magnus"    65 94 35 Nothing
        , crearBateador "Darius"    62 91 54 Nothing
        , crearBateador "Axel"      68 86 72 Nothing
        , crearBateador "Tyson"     61 83 46 Nothing
        , crearBateador "Koa"       58 76 58 Nothing
        , crearBateador "Balthazar" 55 72 40 Nothing
        , crearBateador "Draven"    60 80 63 Nothing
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
        [ crearBateador "Akira" 94 82 82 Nothing
        , crearBateador "Neo"   98 91 96 (Just PrediccionAbsoluta)
        , crearBateador "Dante" 92 85 90 Nothing
        , crearBateador "Leon"  60 57 68 Nothing
        , crearBateador "Hiro"  56 49 56 Nothing
        , crearBateador "Ezio"  53 45 74 Nothing
        , crearBateador "Axl"   49 42 48 Nothing
        , crearBateador "Nox"   42 38 39 Nothing
        , crearBateador "Josue" 35 32 22 Nothing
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
        [ crearBateador "Lorenzo" 91 48 76 Nothing
        , crearBateador "Mateo"   96 58 87 (Just ContactoCelestial)
        , crearBateador "Kai"     93 52 72 Nothing
        , crearBateador "Emil"    90 45 68 Nothing
        , crearBateador "Noam"    88 43 81 Nothing
        , crearBateador "Milan"   86 50 64 Nothing
        , crearBateador "Elian"   84 40 78 Nothing
        , crearBateador "Luka"    82 46 59 Nothing
        , crearBateador "Nadir"   80 42 70 Nothing
        ]

    , pitcher =
        crearPitcher "Julian" 73 76 Nothing
    }


-- ==========================================
-- 5. LOS PEREGRINOS
-- Especialidad: disciplina y equilibrio
-- ==========================================

peregrinos :: Equipo
peregrinos = Equipo
    { nombreEquipo = "Los Peregrinos"

    , lineup =
        [ crearBateador "Adrian"  78 66 88 Nothing
        , crearBateador "Cassian" 76 61 85 Nothing
        , crearBateador "Elio"    82 68 91 Nothing
        , crearBateador "Rafael"  74 64 79 Nothing
        , crearBateador "Kenzo"   73 59 83 Nothing
        , crearBateador "Lucian"  80 63 90 Nothing
        , crearBateador "Mika"    70 57 76 Nothing
        , crearBateador "Sacha"   72 62 86 Nothing
        , crearBateador "Iker"    75 55 82 Nothing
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
