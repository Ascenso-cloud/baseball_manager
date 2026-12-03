module Aleatorio where

siguiente :: Int -> (Double, Int)
siguiente semilla =
  let nueva = (1103515245 * semilla + 12345) `mod` (2^31)
      valor = fromIntegral nueva / fromIntegral (2^31 :: Int)
  in (valor, nueva)

aleatorios :: Int -> [Double]
aleatorios semilla =
  let (v, s') = siguiente semilla
  in v : aleatorios s'