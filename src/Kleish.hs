module Kleish (run) where

import Control.Monad (when)
import Data.Traversable (for)
import Kleish.Command (Command (..), parseCommand)
import System.Exit (ExitCode (..))
import System.IO (hFlush, hIsTerminalDevice, hPutStr, hPutStrLn, isEOF, stderr, stdin)
import System.IO.Error (isDoesNotExistError, isPermissionError, tryIOError)
import System.Process (spawnProcess, waitForProcess)

newtype ShellState = ShellState
  { lastStatus :: ExitCode
  }
  deriving (Eq, Show)

initialState :: ShellState
initialState = ShellState {lastStatus = ExitSuccess}

updateStatus :: ShellState -> Maybe ExitCode -> ShellState
updateStatus state Nothing = state
updateStatus state (Just status) = state {lastStatus = status}

run :: IO ExitCode
run = do
  inputIsTerminal <- hIsTerminalDevice stdin
  errorIsTerminal <- hIsTerminalDevice stderr
  finalState <- loop (inputIsTerminal && errorIsTerminal) initialState
  pure (lastStatus finalState)

loop :: Bool -> ShellState -> IO ShellState
loop interactive !state = do
  when interactive $ do
    hPutStr stderr "kleish> "
    hFlush stderr

  eof <- isEOF
  if eof
    then do
      when interactive (hPutStrLn stderr "")
      pure state
    else do
      line <- getLine
      result <- for (parseCommand line) execute
      loop interactive (updateStatus state result)

execute :: Command -> IO ExitCode
execute (Command name args) = do
  started <- tryIOError (spawnProcess name args)
  case started of
    Left err
      | isDoesNotExistError err -> reportError 127 err
      | isPermissionError err -> reportError 126 err
      | otherwise -> reportError 1 err
    Right process -> do
      result <- tryIOError (waitForProcess process)
      case result of
        Left err -> reportError 1 err
        -- On Unix, waitForProcess represents signal N as ExitFailure (-N).
        Right (ExitFailure n) | n < 0 -> pure (ExitFailure (128 + abs n))
        Right status -> pure status

reportError :: Int -> IOError -> IO ExitCode
reportError code err = do
  hPutStrLn stderr ("kleish: " ++ show err)
  pure (ExitFailure code)
