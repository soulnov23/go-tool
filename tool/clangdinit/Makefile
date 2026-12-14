include ../../Inc.mk

SRC := ./
BIN := $(GO_INSTALL_DIR)/clangdinit

all:
	$(CGO) go build $(GO_BUILD_FLAGS) -ldflags "$(VERSION_LDFLAGS)" -o $(BIN) $(SRC)

debug:
	$(CGO) go build $(GO_BUILD_FLAGS) -ldflags "$(VERSION_LDFLAGS)" -gcflags "$(DEBUG_GCFLAGS)" -o $(BIN) $(SRC)

release:
	$(CGO) go build $(GO_BUILD_FLAGS) -ldflags "$(VERSION_LDFLAGS) $(RELEASE_LDFLAGS)" -o $(BIN) $(SRC)

.PHONY: all debug release

.DEFAULT_GOAL := all
