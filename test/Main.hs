module Main (main) where

import Control.Monad (unless)
import Kleish.Command (Command (..), parseCommand)

main :: IO ()
main = do
  check "ls -la /tmp" (Just (Command "ls" ["-la", "/tmp"]))
  check "pwd" (Just (Command "pwd" []))
  check "  ls  -a  " (Just (Command "ls" ["-a"]))
  check "" Nothing
  check "  " Nothing

check :: String -> Maybe Command -> IO ()
check input expected = do
  let actual = parseCommand input
  unless (actual == expected) $
    fail $
      unlines
        [ "Input:    " ++ show input,
          "Expected: " ++ show expected,
          "Actual:   " ++ show actual
        ]
