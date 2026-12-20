"""Draws diagrams/er_diagram.png: conceptual E-R diagram, crow's foot, cardinality + participation at both ends.
Run: python draw_er.py  (needs matplotlib). Same drawing style as the full version of the project."""
import math, os
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle, Circle

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "er_diagram.png")
W, H = 2000, 1330
COL = {"A": "#dbe8fb", "B": "#dcf7e6", "C": "#fdf1c7"}
BW, LINE = 230, 24

# name: (x, y, area, [attribute lines], story tag)
E = {
    "SCENE EQUIPMENT":  (560, 150, "C", ["scene, equipment (PK)", "quantity, continuity_note"], "S11 S12"),
    "EQUIPMENT":        (980, 150, "C", ["equipment_id (PK)", "type, needs_continuity"], "S11 S12"),
    "SCRIPT":           (180, 400, "A", ["script_id (PK)", "title, planned scenes/days"], "S1"),
    "SCENE":            (560, 400, "A", ["scene_id (PK)", "scene_number, int_ext", "time_of_day, est_minutes"], "S2"),
    "SCENE SCHEDULE":   (980, 400, "B", ["scene_schedule_id (PK)", "scene + day (unique)", "start_time, status"], "S7 S8"),
    "LOCATION":         (1400, 400, "B", ["location_id (PK)", "name, city", "travel_min_from_base"], "S5 S6"),
    "PERMIT":           (1800, 400, "B", ["permit_id (PK)", "valid_from, valid_to", "status"], "S5"),
    "FILM CHARACTER":   (180, 680, "A", ["character_id (PK)", "character_name", "actor (optional)"], "S3"),
    "SCENE CHARACTER":  (560, 680, "A", ["scene, character (PK)"], "S2 S3"),
    "SHOOTING DAY":     (980, 680, "B", ["shooting_day_id (PK)", "day_number, shoot_date", "crew_call_time"], "S7"),
    "CALL SHEET":       (1400, 680, "B", ["call_sheet_id (PK)", "day (unique)", "status, last_updated"], "S9"),
    "CREW ROLE":        (1800, 680, "C", ["crew_role_id (PK)", "role_name, is_essential"], "S10"),
    "ACTOR":            (180, 960, "A", ["actor_id (PK)", "full_name, phone"], "S3"),
    "CALL SHEET LINE":  (1400, 1200, "B", ["call sheet, actor (PK)", "call_time"], "S9"),
    "CREW MEMBER":      (1800, 960, "C", ["crew_member_id (PK)", "full_name, crew_role"], "S10"),
    "ACTOR UNAVAILABILITY": (560, 915, "A", ["actor, date (PK)", "date = a shoot_date", "reason"], "S4"),
    "CREW UNAVAILABILITY":  (1800, 1200, "C", ["crew member, date (PK)", "date = a shoot_date", "reason"], "S10"),
}

# (parent, child, parent end (min,max), child end (min,max), dashed = optional for the child)
R = [
    ("SCRIPT", "SCENE", "1..1", "1..*", False),
    ("SCRIPT", "FILM CHARACTER", "1..1", "1..*", False),
    ("ACTOR", "FILM CHARACTER", "0..1", "0..*", True),
    ("FILM CHARACTER", "SCENE CHARACTER", "1..1", "0..*", False),
    ("SCENE", "SCENE CHARACTER", "1..1", "1..*", False),
    ("ACTOR", "ACTOR UNAVAILABILITY", "1..1", "0..*", False),
    ("SHOOTING DAY", "ACTOR UNAVAILABILITY", "1..1", "0..*", False),
    ("SCENE", "SCENE SCHEDULE", "1..1", "0..*", False),
    ("LOCATION", "SCENE SCHEDULE", "1..1", "0..*", False),
    ("LOCATION", "PERMIT", "1..1", "0..*", False),
    ("SHOOTING DAY", "SCENE SCHEDULE", "1..1", "0..*", False),
    ("SHOOTING DAY", "CALL SHEET", "1..1", "1..1", False),
    ("CALL SHEET", "CALL SHEET LINE", "1..1", "0..*", False),
    ("ACTOR", "CALL SHEET LINE", "1..1", "0..*", False),
    ("CREW ROLE", "CREW MEMBER", "1..1", "1..*", False),
    ("CREW MEMBER", "CREW UNAVAILABILITY", "1..1", "0..*", False),
    ("SHOOTING DAY", "CREW UNAVAILABILITY", "1..1", "0..*", False),
    ("SCENE", "SCENE EQUIPMENT", "1..1", "0..*", False),
    ("EQUIPMENT", "SCENE EQUIPMENT", "1..1", "0..*", False),
]

def box(name):
    x, y, a, attrs, tag = E[name]
    h = 40 + LINE * len(attrs) + 10
    return x - BW / 2, y - h / 2, BW, h

def edge_point(name, tx, ty):
    """Point where the line from the box centre to (tx, ty) leaves the box."""
    x0, y0, w, h = box(name)
    cx, cy = x0 + w / 2, y0 + h / 2
    dx, dy = tx - cx, ty - cy
    sx = (w / 2) / abs(dx) if dx else 1e9
    sy = (h / 2) / abs(dy) if dy else 1e9
    s = min(sx, sy)
    return cx + dx * s, cy + dy * s

fig = plt.figure(figsize=(W / 100, H / 100), dpi=100)
ax = fig.add_axes([0, 0, 1, 1])
ax.set_xlim(0, W); ax.set_ylim(H, 0); ax.axis("off")

def seg(p, q, **k):
    ax.plot([p[0], q[0]], [p[1], q[1]], color="#1f2937", lw=1.4, solid_capstyle="butt", zorder=3, **k)

def end_symbols(p, u, mm, dashed):
    """p = point on the box edge, u = unit vector pointing away from the box. mm = 'min..max'."""
    mn, mx = mm.split("..")
    n = (-u[1], u[0])
    at = lambda d, o=0: (p[0] + u[0] * d + n[0] * o, p[1] + u[1] * d + n[1] * o)
    # outer symbol (next to the box) = cardinality
    if mx == "*":
        for o in (-11, 0, 11):
            seg(at(18), at(0, o))
    else:
        seg(at(10, -9), at(10, 9))
    # inner symbol = participation
    if mn == "0":
        c = at(30)
        ax.add_patch(Circle(c, 8, facecolor="white", edgecolor="#1f2937", lw=1.4, zorder=4))
    else:
        seg(at(28, -9), at(28, 9))
    t = at(34, 20)
    ax.text(t[0], t[1], mm, color="#c0262d", fontsize=9, fontweight="bold", ha="center", va="center", zorder=5)

for parent, child, pe, ce, dashed in R:
    px, py = E[parent][:2]; cx, cy = E[child][:2]
    a = edge_point(parent, cx, cy); b = edge_point(child, px, py)
    L = math.hypot(b[0] - a[0], b[1] - a[1]); u = ((b[0] - a[0]) / L, (b[1] - a[1]) / L)
    ax.plot([a[0], b[0]], [a[1], b[1]], color="#6b7280", lw=1.2, ls=(0, (4, 3)) if dashed else "-", zorder=2)
    end_symbols(a, u, pe, dashed)
    end_symbols(b, (-u[0], -u[1]), ce, dashed)

for name, (x, y, a, attrs, tag) in E.items():
    x0, y0, w, h = box(name)
    ax.add_patch(Rectangle((x0, y0), w, h, facecolor=COL[a], edgecolor="#1f2937", lw=1.6, zorder=6))
    ax.text(x, y0 + 20, name, fontsize=11, fontweight="bold", ha="center", va="center", zorder=7)
    for i, t in enumerate(attrs):
        ax.text(x, y0 + 46 + LINE * i, t, fontsize=9, ha="center", va="center", zorder=7)
    ax.text(x0 + w - 4, y0 + h - 4, "[" + tag.replace(" ", "][") + "]", fontsize=7.5, color="#6b7280",
            ha="right", va="bottom", zorder=7)

ax.text(W / 2, 28, "Scene 42: Conceptual E-R diagram (crow's foot, cardinality + participation at both ends)",
        fontsize=16, fontweight="bold", ha="center")
ax.text(W / 2, 62, "Outer symbol = cardinality (bar = one, crow's foot = many).  Inner symbol = participation (bar = mandatory, "
        "circle = optional).  Red min..max = the same, in numbers.  Dashed line = optional for the child.  [Sx] = story paragraph.",
        fontsize=10, ha="center")
for i, (a, label) in enumerate([("A", "Area A: Script & Cast"), ("B", "Area B: Places & Schedule"),
                                ("C", "Area C: Crew, Equipment & Continuity")]):
    x = 560 + i * 420
    ax.add_patch(Rectangle((x, 1280), 36, 24, facecolor=COL[a], edgecolor="#1f2937", lw=1))
    ax.text(x + 48, 1292, label, fontsize=10, va="center")
fig.savefig(OUT, dpi=130, facecolor="white")
print("saved", os.path.abspath(OUT))
