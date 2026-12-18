CC = gcc
CFLAGS ?= -O2 -Wall -Wextra -std=c99
SOURCES := $(wildcard zocker/src/*.c)
HEADERS := $(wildcard zocker/src/*.h)
TARGET := build/zocker

.PHONY: all check-source clean
all: $(TARGET)

check-source:
	@test -f zocker/src/main.c || { \
		echo "Source submodule is missing. Run: git submodule update --init --recursive" >&2; \
		exit 1; \
	}

$(TARGET): $(SOURCES) $(HEADERS) Makefile | check-source
	@test "$$(uname -s)" = Linux || { echo "Zocker requires Linux; build in a Linux VM or host." >&2; exit 1; }
	mkdir -p build
	$(CC) $(CPPFLAGS) $(CFLAGS) $(SOURCES) $(LDFLAGS) $(LDLIBS) -o $@

clean:
	rm -f $(TARGET)
