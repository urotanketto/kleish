module Main (main) where

import Kleish qualified (run)
import System.Exit (exitWith)

main :: IO ()
main = Kleish.run >>= exitWith
