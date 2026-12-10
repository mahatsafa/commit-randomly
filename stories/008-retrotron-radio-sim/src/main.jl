using RETROtron

# ... existing code ...

function save_radio_output(freq; duration=10.0, samplerate=44100)
    audio = RETROtron.radio_tune(freq; duration=duration, samplerate=samplerate)
    outfile = "radio_output.wav"
    RETROtron.save_wav(outfile, audio, samplerate)
    println("Saved tuned output as $outfile")
end

function interactive_radio()
    # ... existing code ...
    
    while true
        # ... existing code ...
        
        if key == :enter
            save_radio_output(freq)  # Save output on selection
            break
        end
    end

    # ... existing code ...
end

interactive_radio()
