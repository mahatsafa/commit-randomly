module RETROtron

export generate_chiptune, save_wav, generate_static, radio_tune, RadioStation, DEFAULT_STATIONS, get_station, is_pirate_nearby, load_custom_stations, ALL_STATIONS

using Random
using WAV
using DSP

try
    using TOML
catch e
    @warn "TOML.jl is not available; custom station config will not load. Run `import Pkg; Pkg.add(\"TOML\")` to enable."
end

# Supported 8-bit waveform types
@enum WaveType square sawtooth triangle noise

function parse_wavetype(s::AbstractString)
    s_l = lowercase(s)
    if s_l == "square"
        return square
    elseif s_l == "sawtooth"
        return sawtooth
    elseif s_l == "triangle"
        return triangle
    elseif s_l == "noise"
        return noise
    else
        error("Unknown wave type: $s")
    end
end

# Represents a preset 8-bit radio station profile
struct RadioStation
    name::String
    frequency::Float64
    notes::Vector{Float64}
    waves::Vector{WaveType}
    tempo_bpm::Int
    seed::UInt32
end

const DEFAULT_STATIONS = [
    RadioStation("Retro Classic", 88.5, [261.63, 293.66, 329.63, 349.23, 392.00, 440.00, 493.88, 523.25], [square, triangle], 120, 0x12345678),
    RadioStation("Neon Synthwave", 94.3, [220.00, 246.94, 261.63, 293.66, 329.63, 349.23, 392.00], [sawtooth, square], 140, 0x87654321),
    RadioStation("Chiptune FM", 101.1, [261.63, 329.63, 392.00, 523.25, 587.33, 659.25], [square, noise], 160, 0xABCDEF01),
    RadioStation("Arcade Bass", 107.9, [110.00, 130.81, 146.83, 164.81, 196.00], [triangle, sawtooth], 100, 0xFEDCBA98)
]

const CONFIG_PATH = joinpath(@__DIR__, "..", "retrotron_stations.toml")

const CUSTOM_STATIONS = Ref{Vector{RadioStation}}([])

function load_custom_stations(config_path::AbstractString=CONFIG_PATH)
    if !isdefined(Main, :TOML)
        return RadioStation[]
    end
    if !isfile(config_path)
        return RadioStation[]
    end
    data = TOML.parsefile(config_path)
    stations = RadioStation[]
    if haskey(data, "station")
        entries = data["station"]
        if entries isa Dict
            entries = [entries]
        end
        for st in entries
            try
                name = st["name"]
                freq = Float64(st["frequency"])
                notes = [Float64(n) for n in st["notes"]]
                waves = [parse_wavetype(w) for w in st["waves"]]
                tempo = Int(st["tempo_bpm"])
                seed = UInt32(parse(Int, st["seed"], base=16; raise=true))
                push!(stations, RadioStation(name, freq, notes, waves, tempo, seed))
            catch e
                @warn "Failed to parse station in config: $e"
            end
        end
    end
    return stations
end

function reload_all_stations!()
    CUSTOM_STATIONS[] = load_custom_stations()
end

# On module load: populate custom stations
reload_all_stations!()

# Unified station list (default + custom)
ALL_STATIONS() = vcat(DEFAULT_STATIONS, CUSTOM_STATIONS[])

function gen_wave(wave::WaveType, freq, duration, samplerate, amp)
    nsamples = Int(round(duration * samplerate))
    t = range(0, length=nsamples, stop=duration)
    if wave == square
        return amp .* sign.(sin.(2π .* freq .* t))
    elseif wave == sawtooth
        return amp .* (2 .* (freq .* t .- floor.(0.5 .+ freq .* t)))
    elseif wave == triangle
        return amp .* (2 .* abs.(2 .* (freq .* t .- floor.(0.5 .+ freq .* t))) .- 1)
    elseif wave == noise
        return amp .* (2 .* rand(nsamples) .- 1)
    else
        error("Unsupported waveform")
    end
end

function generate_chiptune(station::RadioStation, duration::Float64=10.0, samplerate::Int=44100)
    notes = station.notes
    waves = station.waves
    sec_per_beat = 60.0 / station.tempo_bpm
    total_beats = Int(floor(duration / sec_per_beat))

    output = zeros(Float32, Int(round(duration * samplerate)))
    rng = MersenneTwister(station.seed)

    for i in 0:(total_beats-1)
        freq = notes[rand(rng, 1:length(notes))]
        wave = waves[rand(rng, 1:length(waves))]
        amp = wave == noise ? 0.15f0 : 0.3f0
        seg = gen_wave(wave, freq, sec_per_beat, samplerate, amp)

        idx1 = Int(floor(i * sec_per_beat * samplerate)) + 1
        idx2 = min(idx1 + length(seg) - 1, length(output))
        seg_len = idx2 - idx1 + 1
        if seg_len > 0
            output[idx1:idx2] .+= seg[1:seg_len]
        end
    end
    return output
end

function generate_chiptune(duration::Float64=10.0, samplerate::Int=44100)
    return generate_chiptune(DEFAULT_STATIONS[1], duration, samplerate)
end

function generate_static(duration::Float64=10.0, samplerate::Int=44100)
    nsamples = Int(round(duration * samplerate))
    Random.seed!(rand(UInt32))
    noise_sig = 2f0 .* rand(Float32, nsamples) .- 1f0

    nyquist = samplerate / 2.0
    nfilters = rand(1:3)
    for _ in 1:nfilters
        center = rand(300.0:12000.0)
        bw = rand(100.0:800.0)
        flow = max(20.0, center - bw/2.0) / nyquist
        fhigh = min(nyquist - 50.0, center + bw/2.0) / nyquist
        if flow < fhigh
            flt = digitalfilter(Bandpass(flow, fhigh), Butterworth(1))
            noise_sig = DSP.filt(flt, noise_sig)
        end
    end

    lfospeed = rand(0.5:0.1:2.0)
    lfo = 0.7f0 .+ 0.3f0 .* sin.(Float32(2π * lfospeed) .* range(0f0, stop=Float32(duration), length=nsamples))
    static = lfo .* noise_sig

    nclicks = rand(3:10)
    for _ in 1:nclicks
        pos = rand(1:nsamples)
        len = rand(10:200)
        static[pos:min(pos + len, nsamples)] .+= rand(0.3f0:0.1f0:0.8f0)
    end

    maxamp = maximum(abs, static)
    if maxamp > 0
        static = static ./ maxamp
    end
    return static
end

function get_station(freq::Float64; tol::Float64=0.1)
    for station in ALL_STATIONS()
        if abs(freq - station.frequency) <= tol
            return station
        end
    end
    return nothing
end

function nearby_stations(freq::Float64; bleedwidth=0.25)
    close_stations = RadioStation[]
    for station in ALL_STATIONS()
        if abs(freq - station.frequency) <= bleedwidth
            push!(close_stations, station)
        end
    end
    return close_stations
end

function station_bleed_weights(freq::Float64, stations::Vector{RadioStation}; bleedwidth=0.25)
    ws = Float64[]
    for st in stations
        d = abs(freq - st.frequency)
        w = max(0.0, 1.0 - d / bleedwidth)
        push!(ws, w)
    end
    total = sum(ws)
    if total < 1e-6
        return fill(0.0, length(ws))
    else
        return ws ./ total
    end
end

const PIRATE_FREQ_MOVE_PERIOD = 120.0
global_pirate_state = Dict(:freq => rand(86.0:0.01:110.0), :lastmove => time())

function pirate_frequency()
    now = time()
    if now - global_pirate_state[:lastmove] > PIRATE_FREQ_MOVE_PERIOD
        global_pirate_state[:freq] = rand(86.0:0.01:110.0)
        global_pirate_state[:lastmove] = now
    end
    return global_pirate_state[:freq]
end

function is_pirate_nearby(freq::Float64)
    pfreq = pirate_frequency()
    tol = 0.15
    if abs(freq - pfreq) <= tol
        if abs(freq - pfreq) < 0.03
            return rand() < 0.35
        else
            return rand() < 0.02
        end
    end
    return false
end

function generate_pirate_signal(duration::Float64=10.0, samplerate::Int=44100)
    nsamples = Int(round(duration * samplerate))
    rng = MersenneTwister(rand(UInt32))

    notes = [110.0, 164.81, 220.0, 349.23, 415.30, 523.25, 659.26, 880.0]
    waves = [square, sawtooth, noise, triangle]
    output = zeros(Float32, nsamples)
    t = range(0, length=nsamples, stop=duration)
    seglen = Int(samplerate * 0.12)
    idx = 1
    while idx <= nsamples
        note = notes[rand(rng, 1:length(notes))]
        wave = waves[rand(rng, 1:length(waves))]
        aliased_sr = samplerate * rand([1.0, 0.5, 0.25])
        amp = 0.38f0 + 0.25f0 * rand(rng)
        seglen_eff = min(seglen + rand(-30:30), nsamples - idx + 1)
        seg = gen_wave(wave, note, seglen_eff/aliased_sr, aliased_sr, amp)

        if rand(rng) < 0.32
            seg = round.(seg .* 63) ./ 63
            if rand(rng) < 0.20
                seg[rand(1:length(seg))] += randn() * 0.38f0
            end
        end

        output[idx:idx+length(seg)-1] .= seg
        idx += length(seg)
    end

    lfo = 0.68f0 .+ 0.32f0 .* sin.(2π .* rand(1.0:0.25:7.0) .* t)
    output .*= lfo
    for _ in 1:rand(0:3)
        p = rand(1:nsamples-300)
        output[p:p+rand(100:350)] .*= rand(0.0:0.05:0.3)
    end
    for _ in 1:rand(8:25)
        p = rand(1:nsamples)
        output[p] += rand(-0.7f0:0.05f0:0.7f0)
    end
    maxamp = maximum(abs, output)
    if maxamp > 0
        output ./= maxamp
    end
    return output
end

function save_wav(filename::AbstractString, data::Vector{Float32}, samplerate::Int=44100)
    maxamp = maximum(abs, data)
    if maxamp > 0
        data = data ./ maxamp
    end
    WAV.wavwrite(data, filename, Fs=samplerate)
end

# --- Retro tuning feedback: crackle and drift artifacts ---

"""
    add_tuning_artifacts(signal::Vector{Float32}, freq::Float64;
        samplerate=44100, static_level=0.0, bleedweights=Float64[], stations=RadioStation[])

Adds analog tuning artifacts: subtle frequency drift, warble and crackle, especially when untuned.
"""
function add_tuning_artifacts(signal::Vector{Float32}, freq::Float64; samplerate=44100, static_level=0.0, bleedweights=Float64[]=Float64[], stations=RadioStation[]=RadioStation[])
    nsamples = length(signal)
    t = range(0, length=nsamples, stop=nsamples/samplerate)

    # Calculate drift amount: more warble/drift the farther from station center
    # If multiple weights, find max; if none, max drift
    centeredness = isempty(bleedweights) ? 0.0 : maximum(bleedweights)
    drift_depth = 0.001 + 0.01 * (1 - centeredness) # 0.001 to 0.011
    drift_rate = 0.06 + 0.31 * (1 - centeredness)   # 0.06 to 0.37 Hz

    # Frequency drift LFO
    lfo = sin.(2π * (drift_rate + 0.04*randn()) .* t .+ 2π * rand())
    warped = zeros(Float32, nsamples)
    for i = 1:nsamples
        # Apply LFO as a slow, subtle pitch warble (simulate wow/flutter)
        idx = i + Int(round(drift_depth * samplerate * lfo[i]))
        idx = clamp(idx, 1, nsamples)
        warped[i] = signal[idx]
    end

    # Add crackle: random short impulses, only when off-center or static dominant
    crackle_amt = 0.04 + 0.16 * (static_level + (1 - centeredness))
    n_crackles = Int(min(75, 12 + crackle_amt * nsamples / samplerate * 12))
    for _ in 1:n_crackles
        pos = rand(1:nsamples-2)
        len = rand(3:30)
        amp = rand(0.07f0:0.04f0:0.22f0) * (0.7 + 0.7*rand())
        warped[pos:min(nsamples,pos+len)] .+= amp .* rand(Float32, min(len+1, nsamples-pos+1)) .* sign(randn())
    end

    # Subtle amplitude flutter (simulate unstable AGC)
    amp_lfo = 0.96f0 .+ 0.06f0 .* sin.(2π * rand(0.5:0.2:1.2) .* t .+ 2π*rand())
    warped .*= amp_lfo

    # Normalize
    maxamp = maximum(abs, warped)
    if maxamp > 1e-6
        warped ./= maxamp
    end
    return warped
end

"""
    radio_tune(freq::Float64; duration=10.0, samplerate=44100)

Simulate tuning the radio to a frequency (in MHz). 
Returns a realistic mix of stations and static, with bleed-over and analog tuning artifacts.
If a rare "pirate" signal is found, overrides all other sounds.
"""
function radio_tune(freq::Float64; duration=10.0, samplerate=44100)
    # Pirate station override: rare, unpredictable
    if is_pirate_nearby(freq)
        return generate_pirate_signal(duration, samplerate)
    end

    # Parameters for analog bleed simulation
    bleedwidth = 0.25 # MHz range for bleed-over
    staticbase = 0.25 # min static level when tuned to a station

    # Find all nearby stations with potential bleed
    stations = nearby_stations(freq; bleedwidth=bleedwidth)
    weights = station_bleed_weights(freq, stations; bleedwidth=bleedwidth)

    # Blend signals from each station and add static according to distance from nearest
    output = zeros(Float32, Int(round(duration * samplerate)))
    used = false
    for (i, st) in enumerate(stations)
        if weights[i] > 0.0
            signal = generate_chiptune(st, duration, samplerate)
            output .+= (weights[i]) .* signal
            used = true
        end
    end

    static_amt = 1.0 - sum(weights)
    static_amt = max(static_amt, staticbase)
    static_sig = generate_static(duration, samplerate)
    output .+= static_amt .* static_sig

    # Add retro tuning artifacts!
    output = add_tuning_artifacts(output, freq; samplerate=samplerate, static_level=static_amt, bleedweights=weights, stations=stations)

    # Normalize output to avoid clipping
    maxamp = maximum(abs, output)
    if maxamp > 1e-6
        output ./= maxamp
    end

    return output
end

end # module
