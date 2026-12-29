module Kleish (run) where

import Control.Monad (when)
import Data.Foldable (for_)
import Kleish.Command (Command (..), parseCommand)
import System.IO (hFlush, hIsTerminalDevice, hPutStr, hPutStrLn, isEOF, stderr, stdin)
import System.IO.Error (tryIOError)
import System.Process (spawnProcess, waitForProcess)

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
  if eof
    then when interactive (hPutStrLn stderr "")
    else do
      line <- getLine
      for_ (parseCommand line) execute
      loop interactive

execute :: Command -> IO ()
execute (Command name args) = do
  result <- tryIOError $ do
    process <- spawnProcess name args
    waitForProcess process

  case result of
    Left err -> hPutStrLn stderr ("kleish: " ++ show err)
    Right _ -> pure ()
