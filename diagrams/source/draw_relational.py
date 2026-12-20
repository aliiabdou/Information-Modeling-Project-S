"""Draws diagrams/relational_model_A.png, _B.png, _C.png: the logical model in relational notation.
Underlined = primary key, * = foreign key, arrow = FK -> referenced key (PK or unique).
Run: python draw_relational.py  (needs matplotlib)."""
import os
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle
from matplotlib.textpath import TextPath
from matplotlib.font_manager import FontProperties

HERE = os.path.dirname(os.path.abspath(__file__))
FS = 12
FP = FontProperties(size=FS)

def tw(t):  # text width in points (= our units)
    return TextPath((0, 0), t, prop=FP).get_extents().width

# table: list of (column, is_pk, is_fk)
T = {
    "SCRIPT": [("script_id", 1, 0), ("title", 0, 0), ("planned_scenes", 0, 0), ("planned_days", 0, 0), ("first_shoot_date", 0, 0)],
    "SCENE": [("scene_id", 1, 0), ("script_id", 0, 1), ("scene_number", 0, 0), ("heading", 0, 0), ("int_ext", 0, 0),
              ("time_of_day", 0, 0), ("est_minutes", 0, 0)],
    "FILM_CHARACTER": [("character_id", 1, 0), ("script_id", 0, 1), ("character_name", 0, 0), ("actor_id", 0, 1)],
    "ACTOR": [("actor_id", 1, 0), ("full_name", 0, 0), ("phone", 0, 0)],
    "SCENE_CHARACTER": [("scene_id", 1, 1), ("character_id", 1, 1)],
    "ACTOR_UNAVAILABILITY": [("actor_id", 1, 1), ("unavailable_date", 1, 1), ("reason", 0, 0)],
    "LOCATION": [("location_id", 1, 0), ("location_name", 0, 0), ("city", 0, 0), ("travel_min_from_base", 0, 0)],
    "PERMIT": [("permit_id", 1, 0), ("location_id", 0, 1), ("permit_number", 0, 0), ("valid_from", 0, 0), ("valid_to", 0, 0), ("status", 0, 0)],
    "SHOOTING_DAY": [("shooting_day_id", 1, 0), ("day_number", 0, 0), ("shoot_date", 0, 0), ("crew_call_time", 0, 0)],
    "SCENE_SCHEDULE": [("scene_schedule_id", 1, 0), ("scene_id", 0, 1), ("shooting_day_id", 0, 1), ("location_id", 0, 1),
                       ("start_time", 0, 0), ("status", 0, 0)],
    "CALL_SHEET": [("call_sheet_id", 1, 0), ("shooting_day_id", 0, 1), ("status", 0, 0), ("last_updated", 0, 0)],
    "CALL_SHEET_LINE": [("call_sheet_id", 1, 1), ("actor_id", 1, 1), ("call_time", 0, 0)],
    "CREW_ROLE": [("crew_role_id", 1, 0), ("role_name", 0, 0), ("is_essential", 0, 0)],
    "CREW_MEMBER": [("crew_member_id", 1, 0), ("full_name", 0, 0), ("crew_role_id", 0, 1)],
    "CREW_UNAVAILABILITY": [("crew_member_id", 1, 1), ("unavailable_date", 1, 1), ("reason", 0, 0)],
    "EQUIPMENT": [("equipment_id", 1, 0), ("equipment_name", 0, 0), ("equipment_type", 0, 0), ("needs_continuity", 0, 0)],
    "SCENE_EQUIPMENT": [("scene_id", 1, 1), ("equipment_id", 1, 1), ("quantity", 0, 0), ("continuity_note", 0, 0)],
}
# FK: (table, column) -> (table, column)
FK = {
    ("SCENE", "script_id"): ("SCRIPT", "script_id"),
    ("FILM_CHARACTER", "script_id"): ("SCRIPT", "script_id"),
    ("FILM_CHARACTER", "actor_id"): ("ACTOR", "actor_id"),
    ("SCENE_CHARACTER", "scene_id"): ("SCENE", "scene_id"),
    ("SCENE_CHARACTER", "character_id"): ("FILM_CHARACTER", "character_id"),
    ("ACTOR_UNAVAILABILITY", "actor_id"): ("ACTOR", "actor_id"),
    ("ACTOR_UNAVAILABILITY", "unavailable_date"): ("SHOOTING_DAY", "shoot_date"),
    ("PERMIT", "location_id"): ("LOCATION", "location_id"),
    ("SCENE_SCHEDULE", "scene_id"): ("SCENE", "scene_id"),
    ("SCENE_SCHEDULE", "shooting_day_id"): ("SHOOTING_DAY", "shooting_day_id"),
    ("SCENE_SCHEDULE", "location_id"): ("LOCATION", "location_id"),
    ("CALL_SHEET", "shooting_day_id"): ("SHOOTING_DAY", "shooting_day_id"),
    ("CALL_SHEET_LINE", "call_sheet_id"): ("CALL_SHEET", "call_sheet_id"),
    ("CALL_SHEET_LINE", "actor_id"): ("ACTOR", "actor_id"),
    ("CREW_MEMBER", "crew_role_id"): ("CREW_ROLE", "crew_role_id"),
    ("CREW_UNAVAILABILITY", "crew_member_id"): ("CREW_MEMBER", "crew_member_id"),
    ("CREW_UNAVAILABILITY", "unavailable_date"): ("SHOOTING_DAY", "shoot_date"),
    ("SCENE_EQUIPMENT", "scene_id"): ("SCENE", "scene_id"),
    ("SCENE_EQUIPMENT", "equipment_id"): ("EQUIPMENT", "equipment_id"),
}
AREAS = {
    "A": ("Script & Cast", ["SCRIPT", "SCENE", "FILM_CHARACTER", "ACTOR", "SCENE_CHARACTER", "ACTOR_UNAVAILABILITY"],
          [("SHOOTING_DAY", "shoot_date")]),
    "B": ("Places & Schedule", ["LOCATION", "PERMIT", "SHOOTING_DAY", "SCENE_SCHEDULE", "CALL_SHEET", "CALL_SHEET_LINE"],
          [("SCENE", "scene_id"), ("ACTOR", "actor_id")]),
    "C": ("Crew, Equipment & Continuity", ["CREW_ROLE", "CREW_MEMBER", "CREW_UNAVAILABILITY", "EQUIPMENT", "SCENE_EQUIPMENT"],
          [("SCENE", "scene_id"), ("SHOOTING_DAY", "shoot_date")]),
}

def draw(area):
    title, tables, refs = AREAS[area]
    rows = [("ref", r) for r in refs] + [("tab", t) for t in tables]
    links = [(s, d) for s, d in FK.items() if s[0] in tables]
    # how many links leave / enter each row (sets the gap under the row)
    gap = {}
    for (st, sc), (dt, dc) in links:
        for t in (st, dt):
            gap[t] = gap.get(t, 0) + 1
    cells, y, left = {}, 110, 40
    layout = []
    for kind, item in rows:
        if kind == "ref":
            t, c = item
            name_y = y; cy = y + 18
            w = tw(c) + 30
            cells[(t, c)] = (left, cy, w)
            layout.append(("ref", t, name_y, [(c, 0, 0, left, w)], cy))
            y = cy + 36 + 22 + 14 * gap.get(t, 0)
        else:
            t = item
            name_y = y; cy = y + 18; x = left; cl = []
            for c, pk, fk in T[t]:
                label = c + ("*" if fk else "")
                w = max(tw(label) + 22, 60)
                cells[(t, c)] = (x, cy, w)
                cl.append((label, pk, fk, x, w)); x += w
            layout.append(("tab", t, name_y, cl, cy))
            y = cy + 36 + 34 + 14 * gap.get(t, 0)
    height = y + 20
    maxx = max(c[0] + c[2] for c in cells.values())
    lane0 = maxx + 40
    width = lane0 + 24 * len(links) + 40
    ttl = (f"Logical model (relational notation), Area {area}: {title}.   Underlined = primary key,  "
           "* = foreign key,  arrow = FK \u2192 referenced key")
    width = max(width, left + tw(ttl) * 15 / FS * 1.08 + 40)

    fig = plt.figure(figsize=(width / 72, height / 72), dpi=72)
    ax = fig.add_axes([0, 0, 1, 1]); ax.set_xlim(0, width); ax.set_ylim(height, 0); ax.axis("off")
    ax.text(left, 40, f"Logical model (relational notation), Area {area}: {title}.   Underlined = primary key,  "
            "* = foreign key,  arrow = FK → referenced key (PK or unique)", fontsize=15, fontweight="bold", va="center")
    for kind, t, name_y, cl, cy in layout:
        grey = kind == "ref"
        ax.text(left, name_y, t + (f"   (shown for reference, defined in Area {next(k for k, v in AREAS.items() if t in v[1])})" if grey else ""),
                fontsize=11 if grey else 14, fontweight="normal" if grey else "bold",
                color="#6b7280" if grey else "#111827", va="center")
        for label, pk, fk, x, w in cl:
            ax.add_patch(Rectangle((x, cy), w, 36, facecolor="#f3f4f6" if grey else "#e5e7eb",
                                   edgecolor="#9ca3af" if grey else "#1f2937", lw=1.3))
            ax.text(x + w / 2, cy + 18, label, fontsize=FS, ha="center", va="center",
                    color="#6b7280" if grey else "#111827")
            if pk:
                lw = tw(label)
                ax.plot([x + w / 2 - lw / 2, x + w / 2 + lw / 2], [cy + 28, cy + 28], color="#111827", lw=1.1)
    # routing: each link gets its own lane and its own level under the source and the target row
    used = {}
    def level(t):
        used[t] = used.get(t, 0) + 1
        x, cy, w = cells[(t, T[t][0][0])] if t in T and (t, T[t][0][0]) in cells else next(
            v for k, v in cells.items() if k[0] == t)
        return cy + 36 + 10 + 14 * (used[t] - 1)
    links.sort(key=lambda l: (rows.index(("tab", l[0][0])) if ("tab", l[0][0]) in rows else 0))
    tcount = {}
    for i, ((st, sc), (dt, dc)) in enumerate(links):
        lane = lane0 + 24 * i
        sx, scy, sw = cells[(st, sc)]; dx, dcy, dw = cells[(dt, dc)]
        tcount[(dt, dc)] = tcount.get((dt, dc), 0) + 1
        k = tcount[(dt, dc)] - 1
        x1 = sx + sw / 2; ys = level(st); yd = level(dt)
        x2 = dx + 24 + 14 * k
        pts = [(x1, scy + 36), (x1, ys), (lane, ys), (lane, yd), (x2, yd), (x2, dcy + 36 + 2)]
        ax.plot([p[0] for p in pts], [p[1] for p in pts], color="#1f2937", lw=1.3, zorder=1)
        ax.annotate("", xy=(x2, dcy + 36), xytext=(x2, dcy + 36 + 9),
                    arrowprops=dict(arrowstyle="-|>", color="#1f2937", lw=1.2, mutation_scale=10))
    out = os.path.join(HERE, "..", f"relational_model_{area}.png")
    fig.savefig(out, dpi=150, facecolor="white")
    plt.close(fig)
    print("saved", os.path.abspath(out))

for a in AREAS:
    draw(a)
