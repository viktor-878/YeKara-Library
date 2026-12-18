CC      = gcc
CFLAGS  = -Wall -Wextra -O2 -fPIC -DYK_DEBUG_RENDERTABLE
LDFLAGS =
LDLIBS  = -larchive -lXm -lXt -lX11 -lXpm

PREFIX ?= /usr

# --- library ---
# changed libYk name from libyk to make more consistent with other X11 stuff -l include names, like -lXm
LIB_NAME = libYk.so

SRC_DIR = src
INC_DIR = include

LIB_SRC = \
	$(SRC_DIR)/bundle.c \
	$(SRC_DIR)/gzi.c \
	$(SRC_DIR)/style.c \
	$(SRC_DIR)/window.c \
	$(SRC_DIR)/entry.c \
	$(SRC_DIR)/color.c

LIB_OBJ = $(LIB_SRC:.c=.o)

# --- runner ---

RUNNER_SRC = runner/runner.c
RUNNER_OBJ = $(RUNNER_SRC:.c=.o)
RUNNER_BIN = yk-runner

OPPENNER_SRC = runner/open.c
OPPENNER_OBJ = $(OPPENNER_SRC:.c=.o)
OPPENNER_BIN = yk-open-file

# --- build ---

all: $(LIB_NAME) $(RUNNER_BIN) $(OPPENNER_BIN)

$(LIB_NAME): $(LIB_OBJ)
	$(CC) -shared -o $@ $^ $(LDLIBS)

$(RUNNER_BIN): $(RUNNER_OBJ) $(LIB_NAME)
	$(CC) -o $@ $(RUNNER_OBJ) -L. -lYk $(LDLIBS)

$(OPPENNER_BIN): $(OPPENNER_OBJ) $(LIB_NAME)
	$(CC) -o $@ $(OPPENNER_OBJ) -L. -lYk $(LDLIBS)

# --- generic compile rule ---

%.o: %.c
	$(CC) $(CFLAGS) -I$(INC_DIR) -c $< -o $@

# --- cleanup ---

clean:
	rm -f $(LIB_OBJ) $(RUNNER_OBJ) $(LIB_NAME) $(RUNNER_BIN) $(OPPENNER_OBJ) $(OPPENNER_BIN)

# --- install ---

install:
	mkdir -p $(DESTDIR)$(PREFIX)/lib
	mkdir -p $(DESTDIR)$(PREFIX)/bin
	mkdir -p $(DESTDIR)$(PREFIX)/include/Yk
	cp $(LIB_NAME) $(DESTDIR)$(PREFIX)/lib
	cp $(RUNNER_BIN) $(DESTDIR)$(PREFIX)/bin
	cp $(INC_DIR)/Yk/*.h $(DESTDIR)$(PREFIX)/include/Yk
	cp $(OPPENNER_BIN) $(DESTDIR)$(PREFIX)/bin

# --- dev helper ---

run: all
	LD_LIBRARY_PATH=. ./$(RUNNER_BIN)

.PHONY: all clean install run
