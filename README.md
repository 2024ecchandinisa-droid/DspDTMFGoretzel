# Detection of Telephone Keypad Tones Using the Goertzel Algorithm

BEC504 Digital Signal Processing, Experiential Learning, Question 6.
The program detects DTMF keypad tones with the Goertzel algorithm in MATLAB and checks it against the FFT.

## Files
- `raw_storage_emulated_0_Download_Q6_DTMF_final.m` : MATLAB program
- `tone1.wav` to `tone5.wav` : recordings of keys 1 to 5 (16 kHz, 0.5 s each)
- `DTMF_five_key_sequence.wav` : extra recording of five keys in sequence
- Screenshots (.png) : MATLAB output figures
- 
## How to run
Put `Q6_DTMF_final.m` and the WAV files in the same folder, open that folder in MATLAB and run `raw_storage_emulated_0_Download_Q6_DTMF_final.m`.
The Signal Processing Toolbox is needed for `resample`.

## What the program does
1. Loads each recording and resamples it to 16 kHz.
2. Takes a 205-sample block (about 25.6 ms) from the loudest part.
3. Runs Goertzel at 697, 770, 852, 941, 1209, 1336, 1477 and 1633 Hz.
4. Compares the Goertzel values with the FFT bins.
5. Decodes the key from the strongest row and column frequency.
6. Tests detection with added noise (20 dB to -10 dB SNR) and different block durations.

## Results
| File | Row (Hz) | Column (Hz) | Decoded | Pressed |
|---|---|---|---|---|
| tone1.wav | 697 | 1209 | 1 | 1 |
| tone2.wav | 697 | 1336 | 2 | 2 |
| tone3.wav | 697 | 1477 | 3 | 3 |
| tone4.wav | 770 | 1209 | 4 | 4 |
| tone5.wav | 770 | 1336 | 5 | 5 |

- Maximum difference between Goertzel and FFT: about 1e-13.
- Detection accuracy with noise: 100 % from 0 dB upwards, 99.5 % at -5 dB, 82.5 % at -10 dB.
