local text = [[
# AUTO-GENERATED COMMENTS; DELETE THEM WHEN NO LONGER NEEDED
#
# You will need to replace the NAME strings 
# with the actual name of the program
#
# This makefile assumes the following project structure:
#
# - Makefile      (this file)
# - include/      (contains the .h files)
# - src/          (contains the .c files)
# - build/        (contains the .o files, created on demand)
#
# It also assumes:
# - That you'll use a VERSION string shared between different places.
# Therefore, the program is compiled passing a variable NAME_VERSION,
# which contains the version present in VERSION
# - That you'll use GDB and sanitizers during the development. Therefore,
# there are specific rules for an executable with a debug flags 'make debug'
# and another for sanitizers 'make sanitize'
# - That you like to use helper flags such as -Wall -Wextra etc
# - That you like to specify the C standard being used (just change
# the CSTD variable)
#
# The rules presents in this makefile are:
# 'make'         ->      create the default executable, using -O2
# 'make debug'   ->      create a executable using debug flags
# 'make sanitize'->      create a executable using sanitizers
# 'make clean'   ->      remove all executables and build/


VERSION = 0.0.1
CSTD = c17
TARGET = NAME
TARGET_DEBUG = NAME_db
TARGET_SANITIZE = NAME_san

CC ?= gcc

CFLAGS := -O2 -Wall -Wextra -Wpedantic -MMD -MP
CFLAGS += -DNAME_VERSION=\"$(VERSION)\" -std=$(CSTD)

CFLAGS_DEBUG := -O0 -Wall -Wextra -Wpedantic -MMD -MP 
CFLAGS_DEBUG += -g3
CFLAGS_DEBUG += -DNAME_VERSION=\"$(VERSION)\" -std=$(CSTD)

CFLAGS_SANITIZE := -O0 -Wall -Wextra -Wpedantic -MMD -MP
CFLAGS_SANITIZE += -fsanitize=address,undefined
CFLAGS_SANITIZE += -DNAME_VERSION=\"$(VERSION)\" -std=$(CSTD)

CPPFLAGS := -Isrc -Iinclude
CPPFLAGS +=

LDFLAGS :=
LDFLAGS +=

LDFLAGS_SANITIZE := -fsanitize=address,undefined

SRC_DIR := src
OBJ_DIR := build/obj
OBJ_DIR_DEBUG := build/debug
OBJ_DIR_SANITIZE := build/sanitize
BIN_DIR := build

SRCS := $(shell find $(SRC_DIR) -name '*.c')
OBJS := $(patsubst $(SRC_DIR)/%.c,$(OBJ_DIR)/%.o,$(SRCS))
OBJS_DEBUG := $(patsubst $(SRC_DIR)/%.c,$(OBJ_DIR_DEBUG)/%.o,$(SRCS))
OBJS_SANITIZE := $(patsubst $(SRC_DIR)/%.c,$(OBJ_DIR_SANITIZE)/%.o,$(SRCS))

DEPS := $(OBJS:.o=.d)
DEPS_DEBUG := $(OBJS_DEBUG:.o=.d)
DEPS_SANITIZE := $(OBJS_SANITIZE:.o=.d)


all: $(TARGET)

$(TARGET): $(OBJS)
	@mkdir -p $(BIN_DIR)
	$(CC) $(CPPFLAGS) $(OBJS) -o $@ $(LDFLAGS)

$(OBJ_DIR)/%.o: $(SRC_DIR)/%.c
	@mkdir -p $(dir $@)
	$(CC) $(CPPFLAGS) $(CFLAGS) -c $< -o $@

debug: $(TARGET_DEBUG)

$(TARGET_DEBUG): $(OBJS_DEBUG)
	@mkdir -p $(BIN_DIR)
	$(CC) $(CPPFLAGS) $(OBJS_DEBUG) -o $@ $(LDFLAGS)

$(OBJ_DIR_DEBUG)/%.o: $(SRC_DIR)/%.c
	@mkdir -p $(dir $@)
	$(CC) $(CPPFLAGS) $(CFLAGS_DEBUG) -c $< -o $@

sanitize: $(TARGET_SANITIZE)

$(TARGET_SANITIZE): $(OBJS_SANITIZE)
	@mkdir -p $(BIN_DIR)
	$(CC) $(CPPFLAGS)$(LDFLAGS_SANITIZE) $(OBJS_SANITIZE) -o $@ $(LDFLAGS)

$(OBJ_DIR_SANITIZE)/%.o: $(SRC_DIR)/%.c
	@mkdir -p $(dir $@)
	$(CC) $(CPPFLAGS) $(CFLAGS_SANITIZE) -c $< -o $@
	
clean:
	rm -rf $(BIN_DIR) $(TARGET) $(TARGET_DEBUG) $(TARGET_SANITIZE)


-include $(DEPS)
-include $(DEPS_DEBUG)
-include $(DEPS_SANITIZE)

.PHONY: all debug sanitize clean
]]

nyt.insert(text)
nyt.clear_selection()
nyt.set_cursor(1, 1)