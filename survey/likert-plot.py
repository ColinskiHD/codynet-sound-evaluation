import pandas as pd

df = pd.read_csv("audio_emulation_survey.csv", sep=";", encoding="cp1252")
df = df.dropna(subset=["q2_prior_synthesis"])

import plot_likert

scale = plot_likert.scales.agree

#q7-9

columns = {
    "q7_waveform":  "Q7. Running sound programs in CodyNET helped me better understand how waveforms affect sound.",
    "q8_envelope":  "Q8. Running sound programs in CodyNET helped me better understand how sound relates to envelopes (ADSR).",
    "q9_frequency": "Q9. Running sound programs in CodyNET helped me better understand how frequency relates to musical notes.",
}
likert = df[list(columns)].rename(columns=columns)

likert = likert.apply(lambda s: s.map(lambda v: scale[int(v) - 1] if pd.notna(v) else None))

ax = plot_likert.plot_likert(likert, scale, plot_percentage=True)
ax.figure.savefig("likert_learned.pdf", bbox_inches="tight")

#q3, q10
columns = {
    "q3_no_hardware": "Q3. I was able to work on the sound exercises in CodyNET without using a physical Cody Computer.",
    "q10_debugging":  "Q10. CodyNET's debugging features helped me develop my sound programs.",
}
likert = df[list(columns)].rename(columns=columns)

likert = likert.apply(lambda s: s.map(lambda v: scale[int(v) - 1] if pd.notna(v) else None))

ax = plot_likert.plot_likert(likert, scale, plot_percentage=True)
ax.figure.savefig("likert_usefulness.pdf", bbox_inches="tight")

for f in ["q2_prior_synthesis", "q6_music_knowledge", "q3_no_hardware",
          "q7_waveform", "q8_envelope", "q9_frequency", "q10_debugging"]:
    s = df[f].dropna()
    print(f"{f}: n={len(s)}, median={s.median():.0f}, strongly_agree={round((s == 5).mean() * 100)} %, agree={round((s == 4).mean() * 100)} %, neutral={round((s == 3).mean() * 100)} %, disagree={round((s == 2).mean() * 100)} %, strongly_disagree={round((s == 1).mean() * 100)} %")

print(df[["q1_windows", "q1_macos", "q1_linux", "q4_hardware", "q4_codynet", "q10_not_used"]].sum().astype(int))

both = df[(df["q4_hardware"] == 1) & (df["q4_codynet"] == 1)]
print("Q5 (n=4):", both["q5_sounds_same"].astype(int).tolist())

labels = ["never_problems", "rarely_problems", "sometimes_problems", "often_problems", "very_often_problems"]
q11 = df["q11_problems"].dropna()
for i in range(1, 6):
    g = df[df["q11_problems"] == i]
    w, m, l = g[["q1_windows", "q1_macos", "q1_linux"]].sum().astype(int)
    print(f"{labels[i-1]}: {len(g)} ({round(len(g) / len(q11) * 100)} %), Windows={w}, macOS={m}, Linux={l}")

#show correlation of people with prior knowledge of synthesis
for q in ["q7_waveform", "q8_envelope", "q9_frequency"]:
    prior_agree = df[df["q2_prior_synthesis"] >= 4][q].dropna()
    prior_disagree_or_neutral = df[df["q2_prior_synthesis"] <= 3][q].dropna()

    for name, s in [("with prior sound synthesis knowledge", prior_agree),
                    ("with no prior sound synthesis knowledge or neutral", prior_disagree_or_neutral)]:
        print(f"{q} {name}: n={len(s)}, "
              f"median={s.median():.0f}, "
              f"strongly_agree={round((s == 5).mean() * 100)} %, "
              f"agree={round((s == 4).mean() * 100)} %, "
              f"neutral={round((s == 3).mean() * 100)} %, "
              f"disagree={round((s == 2).mean() * 100)} %, "
              f"strongly_disagree={round((s == 1).mean() * 100)} %, ")