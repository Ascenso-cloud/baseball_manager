
module Bases where

import Tipos

-- ==========================================
-- FUNCIONES AUXILIARES
-- ==========================================

-- Convierte un Bool en una cantidad numerica.
boolAInt :: Bool -> Int
boolAInt True  = 1
boolAInt False = 0

-- Cuenta los corredores que hay en las bases.
contarCorredores :: (Bool, Bool, Bool) -> Int
contarCorredores (primera, segunda, tercera) =
    boolAInt primera +
    boolAInt segunda +
    boolAInt tercera


-- ==========================================
-- REGISTRAR UN OUT
-- ==========================================

registrarOut :: EstadoJuego -> EstadoJuego
registrarOut estado =
    estado
        { outs = min 3 (outs estado + 1)
        }


-- ==========================================
-- HIT SENCILLO
-- ==========================================

aplicarSencillo :: EstadoJuego -> (EstadoJuego, Int)
aplicarSencillo estado =
    let (primera, segunda, tercera) = bases estado

        carreras = boolAInt tercera

        nuevasBases = (True, primera, segunda)

        nuevoEstado = estado
            { bases = nuevasBases
            }

    in (nuevoEstado, carreras)


-- ==========================================
-- HIT DOBLE
-- ==========================================

aplicarDoble :: EstadoJuego -> (EstadoJuego, Int)
aplicarDoble estado =
    let (primera, segunda, tercera) = bases estado

        carreras = boolAInt segunda + boolAInt tercera

        nuevasBases = (False, True, primera)

        nuevoEstado = estado
            { bases = nuevasBases
            }

    in (nuevoEstado, carreras)


-- ==========================================
-- HIT TRIPLE
-- ==========================================

aplicarTriple :: EstadoJuego -> (EstadoJuego, Int)
aplicarTriple estado =
    let corredores = contarCorredores (bases estado)

        nuevasBases = (False, False, True)

        nuevoEstado = estado
            { bases = nuevasBases
            }

    in (nuevoEstado, corredores)


-- ==========================================
-- HOME RUN
-- ==========================================

aplicarHomeRun :: EstadoJuego -> (EstadoJuego, Int)
aplicarHomeRun estado =
    let corredores = contarCorredores (bases estado)

        carreras = corredores + 1

        nuevasBases = (False, False, False)

        nuevoEstado = estado
            { bases = nuevasBases
            }

    in (nuevoEstado, carreras)


-- ==========================================
-- BOLETO (BASE POR BOLAS)
-- ==========================================

avanzarPorBoleto :: EstadoJuego -> (EstadoJuego, Int)
avanzarPorBoleto estado =
    let (primera, segunda, tercera) = bases estado

        -- Solo se anota una carrera si las bases
        -- estaban completamente llenas.
        carreras =
            if primera && segunda && tercera
                then 1
                else 0

        -- Los corredores avanzan solamente
        -- cuando estan obligados.
        nuevasBases =
            ( True
            , primera || segunda
            , tercera || (primera && segunda)
            )

        nuevoEstado = estado
            { bases = nuevasBases
            }

    in (nuevoEstado, carreras)


-- ==========================================
-- PROCESAR RESULTADO DEL BATEADOR
-- ==========================================

avanzarBases :: Resultado -> EstadoJuego -> (EstadoJuego, Int)
avanzarBases resultado estado =
    case resultado of

        Sencillo ->
            aplicarSencillo estado

        Doble ->
            aplicarDoble estado

        Triple ->
            aplicarTriple estado

        HomeRun ->
            aplicarHomeRun estado

        Out ->
            (registrarOut estado, 0)

        _ ->
            (estado, 0)
