import instrux_core

proc main() =
  echo "Instrux Typewriter Emulator (basic mode)"
  echo "Type 'print <text>' or 'printwavy <text>' to print, 'quit' to exit."
  runInstruxLoop()

when isMainModule:
  main()
