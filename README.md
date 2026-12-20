# Scene 42: Film Production Schedule

**Information Modeling project (Idea 9).** A SQL Server database that plans a film shoot: scenes, cast, locations and permits, call sheets, crew, equipment and continuity.

> *Hana calls on the evening of day 6: she is sick for two days. Which scenes can still be shot, which must move, and whose call sheet changes?* Today that takes two hours of paper and phone calls. The database answers it in seconds.

The whole project (core + bonus) is told as one story, so every design choice can be traced back to the business case. The film, the company and all people are fictional.

**Start here:** [`00_Story_Business_Case.md`](00_Story_Business_Case.md). Tables, decisions and queries point to a paragraph tag, [S1] to [S14], in that story.

## Contents

| Path | What it is |
|---|---|
| [`00_Story_Business_Case.md`](00_Story_Business_Case.md) | The client's story, and a map from each paragraph to tables and queries |
| [`Solution_Document.docx`](Solution_Document.docx) | Full solution: interview, entities, relationships, decisions, E-R, 3NF model, normalization, query results, problems log, extras, change requests |
| [`diagrams/`](diagrams) | Conceptual E-R and logical model (17 tables, in 3 areas), with the Python sources that draw them |
| [`sql/`](sql) | SQL Server 2022 scripts |
| [`outputs/`](outputs) | Saved results of the queries and tests |
| [`Bonus/`](Bonus) | Bonus part, kept separate: system design (7 pages, `.docx` and `.pdf`): 6 services, 5 patterns, critical flow, roles, diagrams; [`README`](Bonus/README.md) and [`Bonus_Defence_Guide.md`](Bonus/Bonus_Defence_Guide.md) |
| [`Team_Guide_AR.md`](Team_Guide_AR.md) | Team-only defence guide (Arabic) |

## Diagrams

![Conceptual E-R diagram](diagrams/er_diagram.png)

Logical model by area: [A](diagrams/relational_model_A.png) · [B](diagrams/relational_model_B.png) · [C](diagrams/relational_model_C.png)

## How to run

Needs SQL Server 2022 on `localhost` with Windows authentication. Open the scripts in SSMS and run them in order, or run these from inside `sql/`:

```
sqlcmd -S localhost -E -i 00_create_db.sql
sqlcmd -S localhost -E -i 01_schema.sql
sqlcmd -S localhost -E -i 02_data.sql
sqlcmd -S localhost -E -i 03_extras.sql
sqlcmd -S localhost -E -i 04_queries.sql
sqlcmd -S localhost -E -i 05_tests_extras.sql
```

The database is called `Scene42Simple`. To start again, run `99_drop_all.sql` first.

## The three required questions

| Question | Query |
|---|---|
| Which scenes need actor A on day D? | Q1 |
| On which days has the permit of location L expired? | Q2 (and Q2b for every location) |
| Which props and costumes are used in scenes shot on different days? | Q3 |

All 10 queries (plus Q2b and Q3b) are in [`sql/04_queries.sql`](sql/04_queries.sql). Q4 and the procedure `sp_actor_unavailable` answer the sick-actor question above.

## In numbers

| | |
|---|---|
| Tables | 17 (3NF) |
| Sample data | 15 shooting days (1 to 15 March 2027), 15 locations, 20 of the 120 scenes |
| View / trigger / procedure | 1 / 1 / 1 |
| Queries | 10 (+ 2 variants), including the 3 required by Idea 9 |
| Bonus services / patterns | 6 / 5 |

## Team

| Member | Role |
|---|---|
| [@aliiabdou](https://github.com/aliiabdou) | Leader |
| [@amiraazzam25](https://github.com/amiraazzam25) | Member |
| [@Salma-Salah420](https://github.com/Salma-Salah420) | Member |
| [@0xZeinab](https://github.com/0xZeinab) | Member |
| [@AMRYB](https://github.com/AMRYB) | Member |
