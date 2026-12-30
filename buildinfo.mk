# Build metadata, injected into the github.com/mad01/moon-kit/buildinfo
# package at link time. That package comes in as a module dependency; -X sets
# it by import path, so it works from the module cache too.
#
# Nothing in this repo includes this file: moon-kit builds no binary. A repo
# that builds one copies it. Set COMPONENT (the name the component's release
# tags are prefixed with), include the copy from the Makefile, then link with
# the flags:
#
#     COMPONENT := moondb
#     include ../../buildinfo.mk
#
#     build:
#     	go build -ldflags "$(BUILDINFO_LDFLAGS)" -o $(BIN) ./cmd/moondb
#
# A repo that ships one tool tags plain vX.Y.Z. Its copy drops the COMPONENT
# check and matches 'v*' in GIT_TAG.
#
# Every git command falls back to an empty value outside a checkout, so a build
# from `git archive` output still links.

ifndef COMPONENT
$(error COMPONENT must be set before including buildinfo.mk)
endif

BUILDINFO_PKG := github.com/mad01/moon-kit/buildinfo

GIT_COMMIT := $(shell git rev-parse --short HEAD 2>/dev/null || echo "dev")
GIT_SHA    := $(shell git rev-parse HEAD 2>/dev/null)
GIT_TAG    := $(shell git describe --tags --match '$(COMPONENT)/v*' --abbrev=0 2>/dev/null)
BUILD_TIME := $(shell date -u +%Y-%m-%dT%H:%M:%SZ)

BUILDINFO_LDFLAGS := -X $(BUILDINFO_PKG).Version=$(GIT_COMMIT) \
                     -X $(BUILDINFO_PKG).Commit=$(GIT_SHA) \
                     -X $(BUILDINFO_PKG).Tag=$(GIT_TAG) \
                     -X $(BUILDINFO_PKG).BuildTime=$(BUILD_TIME)
