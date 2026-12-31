.PHONY: check build test integration-test lint run

# Cabal commands share dist-newstyle.
.NOTPARALLEL:

check: build test integration-test lint

build:
	cabal build

test:
	cabal test

integration-test: build
	sh test/exit-status.sh

lint:
	hlint app src test

run:
	cabal run exe:kleish
