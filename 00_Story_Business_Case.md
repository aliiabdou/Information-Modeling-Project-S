# Scene 42: The Story (Business Case)

Read this first. Every table, rule and query in this project comes from one paragraph of this story. Each paragraph has a tag such as **[S5]**, and the SQL, the diagrams and the solution document point back to these tags. When someone asks "why did you do it this way?", find the tag and read the paragraph.

The film, the company and every person in it are fictional.

---

**[S1] The film.** Nile Frame Productions is shooting a feature film, *Last Train to Alexandria*. There is one script with 120 scenes, and the producer, Nour, has 40 shooting days, starting on 1 March 2027. Every extra day costs money, so the days must be used well.

**[S2] Breaking down the script.** Before shooting, the script supervisor breaks the script into numbered scenes. For each scene she writes the heading (for example "EXT. RAMSES STATION - PLATFORM 4"), whether it is inside (INT) or outside (EXT), the time of day in the story (DAY, DUSK or NIGHT) and about how many screen minutes it lasts.

**[S3] Characters and cast.** The script has characters. Each character is played by one actor, but one actor can play more than one character (Laila Hosny plays Karim's mother and also a small cameo as an old woman on the train). A stunt double is written down as a character of its own, "Karim (stunt double)", because a different person must be called for it. Some small roles, like the ticket inspector, are not cast yet when the schedule is made.

**[S4] Actors are busy.** Actors work on other projects. Their agents do not send the days they are free; they send the days they are **not** free. Every other day the actor is assumed free.

**[S5] Locations and permits.** Outdoor places need a filming permit from the governorate, and the studio needs a rental contract, which we treat the same way. A permit covers one place for a range of dates. It can be ACTIVE, still PENDING, or REVOKED (Khan El-Khalili's permit was revoked after a complaint from the shop owners). A permit can end in the middle of the schedule: on the last film the crew arrived at a station whose permit had expired the day before and was fined. Nour wants to see this before it happens.

**[S6] Travel.** Every morning the crew leaves from the production base at the studio. The assistant director (AD) needs to know how long the drive to each place is, so she can set the crew call time (Alexandria is three hours away, so that day starts at 05:00).

**[S7] Shooting out of order.** Scenes are not shot in script order. They are grouped by place: on day 1 all the apartment scenes (3, 5, 7 and 90) are shot together. The place in the script is not always the place we shoot: "EXT. ALEXANDRIA STATION" is really shot at Ramses station in Cairo. A long scene can be split across two days: scene 42, the train chase, is half shot on day 2 and finished on day 6.

**[S8] Last-minute changes.** Plans change. A scene can be SHOT, still PLANNED, POSTPONED to a later date, or CANCELLED (scene 21 was cut in a script rewrite). Some scenes, like scene 77 in the hospital, have no date yet.

**[S9] The call sheet.** The evening before each shooting day, the AD sends a call sheet: the crew call time for the whole crew, and a personal call time for each actor (90 minutes before their first scene, for make-up and costume). If something changes, the call sheet is changed and marked REVISED, and the actors must be told. An actor must never be called on a day the agent said they are not free.

**[S10] The crew.** The crew is hired for the whole shoot. Each crew member has one main job (director, camera operator, sound mixer...). Some jobs are essential: without a director, an AD, a director of photography, a sound mixer and a script supervisor, the day cannot start. Crew members also get sick or take a day off.

**[S11] Equipment.** Each scene needs things: props (a pistol replica, a newspaper), costumes, vehicles (a yellow taxi, a vintage train carriage) and extra technical kit (a crane, night lights). The props team packs the truck from this list every morning.

**[S12] Continuity.** Some props and costumes must look exactly the same from one scene to the next, even when the scenes are shot weeks apart. Karim's leather jacket is clean until scene 41, where the sleeve is torn; from scene 42 on it must stay torn, although scene 42 is shot on day 2 and day 6 and scene 61 on day 7. The script supervisor marks these items and writes how each one must look in each scene.

**[S13] The question that started this project.** On the evening of day 6, Hana Samir (Salma) calls: she is sick and cannot come on 7 and 8 March. Nour asks: *"Which scenes can we still shoot on those days, which must move, and whose call sheet do we change?"* Today this takes the AD two hours with paper and phone calls. The database must answer it in seconds.

**[S14] What is in the database today.** The project starts while preparation is still going on, so the database holds what is ready now, and the script row keeps the targets (120 scenes, 40 days). The script supervisor has broken down 20 of the 120 scenes so far. The AD has fixed the dates of the first 15 of the 40 shooting days (1 to 15 March 2027): days 1 to 8 are fully planned, with 20 schedule rows for 19 different scenes (scene 42 has two rows, and scene 77 has no date yet), and days 9 to 15 have a date, a crew call and an empty DRAFT call sheet. 17 characters are written; 16 of them are cast with 15 actors (Laila Hosny plays two, and the ticket inspector is not cast yet). The location manager has scouted 15 places and holds 17 permits for them. The crew is 15 people in 10 jobs, and the props team has listed 18 items.

---

## What the client needs (the three required questions)

| Client question | Story | Query |
|---|---|---|
| Which scenes need actor A on day D? | [S3][S7] | Q1 |
| On which days has the permit of location L expired? | [S5] | Q2 |
| Which props are used in scenes shot on different days? | [S12] | Q3 |
| If an actor is unavailable for two days, which scenes can still be shot? | [S4][S13] | Q4 and the procedure `sp_actor_unavailable` |

## Story to design: where each paragraph lives

| Story | Tables | Rules and extras | Queries |
|---|---|---|---|
| [S1] film | script | 120 scenes / 40 days as columns | |
| [S2] scenes | scene | INT/EXT and DAY/DUSK/NIGHT checks; scene number unique per script | Q8 |
| [S3] cast | actor, film_character, scene_character | actor_id in film_character, NULL while not cast | Q1, Q9 |
| [S4] busy days | actor_unavailability | store only the shooting days NOT free (date -> shooting_day) | Q4, Q5 |
| [S5] permits | location, permit | status ACTIVE/PENDING/REVOKED; valid_to >= valid_from | Q2, Q2b |
| [S6] travel | location.travel_min_from_base | one number per place, from the base | Q8 |
| [S7] out of order | shooting_day, scene_schedule | location chosen per schedule row; (scene, day) unique so a scene can span two days | Q8 |
| [S8] changes | scene_schedule.status | PLANNED/SHOT/POSTPONED/CANCELLED | Q9 |
| [S9] call sheet | call_sheet, call_sheet_line | one sheet per day; REVISED; trigger blocks calling a busy actor | Q7 |
| [S10] crew | crew_role, crew_member, crew_unavailability | is_essential; days off -> shooting_day | Q6 |
| [S11] equipment | equipment, scene_equipment | quantity > 0 | Q10 |
| [S12] continuity | equipment.needs_continuity, scene_equipment.continuity_note | only props and costumes can be continuity items | Q3, Q3b |
| [S13] the question | (all of the above) | sp_actor_unavailable | Q4 |
| [S14] the database today | script (targets) and every table (what is ready now) | 20 of 120 scenes, 15 of 40 days | COUNT on any table |
