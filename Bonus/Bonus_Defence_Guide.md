# Bonus defence guide (Scene 42 system design)

Short answers. Any member may be asked about any service or pattern, so everyone should read all of it together with `Bonus_System_Design.docx`. The tags [S1] to [S14] are the story paragraphs in `00_Story_Business_Case.md`.

## Services

**Q: Why these 6 services and not one per table?**
A: We split by the departments of a film production, the way the story is told: the script supervisor and casting [S2][S3], the location manager [S5], the assistant director (AD) [S7]-[S9], the production manager for crew [S10] and the props team [S11][S12]. Notification is a supporting service. One service per table would make 17 tiny services that call each other all the time.

**Q: Which service is the most important?**
A: Scheduling. It owns shooting_day, scene_schedule, call_sheet and call_sheet_line, and it answers the story's main question [S13]: which scenes can still be shot if an actor is unavailable.

**Q: Does every table have exactly one owner?**
A: Yes, all 17: Script & Cast 6, Locations & Permits 2, Scheduling 4, Crew 3, Props & Continuity 2. Notification owns none of them.

**Q: Why are actor and film_character in the same service?**
A: The cast link is the column actor_id in film_character (decision D1). Splitting them would put one foreign key across two services for a fact that casting owns alone.

**Q: What happens to foreign keys between services?**
A: Some foreign keys cross a service border, for example scene_schedule.scene_id -> scene, scene_schedule.location_id -> location, and actor_unavailability / crew_unavailability.unavailable_date -> shooting_day.shoot_date. SQL Server cannot check a foreign key into another database, so they become plain ID columns. The service checks them with a call (Scheduling asks Locations & Permits) or with a local copy filled by events (the cast copy in Scheduling; Script & Cast and Crew keep the list of shooting days that Scheduling publishes).

## Architecture and communication

**Q: How do you draw sync and async differently?**
A: Solid arrows are synchronous REST calls that wait for an answer. Dashed arrows are asynchronous events through the message broker (RabbitMQ). Every arrow is labelled with what it carries.

**Q: Explain the cross-service query.**
A: Q1, "scenes that need actor A on day D". The scenes of a day are in Scheduling; who plays which character in those scenes is in Script & Cast. Scheduling keeps a small read copy cast_copy (scene_id, actor_id). Script & Cast publishes CastChanged when a character is cast or a scene's characters change, and Scheduling updates its copy. So Q1 runs inside Scheduling with no call. Sample answer: Youssef Adel on 2 March 2027 is in scenes 40, 41, 42 and 24.

**Q: Why a copy and not a call?**
A: The AD builds call sheets every evening and must keep working even if Script & Cast is down [S9]. Cast changes are rare, schedule reads are many, so the copy is cheap. The cost is that the copy can be a few seconds old, which is fine for planning.

**Q: Which services talk directly?**
A: Clients -> gateway -> services, and Scheduling -> Locations & Permits ("is location L allowed on date D?", Q2 [S5]). The permit check is direct because the AD must get the answer before saving the schedule. Everything else is events: CastChanged and ActorUnavailabilityAdded (Script & Cast -> Scheduling), CrewUnavailabilityAdded (Crew -> Scheduling), ActorUnavailable (Scheduling -> Script & Cast), CallSheetRevised (Scheduling -> Notification).

**Q: Why is there no payment system?**
A: No payment happens in our story, and we store no costs (decision D18).

**Q: Why a cache?**
A: On the morning of a shooting day the whole cast and crew open the same call sheet at the same time [S9], so today's call sheet is kept in a Redis cache.

## Patterns

**Q: Which patterns and of what type?**
A: Five. Architectural: API Gateway, Database per Service, Publish-Subscribe. Object-oriented: State, Strategy. The spec asks for at least 4, with at least 1 architectural and at least 2 object-oriented.

**Q: API Gateway: what problem?**
A: Actors, crew and office staff all use the system from phones and laptops [S9]. Without one entry point every service would check logins itself. The gateway checks the token and the role once, then forwards the request to one service.

**Q: Database per Service: what problem?**
A: Each department owns its own facts (casting owns who plays whom, the location manager owns permits). Each service has its own database and is the only one that writes its tables; the others get the data by events or by REST.

**Q: Publish-Subscribe vs a direct call?**
A: When a call sheet changes, several things must happen (actors are told, the busy days are recorded) and the AD must not wait for them [S9][S13]. Scheduling publishes ActorUnavailable and CallSheetRevised once and does not need to know who listens; Script & Cast and Notification subscribe.

**Q: State: where and why?**
A: Class SceneSchedule in Scheduling, one row of scene_schedule. Status is PLANNED, SHOT, POSTPONED or CANCELLED [S8], and not every change is allowed: a SHOT scene cannot be postponed, a POSTPONED scene can be planned again. Each status is a class that allows or refuses each action, instead of long if/else blocks.

**Q: Strategy: where and why?**
A: NotificationService. "The actors must be told" [S9], but some prefer SMS, some e-mail, some app notifications. The service picks a ChannelStrategy (SmsChannel, EmailChannel, PushChannel) from the person's preference. Adding WhatsApp later means one new class.

## Critical flow

**Q: Walk through "an actor becomes unavailable".**
A: The AD reports that Hana Samir is sick on 7 and 8 March [S13] -> the gateway checks the token and the AD role and calls Scheduling -> Scheduling finds the planned scenes that need her from its cast copy (50, 61 and 45) -> in one database transaction it marks them POSTPONED, removes her from call sheets 7 and 8, marks them REVISED and writes the events to an outbox table -> the AD gets the answer at once (scene 44 can still be shot) -> the events go to the broker: Script & Cast records her busy days, Notification texts the new call times. This is the same logic as the stored procedure sp_actor_unavailable in `sql/03_extras.sql`.

**Q: What if Scheduling is down?**
A: The gateway returns 503 and nothing is changed, because the change is one transaction. The AD tries again.

**Q: What if Script & Cast or Notification is down?**
A: The AD still gets the answer, because Scheduling uses its own copy. The events wait in the broker and are handled when the service is back.

**Q: What if the broker is down?**
A: The events stay in Scheduling's outbox table and are sent when the broker is back, so no event is lost.

## Security

**Q: Which roles are there?**
A: Producer, Assistant Director, Script supervisor, Location manager, Production manager, Actor, Crew member and Admin. For example an actor sees only their own call times and scenes; a crew member sees the day's call sheet without the actors' phone numbers; the admin manages users but sees no film data.

**Q: Where are permissions checked?**
A: In four layers: (1) the identity provider gives a token with the role and, for actors and crew, their own id; (2) the API Gateway checks role and route (only an AD may POST to /schedule/actor-unavailable); (3) each service checks the data (an actor only gets call sheet lines with their own actor_id); (4) the database: each service connects with its own SQL login that can only reach its own database.
