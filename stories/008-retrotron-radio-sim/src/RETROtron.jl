module RETROtron

export generate_chiptune, save_wav, generate_static, radio_tune, RadioStation, DEFAULT_STATIONS, get_station

using Random
using WAV
using DSP

# Supported 8-bit waveform types
@enum WaveType square sawtooth triangle noise

# Represents a preset 8-bit radio station profile
struct RadioStation
    name::String
    frequency::Float64
    notes::Vector{Float64}
    waves::Vector{WaveType}
    tempo_bpm::Int
    seed::UInt32
end

# Default radio station catalog
const DEFAULT_STATIONS = [
    RadioStation("Retro Classic", 88.5, [261.63, 293.66, 329.63, 349.23, 392.00, 440.00, 493.88, 523.25], [square, triangle], 120, 0x12345678),
    RadioStation("Neon Synthwave", 94.3, [220.00, 246.94, 261.63, 293.66, 329.63, 349.23, 392.00], [sawtooth, square], 140, 0x87654321),
    RadioStation("Chiptune FM", 101.1, [261.63, 329.63, 392.00, 523.25, 587.33, 659.25], [square, noise], 160, 0xABCDEF01),
    RadioStation("Arcade Bass", 107.9, [110.00, 130.81, 146.83, 164.81, 196.00], [triangle, sawtooth], 100, 0xFEDCBA98)
]

# Generate N samples of a waveform at given frequency and amplitude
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

# Generate algorithmic chiptune melody for a specific station profile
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

# Default fallback generator using the first station preset
function generate_chiptune(duration::Float64=10.0, samplerate::Int=44100)
    return generate_chiptune(DEFAULT_STATIONS[1], duration, samplerate)
end

# Generate simulated analog radio static (untuned signal)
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

# Look up station matching the given frequency within tolerance
function get_station(freq::Float64; tol::Float64=0.1)
    for station in DEFAULT_STATIONS
        if abs(freq - station.frequency) <= tol
            return station
        end
    end
    # Pirate station handled in radio_tune, not here
    return nothing
end

# Find all stations within a bleed width window
function nearby_stations(freq::Float64; bleedwidth=0.25)
    close_stations = RadioStation[]
    for station in DEFAULT_STATIONS
        if abs(freq - station.frequency) <= bleedwidth
            push!(close_stations, station)
        end
    end
    return close_stations
end

# Calculate blending weights by distance; center gets 1, edge is 0, linear falloff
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

# Pirate station randomizer: global state
const PIRATE_FREQ_MOVE_PERIOD = 120.0 # seconds before pirate moves freq
global_pirate_state = Dict(:freq => rand(86.0:0.01:110.0), :lastmove => time())

# Return current pirate station frequency, update every PIRATE_FREQ_MOVE_PERIOD s
function pirate_frequency()
    now = time()
    if now - global_pirate_state[:lastmove] > PIRATE_FREQ_MOVE_PERIOD
        global_pirate_state[:freq] = rand(86.0:0.01:110.0)
        global_pirate_state[:lastmove] = now
    end
    return global_pirate_state[:freq]
end

# Returns true if the given frequency is 'near' the pirate, with rare random luck
function is_pirate_nearby(freq::Float64)
    pfreq = pirate_frequency()
    tol = 0.15
    # Only trigger pirate sometimes (rare), even if user is near
    if abs(freq - pfreq) <= tol
        # ~2% chance per tune, unless very close (<0.03 MHz), then 35%
        if abs(freq - pfreq) < 0.03
            return rand() < 0.35
        else
            return rand() < 0.02
        end
    end
    return false
end

# Generate "glitched" pirate melody: abrupt waveform changes, digital artifacts, aliasing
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
        # random "aliasing" (fake sample rate drops)
        aliased_sr = samplerate * rand([1.0, 0.5, 0.25])
        # intentionally overdriven
        amp = 0.38f0 + 0.25f0 * rand(rng)
        seglen_eff = min(seglen + rand(-30:30), nsamples - idx + 1)
        seg = gen_wave(wave, note, seglen_eff/aliased_sr, aliased_sr, amp)

        # Digital glitch: drop bits and add step noise sometimes
        if rand(rng) < 0.32
            seg = round.(seg .* 63) ./ 63 # 6-bit quantization
            # pop-in click
            if rand(rng) < 0.20
                seg[rand(1:length(seg))] += randn() * 0.38f0
            end
        end

        output[idx:idx+length(seg)-1] .= seg
        idx += length(seg)
    end

    # LFO tremolo, salt-and-pepper noise, occasional dropout
    lfo = 0.68f0 .+ 0.32f0 .* sin.(2π .* rand(1.0:0.25:7.0) .* t)
    output .*= lfo
    # Insert random dropout chunks
    for _ in 1:rand(0:3)
        p = rand(1:nsamples-300)
        output[p:p+rand(100:350)] .*= rand(0.0:0.05:0.3)
    end
    # Salt-and-pepper
    for _ in 1:rand(8:25)
        p = rand(1:nsamples)
        output[p] += rand(-0.7f0:0.05f0:0.7f0)
    end
    # Normalize
    maxamp = maximum(abs, output)
    if maxamp > 0
        output ./= maxamp
    end
    return output
end

# Write a mono .wav file (int16 PCM)
function save_wav(filename::AbstractString, data::Vector{Float32}, samplerate::Int=44100)
    maxamp = maximum(abs, data)
    if maxamp > 0
        data = data ./ maxamp
    end
    WAV.wavwrite(data, filename, Fs=samplerate)
end

"""
    radio_tune(freq::Float64; duration=10.0, samplerate=44100)

Simulate tuning the radio to a frequency (in MHz). 
Returns a realistic mix of stations and static, with bleed-over between close stations.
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

    # Add static: more static when far from any station, less when centered
    static_amt = 1.0 - sum(weights)
    # Always mix in some static, even when perfectly tuned, for lo-fi flavor
    static_amt = max(static_amt, staticbase)
    static_sig = generate_static(duration, samplerate)
    output .+= static_amt .* static_sig

    # Normalize output to avoid clipping
    maxamp = maximum(abs, output)
    if maxamp > 1e-6
        output ./= maxamp
    end

    return output
end

end # module
