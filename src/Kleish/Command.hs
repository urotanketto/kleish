module Kleish.Command (Command (..), parseCommand) where

data Command = Command String [String]
  deriving (Eq, Show)

parseCommand :: String -> Maybe Command
parseCommand input =
  case words input of
    [] -> Nothing
    name : args -> Just (Command name args)
