BLOOD ?= blood
CLIP ?= clip
PACKAGE_ENTRY ?= bloody_web_clipper.main

.DEFAULT_GOAL := all
.PHONY: all help version check test lint build clean

all: check test build

help:
	@printf '%s\n' \
	  'Development commands:' \
	  '  make check    Typecheck and check ownership' \
	  '  make test     Run the Blood test suite' \
	  '  make lint     Run Blood lint using blood-lint.json' \
	  '  make build    Build ./clip' \
	  '  make          Run check, test, and build' \
	  '  make clean    Remove the built CLI binary' \
	  '  make version  Show the Blood toolchain version'

version:
	$(BLOOD) --version

check:
	$(BLOOD) check

test:
	$(BLOOD) test

lint:
	$(BLOOD) lint

build:
	$(BLOOD) build $(PACKAGE_ENTRY) -o $(CLIP)

clean:
	rm -f $(CLIP)
