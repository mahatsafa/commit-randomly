using RETROtron

import Random

function save_radio_output(freq; duration=10.0, samplerate=44100)
    audio = RETROtron.radio_tune(freq; duration=duration, samplerate=samplerate)
    outfile = "radio_output.wav"
    RETROtron.save_wav(outfile, audio, samplerate)
    println("Saved tuned output as $outfile")
end

function interactive_radio()
    stations = RETROtron.load_stations()
    if isempty(stations)
        println("No stations found!")
        return
    end
    freqs = [s.frequency for s in stations]
    freq = freqs[1]
    minfreq, maxfreq = 87.5, 108.0
    samplerate = 44100
    duration = 10.0

    function redraw()
        println("\nRETROtron 8-bit Radio")
        println(RETROtron.ascii_dial(freq, minfreq=minfreq, maxfreq=maxfreq))
        match = nothing
        for st in stations
            if abs(st.frequency - freq) < 0.2
                match = st
                break
            end
        end
        if match !== nothing
            println("Station: $(match.name)")
        else
            println("Static...")
        end
        println("Keys: [A]/[D]=tune, [Enter]=save, [Q]=quit")
    end

    redraw()
    while true
        k = read(stdin, Char)
        if k == 'q' || k == 'Q'
            break
        elseif k == 'a' || k == 'A'
            freq = max(minfreq, freq - 0.05)
            redraw()
        elseif k == 'd' || k == 'D'
            freq = min(maxfreq, freq + 0.05)
            redraw()
        elseif k == '\n'
            save_radio_output(freq)
            break
        end
    end
end

function demo_mode(; samplerate=44100, duration=5.0, delay_sec=2.5)
    stations = RETROtron.load_stations()
    if isempty(stations)
        println("No stations defined in config.")
        return
    end
    minfreq, maxfreq = 87.5, 108.0
    println("RETROtron Demo Mode: cycling stations.")
    println("Press Ctrl+C to exit demo mode at any time.\n")
    try
        while true
            # Randomly select station or static
            which = rand(1:length(stations)+1)
            if which <= length(stations)
                st = stations[which]
                freq = st.frequency
                println(RETROtron.ascii_dial(freq, minfreq=minfreq, maxfreq=maxfreq))
                println("Auto-tuned: $(st.name) @ $(round(freq, digits=1)) MHz")
                audio = RETROtron.radio_tune(freq; duration=duration, samplerate=samplerate)
            else
                # Simulate static at random freq
                freq = minfreq + rand() * (maxfreq-minfreq)
                println(RETROtron.ascii_dial(freq, minfreq=minfreq, maxfreq=maxfreq))
                println("Auto-tuned: Static (no station)")
                audio = RETROtron.radio_tune(freq; duration=duration, samplerate=samplerate)
            end
            # Playback (platform-dependent, here just save)
            outfile = "demo_now.wav"
            RETROtron.save_wav(outfile, audio, samplerate)
            println("Saved current demo output as $outfile\n")
            sleep(delay_sec)
        end
    catch err
        println("\nDemo mode ended.")
    end
end

function mainmenu()
    println("RETROtron Main Menu")
    println("[1] Interactive radio")
    println("[2] Demo mode (auto-cycle)")
    println("[Q] Quit")
    print("Select: ")
    c = readline()
    if c == "1"
        interactive_radio()
    elseif c == "2"
        demo_mode()
    end
end

mainmenu()
