# Kleish

**Small by design. Composed by arrows.**

Kleish is a minimal, composable Unix shell written in Haskell.

The name is a play on *Kleisli* and *sh*. A Kleisli arrow is a function
whose result comes with an effect, and Kleisli composition joins such
functions end to end. A shell pipeline does the same with commands.

## Philosophy

Kleish aims to provide a small, dependable core that runs commands and
connects them, and leaves everything else to the tools users choose.

As their needs change, users should be able to add, replace, or remove
tools for prompts, completion, and history search without modifying
Kleish itself.

## Design Principles

Five principles guide the development of Kleish.

- **Minimalism** -- Keep the core focused on parsing command lines,
  expanding words, and running and connecting processes.
- **Composability** -- Treat commands as parts to be joined, and make it
  easy for users to combine Kleish with the tools they already use.
- **Explicit effects** -- Keep parsing and expansion as pure functions,
  and confine process and file operations to a thin, visible boundary.
- **Transparency** -- Make it possible to trace how a command line
  becomes tokens, a syntax tree, expanded words, and finally processes.
- **Independence** -- Keep Kleish usable on its own. Running commands,
  pipelines, and scripts should require no plugins or helper services.

## What belongs in the core?

When considering a new feature, ask which parts require knowledge of the
shell's state and which parts users might want to replace.

Consider completion. Only the shell knows how a half-typed command line
parses: which word is being completed, and whether it stands where a
command or an argument is expected. Kleish should make that context
available to external tools. Users can then choose between prefix
matching and fuzzy matching without either algorithm becoming part of
the shell core.

## Development Status

Kleish is in the early stages of development. The principles and example
above describe the intended design.

The initial goal is a minimal working shell that reads a line, runs a
command, and waits for it to finish. Pipelines, redirection, expansion,
and job control come after that.

POSIX sh serves as a reference rather than a strict compatibility target.

## License

Kleish is licensed under the [MIT License](LICENSE).
