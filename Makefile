# Makefile — shortcuts for a CMakePresets + CUDA repo
#
# Usage examples:
#   make dev
#   make build CONFIG_PRESET=relwithdebinfo
#   make test_cpu
#   make run APP=vector_add_app CONFIG_PRESET=dev
#   make sanitize APP=vector_add_app CONFIG_PRESET=relwithdebinfo
#   make nsys APP=vector_add_app OUT=report CONFIG_PRESET=relwithdebinfo
#   make ncu APP=bench_vector_add OUT=ncu_report CONFIG_PRESET=relwithdebinfo
#   make clean

SHELL := /usr/bin/env bash
.SHELLFLAGS := -eu -o pipefail -c

.DEFAULT_GOAL := help
.PHONY: help deps configure build rebuild clean \
        dev relwithdebinfo release \
        test test_cpu test_gpu \
        run bench sanitize nsys ncu \
        compile_commands

# ---- Config knobs ----
CONFIG_PRESET ?= dev                 # dev | relwithdebinfo | release-portable
JOBS ?= $(shell nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 8)

# Executables to run/profile/sanitize
APP ?= vector_add_app
BENCH ?= bench_vector_add

# Profiling outputs
OUT ?= report

# If you ever rename build dirs in CMakePresets, update this mapping.
BUILD_DIR := $(shell \
  case "$(CONFIG_PRESET)" in \
    dev) echo "build/dev" ;; \
    relwithdebinfo) echo "build/relwithdebinfo" ;; \
    release-portable) echo "build/release" ;; \
    *) echo "build/$(CONFIG_PRESET)" ;; \
  esac)

# ---- Top-level targets ----

help:
	@echo "Common targets:"
	@echo "  make deps                      # bootstrap vcpkg"
	@echo "  make configure [CONFIG_PRESET=dev|relwithdebinfo|release-portable]"
	@echo "  make build     [CONFIG_PRESET=...] [JOBS=N] [TARGET=cmake-target]"
	@echo "  make dev | relwithdebinfo | release"
	@echo "  make test      [CONFIG_PRESET=...]"
	@echo "  make test_cpu  [CONFIG_PRESET=...]"
	@echo "  make test_gpu  [CONFIG_PRESET=...]"
	@echo "  make run       [CONFIG_PRESET=...] [APP=vector_add_app] [ARGS='...']"
	@echo "  make bench     [CONFIG_PRESET=...] [BENCH=bench_vector_add] [ARGS='...']"
	@echo "  make sanitize  [CONFIG_PRESET=...] [APP=...] [ARGS='...']"
	@echo "  make nsys      [CONFIG_PRESET=...] [APP=...] [OUT=report] [ARGS='...']"
	@echo "  make ncu       [CONFIG_PRESET=...] [APP=...] [OUT=ncu_report] [ARGS='...']"
	@echo "  make clean"

deps:
	@test -x ./external/vcpkg/bootstrap-vcpkg.sh || (echo "Missing external/vcpkg. Did you add the submodule?" && exit 1)
	./external/vcpkg/bootstrap-vcpkg.sh

configure:
	cmake --preset $(CONFIG_PRESET)

# Optional: build a specific CMake target with TARGET=...
build: configure
ifdef TARGET
	cmake --build $(BUILD_DIR) -j $(JOBS) -t $(TARGET)
else
	cmake --build --preset $(CONFIG_PRESET) -j $(JOBS)
endif

rebuild: clean build

clean:
	rm -rf build/dev build/relwithdebinfo build/release build/*

# Convenience aliases
dev:
	@$(MAKE) build CONFIG_PRESET=dev

relwithdebinfo:
	@$(MAKE) build CONFIG_PRESET=relwithdebinfo

release:
	@$(MAKE) build CONFIG_PRESET=release-portable

# ---- Testing ----

test: build
	ctest --test-dir $(BUILD_DIR) --output-on-failure

test_cpu: build
	ctest --test-dir $(BUILD_DIR) -L cpu --output-on-failure

test_gpu: build
	ctest --test-dir $(BUILD_DIR) -L gpu --output-on-failure

# ---- Running ----

run: build
	./$(BUILD_DIR)/$(APP) $(ARGS)

bench: build
	./$(BUILD_DIR)/$(BENCH) $(ARGS)

# ---- CUDA correctness / profiling ----

sanitize: build
	@test -x ./scripts/sanitize_gpu.sh || (echo "Missing scripts/sanitize_gpu.sh" && exit 1)
	./scripts/sanitize_gpu.sh ./$(BUILD_DIR)/$(APP) $(ARGS)

nsys: build
	@test -x ./scripts/profile_nsys.sh || (echo "Missing scripts/profile_nsys.sh" && exit 1)
	./scripts/profile_nsys.sh $(OUT) ./$(BUILD_DIR)/$(APP) $(ARGS)

ncu: build
	@test -x ./scripts/profile_ncu.sh || (echo "Missing scripts/profile_ncu.sh" && exit 1)
	./scripts/profile_ncu.sh $(OUT) ./$(BUILD_DIR)/$(BENCH) $(ARGS)

# ---- Tooling helpers ----

compile_commands: configure
	@# Handy if your editor expects compile_commands.json at repo root:
	@test -f "$(BUILD_DIR)/compile_commands.json" || (echo "No compile_commands.json in $(BUILD_DIR). Did configure succeed?" && exit 1)
	ln -sf "$(BUILD_DIR)/compile_commands.json" ./compile_commands.json
	@echo "Linked ./compile_commands.json -> $(BUILD_DIR)/compile_commands.json"
