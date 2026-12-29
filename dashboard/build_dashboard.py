"""Draws dashboard.png from training.db. Run run.py first. Needs matplotlib."""
import pathlib, sqlite3
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

here = pathlib.Path(__file__).parent
q = sqlite3.connect(here.parent / "training.db").execute
INK, MUTED, GRID, BAR = "#1f1f1e", "#6b6a66", "#e6e5e0", "#2a78d6"
plt.rcParams.update({"font.family": "DejaVu Sans", "font.size": 10, "text.color": INK,
                     "xtick.color": MUTED, "ytick.color": INK})

fig = plt.figure(figsize=(13, 9), facecolor="white")
fig.text(0.04, 0.95, "Training registrations, January 2025 to June 2026", fontsize=18, weight="bold")
fig.text(0.04, 0.922, "Synthetic practice data, after cleaning", fontsize=11, color=MUTED)

one = lambda s: q(s).fetchone()[0]
rate = one("SELECT 100.0*SUM(status='Completed')/COUNT(*) FROM registrations WHERE status<>'In Progress'")
tiles = [(f"{one('SELECT COUNT(*) FROM registrations'):,}", "Registrations"),
         (f"{one('SELECT COUNT(*) FROM trainees'):,}", "Trainees"),
         (f"{rate:.1f}%", "Completion rate*"),
         (f"{one('SELECT COUNT(*) FROM rejected_registrations')}", "Rejected rows, kept for follow-up")]
for i, (value, label) in enumerate(tiles):
    fig.text(0.04 + i * 0.235, 0.845, value, fontsize=25, weight="bold")
    fig.text(0.04 + i * 0.235, 0.818, label, fontsize=10.5, color=MUTED)

def clean(ax, title):
    ax.set_title(title, loc="left", fontsize=12.5, weight="bold", pad=12)
    ax.spines[:].set_visible(False)
    ax.tick_params(length=0)

def bars(box, title, rows, fmt):
    ax = fig.add_axes(box)
    names, values = zip(*rows[::-1])
    ax.barh(names, values, color=BAR, height=0.6)
    for y, v in enumerate(values):
        ax.text(v + max(values) * 0.015, y, fmt.format(v), va="center", fontsize=9.5)
    ax.set_xticks([])
    ax.set_xlim(0, max(values) * 1.12)
    clean(ax, title)

bars([0.16, 0.42, 0.32, 0.33], "Registrations by program", q("""SELECT p.program_name, COUNT(*) n
  FROM registrations r JOIN programs p USING (program_id) GROUP BY 1 ORDER BY n DESC""").fetchall(), "{}")
bars([0.65, 0.42, 0.32, 0.33], "Withdrawal rate by program*", q("""SELECT p.program_name,
  100.0*SUM(r.status='Withdrawn')/COUNT(*) w FROM registrations r JOIN programs p USING (program_id)
  WHERE r.status<>'In Progress' GROUP BY 1 ORDER BY w DESC""").fetchall(), "{:.1f}%")

rows = q("SELECT substr(registered_on,1,7) m, COUNT(*) FROM registrations GROUP BY m ORDER BY m").fetchall()
ax = fig.add_axes([0.05, 0.09, 0.92, 0.22])
x, y = range(len(rows)), [r[1] for r in rows]
ax.plot(x, y, color=BAR, lw=2, marker="o", ms=6)
names = "Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split()
ax.set_xticks(x, [names[int(m[5:]) - 1] + ("\n" + m[:4] if m.endswith("-01") else "") for m, _ in rows])
ax.set_ylim(0, 100)
ax.set_yticks([0, 25, 50, 75, 100])
ax.grid(axis="y", color=GRID)
for i in (y.index(max(y)), y.index(min(y))):
    ax.annotate(y[i], (i, y[i]), xytext=(0, 9 if y[i] == max(y) else -17), textcoords="offset points", ha="center", weight="bold")
clean(ax, "Registrations per month")
fig.text(0.04, 0.02, "* Registrations still in progress are left out of both rates.", fontsize=9.5, color=MUTED)
fig.savefig(here / "dashboard.png", dpi=130)
