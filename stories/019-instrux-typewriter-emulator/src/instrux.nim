import instrux_core

proc main() =
  echo "Instrux Typewriter Emulator"
  echo "Type 'print [wavy] [smear] <text>', 'unjam', or 'quit'."
  runInstruxLoop()

when isMainModule:
  main()
