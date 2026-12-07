NASM ?= nasm
LD ?= ld
NASMFLAGS ?= -f elf64
LDFLAGS ?= -m elf_x86_64

STREAM_OBJS = src/main.o src/encoder.o src/ansi.o src/telemetry.o
DECODE_OBJS = src/decoder.o

TARGET = arzstream
DECODE_TARGET = arzdecode

all: $(TARGET) $(DECODE_TARGET)

$(TARGET): $(STREAM_OBJS)
	$(LD) $(LDFLAGS) -o $@ $^

$(DECODE_TARGET): $(DECODE_OBJS)
	$(LD) $(LDFLAGS) -o $@ $^

src/%.o: src/%.asm
	$(NASM) $(NASMFLAGS) -o $@ $<

clean:
	rm -f src/*.o $(TARGET) $(DECODE_TARGET)

.PHONY: all clean
