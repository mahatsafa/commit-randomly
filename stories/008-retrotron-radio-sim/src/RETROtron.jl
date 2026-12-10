module RETROtron

using Random

export radio_tune, save_wav, Station, load_stations, ascii_dial

mutable struct Station
    name::String
    frequency::Float64
    notes::Vector{Float64}
    waves::Vector{String}
    tempo_bpm::Int
    seed::UInt32
end

function load_stations(filename::AbstractString="retrotron_stations.toml")
    if !isfile(filename)
        error("Station config file not found: $filename")
    end
    raw = read(filename, String)
    station_blocks = split(raw, "[[station]]")
    stations = Station[]
    for block in station_blocks
        block = strip(block)
        isempty(block) && continue
        name = match(r"name\s*=\s*\"([^\"]+)\"", block)
        freq = match(r"frequency\s*=\s*([0-9.]+)", block)
        notes = match(r"notes\s*=\s*\[([^\]]+)\]", block)
        waves = match(r"waves\s*=\s*\[([^\]]+)\]", block)
        tempo = match(r"tempo_bpm\s*=\s*([0-9]+)", block)
        seedm = match(r"seed\s*=\s*\"(0x[0-9A-Fa-f]+)\"", block)
        if name !== nothing && freq !== nothing && notes !== nothing && 
           waves !== nothing && tempo !== nothing && seedm !== nothing
            nvec = [parse(Float64, strip(s)) for s in split(notes.captures[1], ",")]
            wvec = [replace(strip(s), "\"" => "") for s in split(waves.captures[1], ",")]
            push!(stations, Station(
                name.captures[1],
                parse(Float64, freq.captures[1]),
                nvec,
                wvec,
                parse(Int, tempo.captures[1]),
                parse(UInt32, seedm.captures[1])
            ))
        end
    end
    return stations
end

function ascii_dial(freq; minfreq=87.5, maxfreq=108.0, width=32)
    pos = clamp(Int(round((freq - minfreq)/(maxfreq - minfreq)*(width-1))), 0, width-1)
    dial = "[" * repeat("-", pos) * "|" * repeat("-", width-1-pos) * "]"
    return dial * "  $(round(freq, digits=1)) MHz"
end

# --- Audio Core ---

function _osc(wave::String, phase)
    if wave == "square"
        return phase < 0.5 ? 1.0f0 : -1.0f0
    elseif wave == "triangle"
        return 2.0f0*abs(2*(phase - floor(phase + 0.5))) - 1.0f0
    elseif wave == "sawtooth"
        return 2.0f0*(phase - floor(phase + 0.5))
    elseif wave == "noise"
        return 2f0 * (rand()-0.5f0)
    else
        return 0f0
    end
end

function _melody(station::Station; duration=5.0, samplerate=44100)
    Random.seed!(station.seed)
    n = Int(duration * samplerate)
    notes = station.notes
    waves = station.waves
    bpm = station.tempo_bpm
    beats = duration * (bpm/60)
    steps = Int(round(beats))
    step_len = div(n, steps)
    audio = zeros(Float32, n)
    t = 0
    i = 1
    while i <= n
        note = notes[rand(1:length(notes))]
        wave = waves[rand(1:length(waves))]
        f = note
        for j in 0:(step_len-1)
            idx = i + j
            idx > n && break
            ph = ((idx-1) * f / samplerate) % 1
            audio[idx] = 0.8f0 * _osc(wave, ph)
        end
        i += step_len
    end
    return audio
end

function _static(; duration=5.0, samplerate=44100)
    n = Int(duration * samplerate)
    audio = 0.15f0*randn(Float32, n)
    return audio
end

function radio_tune(freq::Float64; duration=5.0, samplerate=44100)
    stations = load_stations()
    match = nothing
    for st in stations
        if abs(st.frequency - freq) < 0.2
            match = st
            break
        end
    end
    if match === nothing
        return _static(duration=duration, samplerate=samplerate)
    else
        return _melody(match, duration=duration, samplerate=samplerate)
    end
end

function save_wav(filename::AbstractString, data::Vector{Float32}, samplerate::Int=44100)
    maxamp = maximum(abs, data)
    if maxamp > 0
        data = data ./ maxamp
    end
    try
        # Avoid error if WAV.jl not available
        @eval using WAV
        WAV.wavwrite(data, filename, Fs=samplerate)
        println("WAV file saved: $filename")
    catch e
        println("Install WAV.jl for WAV file export.")
    end
end

end # module
