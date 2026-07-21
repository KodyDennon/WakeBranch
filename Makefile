.PHONY: all build test format lint install assets clean

all: test build

build:
	./scripts/build-app.sh

test:
	./scripts/test.sh

format:
	swift format --in-place --recursive Sources Tests Package.swift

lint:
	swift format lint --strict --recursive Sources Tests Package.swift

install:
	./scripts/install.sh

assets:
	./scripts/generate-assets.sh

clean:
	swift package clean
	rm -rf build
