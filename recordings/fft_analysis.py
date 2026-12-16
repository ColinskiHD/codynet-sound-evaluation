# FFT, windowing, frequency axis, dB conversion and plotting adapted from:
# M. Lichtman, "Frequency Domain", PySDR: A Guide to SDR and DSP using Python,
# https://pysdr.org/content/frequency_domain
# and figure-generating-scripts/frequency_domain.py in https://github.com/777arc/PySDR
# licensed under CC BY-NC-SA 4.0 (https://creativecommons.org/licenses/by-nc-sa/4.0/)
# Changes: reads a WAV file, analyses a slice of it, x-axis in kHz limited to the
# positive half, magnitude normalised to 0 dB, spectrum drawn with vlines.


import sys
import numpy as np
import matplotlib.pyplot as plt
from scipy.io import wavfile  # own: read the recording

# own: read the WAV file given on the command line, use the first channel if stereo
Fs, x = wavfile.read(sys.argv[1])
if x.ndim > 1:
    x = x[:, 0]

start = 0.5
duration = 0.5
fft_size = int(duration * Fs) # PySDR "FFT Sizing": power of 2 (at 16 kHz about 1 s, at 44.1 kHz about 0.37 s)
n_samples = 100   # number of samples shown in the zoomed waveform
f_max = 8        # 20khz limit for frequeny spectrum
zoom_ms = 6 


# PySDR "Spectrogram": slice of the signal with the length of the FFT size
i = int(start * Fs)
s = x[i:i + fft_size]
N = len(s)

# own: normalise to the stable part, so both recordings have the same amplitude scale
x = x / np.max(np.abs(s))
s = x[i:i + fft_size]

# PySDR "Windowing": Blackman for higher dynamic range
s = s * np.blackman(N)   

# PySDR "FFT in Python": FFT, FFT shift, magnitude and frequency axis
S = np.fft.fftshift(np.fft.fft(s))
S_mag = np.abs(S)
f = np.arange(Fs/-2, Fs/2, Fs/N)

# PySDR "FFT Implementation": convert to dB; own: normalise so the highest peak is 0 dB
S_db = 10*np.log10(S_mag**2)
S_db = S_db - np.max(S_db)

# PySDR "FFT Implementation": find the maximum
print("Peak frequency:", abs(f[np.argmax(S_mag)]), "Hz")
print("Frequency resolution:", Fs/N, "Hz")

fig, (ax1, ax2, ax3) = plt.subplots(3, 1, figsize=(6, 8))

# whole recording (outline = envelope)  
ax1.plot(np.arange(len(x))/Fs, x)
ax1.set_xlabel("Time [s]")
ax1.set_ylabel("Amplitude")
ax1.grid()

# PySDR "FFT in Python" (first figure): samples plotted with '.-'; own: x-axis in ms
n_zoom = int(zoom_ms / 1000 * Fs)
ax2.plot(np.arange(n_zoom) / Fs * 1000, x[i:i + n_zoom], '.-')
ax2.set_xlabel("Time [ms]")
ax2.set_ylabel("Amplitude")
ax2.grid()

# spectrum: one vertical line per frequency bin (vlines as in PySDR figure 3), in kHz
ax3.vlines(x=f/1e3, ymin=-100, ymax=S_db, linewidth=0.5)
ax3.set_xlim(0, f_max)  # own: only the positive half, the signal is real
ax3.set_ylim(-100, 5)
ax3.set_xlabel("Frequency [kHz]")
ax3.set_ylabel("Magnitude [dB]")
ax3.grid()

fig.suptitle(sys.argv[1])
plt.tight_layout()

## PySDR figure script: fig.savefig(..., bbox_inches='tight')
out = sys.argv[1].replace(".wav", ".pdf")
fig.savefig(out, bbox_inches='tight')
print("saved", out)