using RETROtron

function radio_demo()
    println("RETROtron Radio Emulator")
    println("=======================")
    println("Available Stations:")
    for st in DEFAULT_STATIONS
        println(" - $(st.name): $(st.frequency) MHz")
    end
    println()
    print("Enter frequency in MHz (e.g. 101.1): ")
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

    station = get_station(freq)
    if station !== nothing
        # Show info about station, but mention bleed if not perfectly tuned
        if abs(freq - station.frequency) > 0.01
            println("Partially tuned into: $(station.name) ($(station.frequency) MHz)")
        else
            println("Tuned into station: $(station.name) ($(station.frequency) MHz)")
        end
    else
        # Detect pirate override (will appear as all static in get_station)
        using .RETROtron
        if RETROtron.is_pirate_nearby(freq)
            println("Whoa! You caught a pirate station signal!")
        else
            println("All you hear is static...")
        end
    end
end

radio_demo()
