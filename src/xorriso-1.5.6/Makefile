#Makefile for xorriso, PVMK SDK copy
#Bryan E. Topp <betopp@betopp.com> 2025

#Directories in this folder
SRCDIR=src
OBJDIR?=obj
BINDIR?=bin

#Toolchain location (for host system)
CC=gcc

#Tool flags
CFLAGS+=-std=c99 -Wall -Wextra -D_DEFAULT_SOURCE -D_GNU_SOURCE -D_FILE_OFFSET_BITS=64
# On macOS, allow warnings instead of treating them as errors
ifneq ($(UNAME_S),Darwin)
	CFLAGS+=-Werror
endif
CFLAGS+=-g -O0
CFLAGS+=-I$(SRCDIR)
CFLAGS+=-DHAVE_CONFIG_H=1

# On macOS, static linking is not supported
UNAME_S := $(shell uname -s)
ifneq ($(UNAME_S),Darwin)
	CFLAGS+=-static
	LINKFLAGS+=-static
endif

# On macOS, always link with iconv
ifeq ($(UNAME_S),Darwin)
	LIBS+=-liconv
else
	HASICONV=$(shell ldd `which iconv` 2>/dev/null | grep iconv)
	LIBS+=$(if $(HASICONV), -liconv, )
endif

#Ugh just build, I don't know why they do these things
CFLAGS+=-Wno-unused-parameter
CFLAGS+=-Wno-unused-but-set-variable
CFLAGS+=-Wno-uninitialized
CFLAGS+=-Wno-string-concatenation
CFLAGS+=-Wno-deprecated-non-prototype
CFLAGS+=-Wno-missing-field-initializers
CFLAGS+=-Wno-address-of-packed-member
# These warning options don't exist on macOS clang
ifneq ($(UNAME_S),Darwin)
	CFLAGS+=-Wno-stringop-overflow
	CFLAGS+=-Wno-format-overflow
endif
CFLAGS+=-Wno-pointer-arith

#Name of executable we're building
OUTFILE=$(BINDIR)/pvmk-xorriso

#Location of source files to build, and their corresponding object files
CSRC=$(shell find $(SRCDIR) -name \*.c)
COBJ=$(patsubst $(SRCDIR)/%.c, $(OBJDIR)/%.o, $(CSRC))

#Final executable made from all object files
$(OUTFILE) : $(COBJ)
	mkdir -p $(@D)
	$(CC) $(LINKFLAGS) $^ $(LIBS) -o $@

#Each object file built from a source file
$(OBJDIR)/%.o : $(SRCDIR)/%.c
	mkdir -p $(@D)
	$(CC) $(CFLAGS) -c $< -o $@

clean:
	rm -rf $(OBJDIR) $(BINDIR)
