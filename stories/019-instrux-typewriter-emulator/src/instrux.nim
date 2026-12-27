import instrux_core

proc main() =
  echo "Instrux Typewriter Emulator (basic mode)"
  echo "Type 'print <text>', 'printwavy <text>', 'printsmear <text>', 'unjam', or 'quit'."
  runInstruxLoop()

when isMainModule:
  main()
