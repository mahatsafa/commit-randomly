NASM ?= nasm
LD ?= ld
NASMFLAGS ?= -f elf64
LDFLAGS ?= -m elf_x86_64

SRC = src/main.asm
OBJ = src/main.o
TARGET = arzstream

all: $(TARGET)

$(TARGET): $(OBJ)
	$(LD) $(LDFLAGS) -o $@ $^

src/%.o: src/%.asm
	$(NASM) $(NASMFLAGS) -o $@ $<

clean:
	rm -f src/*.o $(TARGET)

.PHONY: all clean
