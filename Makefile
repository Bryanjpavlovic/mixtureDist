SHELL=bash
COMP ?= $(CXX)
CCOMP ?= $(CC)
PREFIX ?=/usr/local
FLAGS=-std=c++11 --std=gnu++11 -fPIC -D_REENTRANT -O3
IFLAGS=-I$(PREFIX)/include
LFLAGS=-L$(PREFIX)/lib
ifeq ($(findstring cellbouncer, ${CONDA_PREFIX}), cellbouncer)
	IFLAGS += -I${CONDA_PREFIX}/include
	LFLAGS += -L${CONDA_PREFIX}/lib
endif
all: lib/libmixturedist.so lib/libmixturedist.a

OBJS=build/functions.o build/cdflib.o build/incbeta.o build/asa152.o

.PHONY: all install clean

$(OBJS) build/mixtureModel.o build/mixtureDist.o: | build
lib/libmixturedist.so lib/libmixturedist.a: | lib

build lib:
	mkdir -p "$@"

lib/libmixturedist.so: build/mixtureModel.o build/mixtureDist.o $(OBJS)
	$(CCOMP) $(IFLAGS) $(LFLAGS) -shared -o lib/libmixturedist.so $(OBJS) build/mixtureDist.o build/mixtureModel.o -lstdc++

lib/libmixturedist.a: build/mixtureModel.o build/mixtureDist.o $(OBJS)
	$(AR) rcs lib/libmixturedist.a build/mixtureModel.o build/mixtureDist.o $(OBJS)

build/mixtureModel.o: src/mixtureModel.cpp src/mixtureModel.h src/mixtureDist.h build/mixtureDist.o
	$(COMP) $(FLAGS) $(IFLAGS) -c src/mixtureModel.cpp -o build/mixtureModel.o

build/mixtureDist.o: src/mixtureDist.cpp src/mixtureDist.h src/functions.h build/functions.o
	$(COMP) $(FLAGS) $(IFLAGS) -c src/mixtureDist.cpp -o build/mixtureDist.o

build/functions.o: src/functions.cpp src/functions.h src/incbeta/incbeta.h src/cdflib/cdflib.h src/asa152/asa152.h
	$(COMP) $(FLAGS) $(IFLAGS) -c src/functions.cpp -o build/functions.o

build/cdflib.o: src/cdflib/cdflib.c src/cdflib/cdflib.h
	$(CCOMP) -fPIC -c src/cdflib/cdflib.c -o build/cdflib.o

build/asa152.o: src/asa152/asa152.c src/asa152/asa152.h
	$(CCOMP) -fPIC -c src/asa152/asa152.c -o build/asa152.o 

build/incbeta.o: src/incbeta/incbeta.c src/incbeta/incbeta.h
	$(CCOMP) -Wall -Wshadow -O2 -fPIC -D_REENTRANT -c src/incbeta/incbeta.c -o build/incbeta.o

clean:
	rm -f build/*.o lib/*.so lib/*.a

install: all | $(PREFIX)/lib $(PREFIX)/include/mixtureDist
	cp lib/*.so "$(PREFIX)/lib/"
	cp lib/*.a "$(PREFIX)/lib/"
	cp src/*.h "$(PREFIX)/include/mixtureDist/"

$(PREFIX)/lib:
	mkdir -p "$(PREFIX)/lib"

$(PREFIX)/include/mixtureDist:
	mkdir -p "$(PREFIX)/include/mixtureDist"
