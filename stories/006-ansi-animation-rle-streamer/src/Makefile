NASM ?= nasm
LD ?= ld
NASMFLAGS ?= -f elf64
LDFLAGS ?= -m elf_x86_64

SRC = src/main.asm
OBJ = src/main.o
TARGET = arzstream

DECODE_SRC = src/decoder.asm
DECODE_OBJ = src/decoder.o
DECODE_TARGET = arzdecode

all: $(TARGET) $(DECODE_TARGET)

$(TARGET): $(OBJ)
	$(LD) $(LDFLAGS) -o $@ $^

src/%.o: src/%.asm
	$(NASM) $(NASMFLAGS) -o $@ $<

$(DECODE_TARGET): $(DECODE_OBJ)
	$(LD) $(LDFLAGS) -o $@ $^

clean:
	rm -f src/*.o $(TARGET) $(DECODE_TARGET)

.PHONY: all clean
