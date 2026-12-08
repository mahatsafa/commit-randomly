using RETROtron

# Quick test: generate 10 seconds of chiptune and save to WAV
function main()
    println("Generating basic chiptune melody...")
    melody = generate_chiptune(10.0, 44100)
    save_wav("test_chiptune.wav", melody, 44100)
    println("Saved as test_chiptune.wav")
end

main()
