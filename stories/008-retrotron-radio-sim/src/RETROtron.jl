module RETROtron

export generate_chiptune, save_wav, generate_static, radio_tune

using Random
using WAV
using DSP

# Supported 8-bit waveform types
@enum WaveType square sawtooth triangle noise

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

# Very simple pseudo-random chiptune melody generator
function generate_chiptune(duration::Float64=10.0, samplerate::Int=44100)
    melody_notes = [261.63, 329.63, 392.00, 523.25, 349.23, 293.66, 440.0] # C major
    pattern_len = 32
    note_time = duration / pattern_len
    waves = (square, triangle, sawtooth)
    output = zeros(Float32, Int(round(duration * samplerate)))

    Random.seed!(rand(UInt32))
    for i in 0:(pattern_len-1)
        freq = melody_notes[rand(1:length(melody_notes))]
        wave = waves[rand(1:length(waves))]
        seg = gen_wave(wave, freq, note_time, samplerate, 0.3)
        idx1 = Int(i*note_time*samplerate)+1
        idx2 = min(Int((i+1)*note_time*samplerate), length(output))
        output[idx1:idx2] .= seg[1:(idx2-idx1+1)]
    end
    return output
end

# Generate simulated analog radio static (untuned signal)
function generate_static(duration::Float64=10.0, samplerate::Int=44100)
    nsamples = Int(round(duration * samplerate))
    Random.seed!(rand(UInt32))
    # Start with white noise
    noise = 2f0 * rand(Float32, nsamples) .- 1f0

    # Randomly select 1-3 bandpass filters to simulate radio texture
    nfilters = rand(1:3)
    bands = [rand(300:12000) for _ in 1:nfilters]
    for f in bands
        bw = rand(100:800)
        filt = digitalfilter(Bandpass(f, bw), samplerate=samplerate, order=1)
        noise = filt(noise)
    end
    # Amplitude flutter to mimic analog instability
    lfospeed = rand(0.5:0.1:2.0)
    lfo = 0.7 .+ 0.3 .* sin.(2π*lfospeed .* range(0, stop=duration, length=nsamples))
    static = lfo .* noise

    # Occasional pops/crackles
    nclicks = rand(3:10)
    for _ in 1:nclicks
        pos = rand(1:nsamples)
        static[pos:min(pos+rand(10:200), nsamples)] .+= rand(0.3f0:0.1f0:0.8f0)
    end

    # Normalize
    maxamp = maximum(abs, static)
    if maxamp > 0
        static = static ./ maxamp
    end
    return static
end

# Write a mono .wav file (int16 PCM) for testing
function save_wav(filename::AbstractString, data::Vector{Float32}, samplerate::Int=44100)
    maxamp = maximum(abs, data)
    if maxamp > 0
        data = data ./ maxamp # normalize
    end
    WAV.wavwrite(data, filename, Fs=samplerate)
end

"""
    radio_tune(freq::Float64; duration=10.0, samplerate=44100)

Simulate tuning the radio to a frequency (in MHz). If tuned to the main station (101.1), returns chiptune, else returns static.
"""
function radio_tune(freq::Float64; duration=10.0, samplerate=44100)
    # Main station at 101.1 MHz, within ±0.1 MHz is considered 'tuned'
    station_freq = 101.1
    tol = 0.1
    if abs(freq - station_freq) <= tol
        return generate_chiptune(duration, samplerate)
    else
        return generate_static(duration, samplerate)
    end
end

end # module
