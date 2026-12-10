using RETROtron

if Sys.iswindows()
    import Base: getch
    function getkey()
        c = ccall(:_getch, Cint, ())
        if c == 224
            c = ccall(:_getch, Cint, ())
            if c == 75
                return :left
            elseif c == 77
                return :right
            end
        elseif c in (97, 65)
            return :left
        elseif c in (100, 68)
            return :right
        elseif c == 13
            return :enter
        else
            return c
        end
    end
else
    function enable_raw(fd::Integer)
        import Base: ccall, stdin
        TCSAFLUSH = 2
        termios = Ref{UInt8}[zeros(UInt8, 1024)]
        ccall(:tcgetattr, Cint, (Cint, Ptr{UInt8}), fd, termios[1])
        old = copy(termios[1])
        new = copy(termios[1])
        new[13] &= ~UInt8(0x20)
        new[13] &= ~UInt8(0x08)
        ccall(:tcsetattr, Cint, (Cint, Cint, Ptr{UInt8}), fd, TCSAFLUSH, new)
        return old
    end
    function disable_raw(fd::Integer, old::Vector{UInt8})
        import Base: ccall
        TCSAFLUSH = 2
        ccall(:tcsetattr, Cint, (Cint, Cint, Ptr{UInt8}), fd, TCSAFLUSH, old)
    end
    function getkey()
        fd = Base.stdin.handle
        old = nothing
        key = nothing
        try
            old = enable_raw(fd)
            bytes = Vector{UInt8}(undef, 3)
            n = read!(Base.stdin, bytes)
            if bytes[1] == 0x1b && n >= 3 && bytes[2] == 0x5b
                if bytes[3] == 0x44
                    key = :left
                elseif bytes[3] == 0x43
                    key = :right
                end
            elseif bytes[1] == UInt8('a') || bytes[1] == UInt8('A')
                key = :left
            elseif bytes[1] == UInt8('d') || bytes[1] == UInt8('D')
                key = :right
            elseif bytes[1] == UInt8('\n') || bytes[1] == UInt8('\r')
                key = :enter
            else
                key = bytes[1]
            end
        finally
            if old !== nothing
                disable_raw(fd, old)
            end
        end
        return key
    end
end

function ascii_radio_dial(freq; minfreq=86.0, maxfreq=110.0, width=48)
    dial_line = Vector{Char}(fill('-', width))
    for st in RETROtron.ALL_STATIONS()
        pos = Int(round((st.frequency - minfreq) / (maxfreq - minfreq) * (width-1))) + 1
        pos = clamp(pos, 1, width)
        dial_line[pos] = '|'
    end
    pos = Int(round((freq - minfreq) / (maxfreq - minfreq) * (width-1))) + 1
    pos = clamp(pos, 1, width)
    dial_line[pos] = '▲'

    labelline = Vector{Char}(fill(' ', width))
    for st in RETROtron.ALL_STATIONS()
        spos = Int(round((st.frequency - minfreq) / (maxfreq - minfreq) * (width-1))) + 1
        name = st.name[1:min(end, 3)]
        for (i,c) in enumerate(name)
            lpos = clamp(spos-1+i, 1, width)
            labelline[lpos] = c
        end
    end

    n_ticks = 5
    scale_line = Vector{Char}(fill(' ', width))
    for i in 0:(n_ticks-1)
        frac = i/(n_ticks-1)
        val = minfreq + (maxfreq-minfreq)*frac
        pos = Int(round(frac*(width-1))) + 1
        label = lpad(string(round(val, digits=1)), 5)
        for (j,c) in enumerate(label)
            lpos = clamp(pos-2+j, 1, width)
            scale_line[lpos] = c
        end
    end

    println("╭" * String(dial_line) * "╮")
    println(" " * String(labelline))
    println(" " * String(scale_line))
    println("Tuning: " * lpad(string(round(freq, digits=2)),6) * " MHz")
end

function reload_custom_stations_menu()
    println("\nReloading custom stations from config file...")
    try
        RETROtron.reload_all_stations!()
        println("Reloaded. Found $(length(RETROtron.CUSTOM_STATIONS[])) custom station(s).")
    catch e
        println("Error reloading custom stations: $e")
    end
end

function interactive_radio()
    println("RETROtron Radio Emulator")
    println("=======================")
    println("Available Stations (including custom):")
    for st in RETROtron.ALL_STATIONS()
        println(" - $(st.name): $(st.frequency) MHz")
    end
    if length(RETROtron.CUSTOM_STATIONS[]) > 0
        println("\n(Custom stations loaded from retrotron_stations.toml)")
    else
        println("\nTo add your own stations, edit retrotron_stations.toml and press 'r' to reload.")
    end
    println()
    println("Use ←/a and →/d to tune frequency. [r] = reload stations. Press [Enter] to confirm.")

    freq = 99.9
    step = 0.05
    samplerate = 44100
    duration = 4.0

    function play_current(freq)
        println("\nSimulating radio at $(round(freq, digits=2)) MHz...")
        audio = RETROtron.radio_tune(freq; duration=duration, samplerate=samplerate)
        outfile = "radio_preview.wav"
        RETROtron.save_wav(outfile, audio, samplerate)
        station = RETROtron.get_station(freq)
        if station !== nothing
            if abs(freq - station.frequency) > 0.01
                println("Partially tuned into: $(station.name) ($(station.frequency) MHz)")
                println("You hear some warble and crackling as the signal drifts in and out.")
            else
                println("Tuned into station: $(station.name) ($(station.frequency) MHz)")
                println("The signal is stable, but still has a hint of analog flavor.")
            end
        else
            if RETROtron.is_pirate_nearby(freq)
                println("Whoa! You caught a pirate station signal!")
                println("Strange digital glitches leap from the static.")
            else
                println("All you hear is static with random crackle and drift...")
            end
        end
        println("Saved preview as $outfile")
    end

    play_current(freq)

    while true
        ascii_radio_dial(freq)
        print("[←/a = down, →/d = up, r = reload custom, Enter = select]: ")
        flush(stdout)
        key = getkey()
        if key == :left
            freq = max(86.0, freq - step)
            play_current(freq)
        elseif key == :right
            freq = min(110.0, freq + step)
            play_current(freq)
        elseif key == :enter
            break
        elseif key == UInt8('r') || key == UInt8('R')
            reload_custom_stations_menu()
            play_current(freq)
        end
    end

    println("\nGenerating final 10-second output at $(round(freq, digits=2)) MHz...")
    audio = RETROtron.radio_tune(freq; duration=10.0, samplerate=samplerate)
    outfile = "radio_output.wav"
    RETROtron.save_wav(outfile, audio, samplerate)
    station = RETROtron.get_station(freq)
    if station !== nothing
        if abs(freq - station.frequency) > 0.01
            println("Partially tuned into: $(station.name) ($(station.frequency) MHz)")
            println("Expect more warble and crackling as signal fades in and out.")
        else
            println("Tuned into station: $(station.name) ($(station.frequency) MHz)")
            println("You get the cleanest signal, but retro flavor remains.")
        end
    else
        if RETROtron.is_pirate_nearby(freq)
            println("Whoa! You caught a pirate station signal!")
            println("Glitchy artifacts fill the air.")
        else
            println("All you hear is static with retro drift and crackle.")
        end
    end
    println("Saved simulated output as $outfile")
end

interactive_radio()
