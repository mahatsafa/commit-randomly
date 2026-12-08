using RETROtron

# Quick interactive demo of radio dial
function radio_demo()
    println("RETROtron Radio Emulator")
    println("=======================")
    println("Available frequency: 101.1 MHz (main chiptune station)")
    println("Tune your dial (in MHz, e.g. 101.1): ")
    print("Enter frequency: ")
    freq = try
        parse(Float64, readline())
    catch
        println("Invalid input; defaulting to static (99.9 MHz)")
        99.9
    end

    println("Simulating radio at $freq MHz...")
    audio = radio_tune(freq; duration=10.0, samplerate=44100)
    outfile = "radio_output.wav"
    save_wav(outfile, audio, 44100)
    println("Saved simulated output as $outfile")
    if abs(freq - 101.1) <= 0.1
        println("You found the main chiptune station!")
    else
        println("All you hear is static...")
    end
end

radio_demo()
