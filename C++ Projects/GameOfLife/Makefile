CC = g++
MODE = -d

# Flags from https://bytes.usc.edu/cs104/wiki/gcc/?adlt=strict&toWww=1&redig=928AF33F8AEB4D6E9E59944D873CB644

# These flags use ISO standards (hence the -pedantic)
# FLAGS = -std=c++17 -pedantic -Wall -Wextra -Werror -Wshadow -Wsign-conversion -g -O2s

# These flags don't (hence not -pedantic)
# Took at -Werror since it was being annyoing
FLAGS = -std=c++17 -Wall -Wextra -Wshadow -Wsign-conversion -g -O2


all: help

help:
	@echo Usage:  
	@echo "    make (insert filename)(.exe or no extension)"

%.exe: %.cpp
	$(CC) $(FLAGS) $< -o $@

%: %.cpp
	$(CC) $(FLAGS) $< -o $@.exe

%.asm: %.exe
	objdump $(MODE) $< > $@

%.asm: %
	objdump $(MODE) $< > $@

%.asm: %.cpp
	$(CC) $(FLAGS) $< -o $(patsubst %.cpp,%.exe,$<)
	objdump $(MODE) $(patsubst %.cpp,%.exe,$<) > $@
	rm $(patsubst %.cpp,%.exe,$<)

clean:
	@echo Warning: Cannot clean executable files with no extensions
	rm $(wildcard *.exe)
	rm $(wildcard *.asm)