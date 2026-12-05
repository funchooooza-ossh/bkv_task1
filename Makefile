.PHONY: build-fltk fluid-compile compile run clean

FLTK_CONFIG ?= $(CURDIR)/assets/fltk/install/bin/fltk-config
FLUID       ?= $(CURDIR)/assets/fltk/install/bin/fluid
CXX         := g++
CXXFLAGS    := -std=c++17 -Wall -Wextra -Wpedantic -I. -Isrc $(shell $(FLTK_CONFIG) --cxxflags)
LDFLAGS     := $(shell $(FLTK_CONFIG) --ldflags)

TARGET      := bin/clock
SRCS        := src/ui.cxx

build-fltk:
	bash scripts/build_fltk.sh

fluid-compile: src/ui.fl
	$(FLUID) -c src/ui.fl
	mv -f ui.cxx ui.h src/

compile: fluid-compile
	mkdir -p bin
	$(CXX) $(CXXFLAGS) $(SRCS) $(LDFLAGS) -o $(TARGET)

run: compile
	./$(TARGET)

clean:
	rm -rf bin
	rm -f src/ui.cxx src/ui.h
