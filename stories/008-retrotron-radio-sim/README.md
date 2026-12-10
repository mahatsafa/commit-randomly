# RETROtron: Simulated 8-bit Radio Broadcasts in Julia

RETROtron is a Julia program that emulates tuning an old 8-bit radio, where each frequency generates algorithmically composed chiptune melodies or simulated static. Initially dreamed up as a playful tool to inspire lo-fi music creation and retro game sound design, it progressively adds more stations, rare 'pirate' signals, and even interactive tuning effects inspired by retro hardware anomalies. This project creates a nostalgic-yet-surprising soundscape for today's retro-computing fans.

**Language:** Julia

**Run:** julia src/main.jl

## Progress log

- 2026-12-08 08:40 — feat: initial 8-bit waveform and chiptune generator module
- 2026-12-08 10:52 — feat: add analog radio static simulation for untuned frequencies
- 2026-12-08 14:39 — feat: add interactive radio dial to switch between melody and static
- 2026-12-08 18:46 — fix: resolve DSP filter invocation and add preset stations
- 2026-12-08 19:24 — feat: add tuning bleed-over effect between adjacent stations
- 2026-12-08 20:30 — feat: add "pirate station" with glitchy signal and rare random triggers
- 2026-12-09 10:47 — feat: add interactive keyboard frequency tuning to radio_demo
- 2026-12-09 12:50 — feat: add interactive ASCII radio dial display for frequency tuning
- 2026-12-10 10:49 — feat: add retro tuning feedback (crackling, drift) to radio simulation
- 2026-12-10 11:51 — feat: support custom station melodies via config file and reload
- 2026-12-10 19:55 — feat: Add WAV export functionality for tuned radio signal
- 2026-12-10 22:37 — feat: add demo mode that cycles through random stations automatically
