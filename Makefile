.PHONY: build install test tidy fmt lint llms check

build:
	go build ./...

# A library has no binary. Other modules depend on it through go.mod.
install:
	@echo "moon-kit is a library: nothing to install. Use: go get github.com/mad01/moon-kit@latest"

test:
	go test ./...

tidy:
	go mod tidy

fmt:
	golines -m 100 --base-formatter=gofumpt --no-reformat-tags -w .

lint:
	golangci-lint run ./...

llms:
	@./.github/scripts/llms-check.sh

# The gate: a change is done when this passes after the last edit.
check: build test lint llms
