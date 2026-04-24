# Makefile - AWM
NASM = nasm
LD = ld

all: awm

awm: main.o core.o
	$(LD) -g -o awm main.o core.o

main.o: main.asm
	$(NASM) -f elf64 -g -F dwarf -o main.o main.asm

core.o: core/core.asm
	$(NASM) -f elf64 -g -F dwarf -o core.o core/core.asm

run: awm
	@echo "Ingresa: TAB=cambiar app, Q=salir"
	./awm

clean:
	rm -f *.o awm

.PHONY: all run clean