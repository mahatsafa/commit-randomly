proc runInstruxLoop*() =
  while true:
    stdout.write("> ")
    stdout.flushFile()
    let inputLine = stdin.readLine()
    if inputLine.len == 0:
      continue
    let cmd = inputLine.strip()
    if cmd.len == 0:
      continue
    if cmd == "quit":
      echo "Emulator session ended."
      break
    elif cmd.startsWith("print "):
      let toPrint = cmd[6..^1]
      echo toPrint
    else:
      echo "Unrecognized command. Try 'print <text>' or 'quit'."
