module Kleish (run) where

run :: IO ()
run = do
  line <- getLine
  putStrLn line
