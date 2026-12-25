.PHONY: check build test lint run

# Cabal commands share dist-newstyle.
.NOTPARALLEL:

check: build test lint

build:
	cabal build

test:
	cabal test

lint:
	hlint app src test

run:
	cabal run exe:kleish
