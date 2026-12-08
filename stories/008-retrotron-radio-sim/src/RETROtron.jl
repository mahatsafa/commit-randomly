module RETROtron

export generate_chiptune, save_wav

using Random
using WAV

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

# Write a mono .wav file (int16 PCM) for testing
function save_wav(filename::AbstractString, data::Vector{Float32}, samplerate::Int=44100)
    maxamp = maximum(abs, data)
    if maxamp > 0
        data = data ./ maxamp # normalize
    end
    WAV.wavwrite(data, filename, Fs=samplerate)
end

end # module
