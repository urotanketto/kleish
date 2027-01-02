module Kleish (run) where

import Control.Monad (guard, when)
import Data.Char (isDigit)
import Data.Traversable (for)
import Kleish.Command (Command (..), parseCommand)
import System.Directory (setCurrentDirectory)
import System.Environment (lookupEnv)
import System.Exit (ExitCode (..))
import System.IO (hFlush, hIsTerminalDevice, hPutStr, hPutStrLn, isEOF, stderr, stdin)
import System.IO.Error (isDoesNotExistError, isPermissionError, tryIOError)
import System.Process (spawnProcess, waitForProcess)
import Text.Read (readMaybe)

newtype ShellState = ShellState
  { lastStatus :: ExitCode
  }
  deriving (Eq, Show)

data LoopControl
  = Continue ShellState
  | Stop ShellState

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
      control <- step interactive state (parseCommand line)
      case control of
        Continue next -> loop interactive next
        Stop final -> pure final

step :: Bool -> ShellState -> Maybe Command -> IO LoopControl
step interactive state (Just (Command "exit" args)) =
  case args of
    [] -> pure (Stop state)
    [arg]
      | Just status <- parseExitStatus arg ->
          pure (Stop (updateStatus state (Just status)))
    _ -> do
      hPutStrLn stderr "kleish: exit: expected no arguments or a decimal status from 0 to 255"
      let next = updateStatus state (Just (ExitFailure 2))
      pure (if interactive then Continue next else Stop next)
step _ state command = do
  result <- for command execute
  pure (Continue (updateStatus state result))

parseExitStatus :: String -> Maybe ExitCode
parseExitStatus arg = do
  guard (all isDigit arg)
  n <- readMaybe arg :: Maybe Integer
  guard (n <= 255)
  pure (if n == 0 then ExitSuccess else ExitFailure (fromInteger n))

execute :: Command -> IO ExitCode
execute (Command "cd" []) = do
  home <- lookupEnv "HOME"
  case home of
    Just path | not (null path) -> changeDirectory path
    _ -> cdError 1 "HOME is unset or empty"
execute (Command "cd" [path]) = changeDirectory path
execute (Command "cd" _) = cdError 2 "expected at most one directory"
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

changeDirectory :: FilePath -> IO ExitCode
changeDirectory path = do
  result <- tryIOError (setCurrentDirectory path)
  case result of
    Left err -> cdError 1 (show err)
    Right () -> pure ExitSuccess

cdError :: Int -> String -> IO ExitCode
cdError code message = do
  hPutStrLn stderr ("kleish: cd: " ++ message)
  pure (ExitFailure code)

reportError :: Int -> IOError -> IO ExitCode
reportError code err = do
  hPutStrLn stderr ("kleish: " ++ show err)
  pure (ExitFailure code)
