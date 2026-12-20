# BONUS: System design (optional, +5 marks)

This folder is the **bonus part** of the Information Modeling project (Idea 9, Scene 42). It is kept apart from the core project on purpose: the core deliverables (`Solution_Document.docx`, `diagrams/`, `sql/`, `outputs/`) are outside this folder and are not changed by the bonus.

The bonus counts only if the core design is complete ("core first" rule). It reuses the 17 tables of `sql/01_schema.sql` with the same names, and every service and pattern points to a story paragraph [S1] to [S14] of `00_Story_Business_Case.md`.

## Files

| File | What it is |
|---|---|
| `Bonus_System_Design.docx` | **The bonus deliverable**: system design document, 7 pages including diagrams (the limit is 8) |
| `Bonus_System_Design.pdf` | The same document as PDF |
| `Bonus_Defence_Guide.md` | Short questions and answers, so any member can explain any service or pattern |
| `diagrams/01_architecture.png` | Architecture: clients, API gateway, 6 services, their databases, broker, cache, external systems |
| `diagrams/02_sequence_actor_unavailable.png` | Critical flow: an actor becomes unavailable (sequence diagram) |
| `diagrams/03` to `07` | Class diagrams of the 5 patterns: API Gateway, Database per Service, Publish-Subscribe, State, Strategy |
| `diagrams/source/*.puml` | PlantUML sources of every diagram, to edit them |

## Where each bonus requirement is answered

| Requirement (bonus spec) | Section of the document |
|---|---|
| 1. Services (4 to 7) and the table-to-service ownership table | 1 |
| 2. Architecture diagram (sync and async drawn differently, labelled arrows) | 2 |
| 3. Communication: one cross-service query (Q1, scenes that need actor A on day D) | 3 |
| 4. At least 4 design patterns (at least 1 architectural, at least 2 object-oriented) with class diagrams | 4 |
| 5. Critical flow of Idea 9 with a sequence diagram and "what if a service is down" | 5 |
| 6. Security: roles, what each can see or do, where it is checked | 6 |

## The 6 services in one line each

1. **Script & Cast**: script, scene, film_character, actor, scene_character, actor_unavailability
2. **Locations & Permits**: location, permit
3. **Scheduling** (core): shooting_day, scene_schedule, call_sheet, call_sheet_line
4. **Crew**: crew_role, crew_member, crew_unavailability
5. **Props & Continuity**: equipment, scene_equipment
6. **Notification** (supporting): owns none of the 17 tables

6 + 2 + 4 + 3 + 2 = 17: every table has exactly one owner.

## Redraw the diagrams

`java -jar plantuml.jar -tpng diagrams/source/*.puml`
