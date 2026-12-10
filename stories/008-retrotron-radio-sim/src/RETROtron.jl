module RETROtron

# ... existing code ...

function save_wav(filename::AbstractString, data::Vector{Float32}, samplerate::Int=44100)
    maxamp = maximum(abs, data)
    if maxamp > 0
        data = data ./ maxamp
    end
    WAV.wavwrite(data, filename, Fs=samplerate)
    println("WAV file saved: $filename")  # Confirm saving
end

# ... existing code ...

end # module
