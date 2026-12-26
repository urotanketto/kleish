module Kleish (run) where

import Control.Monad (unless)
import System.IO (isEOF)

run :: IO ()
run = do
  eof <- isEOF
  unless eof $ do
    line <- getLine
    putStrLn line
    run
