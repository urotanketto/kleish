module Kleish (run) where

import Control.Monad (unless, when)
import System.IO (hFlush, hIsTerminalDevice, hPutStr, isEOF, stderr, stdin)

run :: IO ()
run = do
  inputIsTerminal <- hIsTerminalDevice stdin
  errorIsTerminal <- hIsTerminalDevice stderr
  loop (inputIsTerminal && errorIsTerminal)

loop :: Bool -> IO ()
loop interactive = do
  when interactive $ do
    hPutStr stderr "kleish> "
    hFlush stderr

  eof <- isEOF
  unless eof $ do
    line <- getLine
    putStrLn line
    loop interactive
