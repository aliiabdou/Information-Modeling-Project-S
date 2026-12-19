-- 04_queries.sql: 10 queries that prove the model answers the producer's questions.
-- Q1, Q2 and Q3 are the three queries required by the spec. Q4 is the question from the story [S13].
-- Change the literal values to try other cases.
USE Scene42Simple;
GO

-- Q1 (required). Scenes that need actor A on day D.  A = Youssef Adel (1), D = 2027-03-02.
PRINT '=== Q1. Scenes that need actor A on day D.  A = Youssef Adel (1), D = 2027-03-02.';
SELECT scene_number, character_name, start_time, status
FROM v_schedule_actor
WHERE actor_id = 1 AND shoot_date = '2027-03-02'
ORDER BY start_time;
GO

-- Q2 (required). Days on which the permit of location L has expired.  L = Ramses Railway Station (2).
PRINT '=== Q2. Days on which the permit of location L has expired.  L = Ramses Railway Station (2).';
-- A day counts when a scene is scheduled there and no ACTIVE permit covers that date.
SELECT DISTINCT sd.day_number, sd.shoot_date, l.location_name,
       (SELECT MAX(p.valid_to) FROM permit p
        WHERE p.location_id = l.location_id AND p.status = 'ACTIVE' AND p.valid_to < sd.shoot_date) AS last_active_permit_ended
FROM scene_schedule ss
JOIN shooting_day sd ON sd.shooting_day_id = ss.shooting_day_id
JOIN location l      ON l.location_id = ss.location_id
WHERE ss.location_id = 2
  AND ss.status <> 'CANCELLED'
  AND NOT EXISTS (SELECT 1 FROM permit p
                  WHERE p.location_id = ss.location_id AND p.status = 'ACTIVE'
                    AND sd.shoot_date BETWEEN p.valid_from AND p.valid_to)
ORDER BY sd.shoot_date;
GO

-- Q2b. The same check for every location (also catches a REVOKED permit).
PRINT '=== Q2b. The same check for every location (also catches a REVOKED permit).';
SELECT l.location_name, sd.shoot_date, COUNT(*) AS scenes_without_permit
FROM scene_schedule ss
JOIN shooting_day sd ON sd.shooting_day_id = ss.shooting_day_id
JOIN location l      ON l.location_id = ss.location_id
WHERE ss.status <> 'CANCELLED'
  AND NOT EXISTS (SELECT 1 FROM permit p
                  WHERE p.location_id = ss.location_id AND p.status = 'ACTIVE'
                    AND sd.shoot_date BETWEEN p.valid_from AND p.valid_to)
GROUP BY l.location_name, sd.shoot_date
ORDER BY sd.shoot_date;
GO

-- Q3 (required). Props and costumes used in scenes shot on different days (continuity).
PRINT '=== Q3. Props and costumes used in scenes shot on different days (continuity).';
SELECT e.equipment_name, e.equipment_type,
       COUNT(DISTINCT ss.shooting_day_id) AS shooting_days,
       COUNT(DISTINCT se.scene_id)        AS scenes,
       MIN(sd.shoot_date) AS first_day, MAX(sd.shoot_date) AS last_day
FROM equipment e
JOIN scene_equipment se ON se.equipment_id = e.equipment_id
JOIN scene_schedule ss  ON ss.scene_id = se.scene_id AND ss.status <> 'CANCELLED'
JOIN shooting_day sd    ON sd.shooting_day_id = ss.shooting_day_id
WHERE e.needs_continuity = 1
GROUP BY e.equipment_id, e.equipment_name, e.equipment_type
HAVING COUNT(DISTINCT ss.shooting_day_id) > 1
ORDER BY shooting_days DESC, e.equipment_name;
GO

-- Q3b. The continuity sheet of one item: how the leather jacket (8) must look, in script order, with the shoot day.
PRINT '=== Q3b. The continuity sheet of one item: how the leather jacket (8) must look, in script order, with the shoot day.';
SELECT s.scene_number, sd.shoot_date, se.continuity_note
FROM scene_equipment se
JOIN scene s           ON s.scene_id = se.scene_id
JOIN scene_schedule ss ON ss.scene_id = s.scene_id AND ss.status <> 'CANCELLED'
JOIN shooting_day sd   ON sd.shooting_day_id = ss.shooting_day_id
WHERE se.equipment_id = 8
ORDER BY s.scene_number, sd.shoot_date;
GO

-- Q4 (story [S13]). If actor A is unavailable for two days, which scenes on those days can still be shot?
PRINT '=== Q4. If actor A is unavailable for two days, which scenes on those days can still be shot?';
-- A = Hana Samir (2), days 2027-03-07 and 2027-03-08. Known unavailability of other actors is also checked.
SELECT sd.shoot_date, s.scene_number, s.heading,
       CASE WHEN EXISTS (SELECT 1 FROM v_schedule_actor va
                         WHERE va.scene_schedule_id = ss.scene_schedule_id
                           AND (va.actor_id = 2
                                OR EXISTS (SELECT 1 FROM actor_unavailability au
                                           WHERE au.actor_id = va.actor_id AND au.unavailable_date = va.shoot_date)))
            THEN 'BLOCKED' ELSE 'CAN BE SHOT' END AS result
FROM scene_schedule ss
JOIN scene s         ON s.scene_id = ss.scene_id
JOIN shooting_day sd ON sd.shooting_day_id = ss.shooting_day_id
WHERE sd.shoot_date BETWEEN '2027-03-07' AND '2027-03-08'
  AND ss.status = 'PLANNED'
ORDER BY sd.shoot_date, ss.start_time;
GO

-- Q5. Schedule clashes: planned scenes that need an actor on a day the actor is not free.
PRINT '=== Q5. Schedule clashes: planned scenes that need an actor on a day the actor is not free.';
SELECT va.shoot_date, va.scene_number, va.actor_name, va.character_name, au.reason
FROM v_schedule_actor va
JOIN actor_unavailability au ON au.actor_id = va.actor_id AND au.unavailable_date = va.shoot_date
WHERE va.status = 'PLANNED'
ORDER BY va.shoot_date, va.scene_number;
GO

-- Q6. Days on which an essential crew role has nobody available (the day cannot start).
PRINT '=== Q6. Days on which an essential crew role has nobody available (the day cannot start).';
SELECT sd.day_number, sd.shoot_date, r.role_name
FROM shooting_day sd
CROSS JOIN crew_role r
WHERE r.is_essential = 1
  AND NOT EXISTS (SELECT 1 FROM crew_member m
                  WHERE m.crew_role_id = r.crew_role_id
                    AND NOT EXISTS (SELECT 1 FROM crew_unavailability cu
                                    WHERE cu.crew_member_id = m.crew_member_id
                                      AND cu.unavailable_date = sd.shoot_date))
ORDER BY sd.shoot_date, r.role_name;
GO

-- Q7. The call sheet of day 2: crew call, then each actor's call time and the scenes they are in.
PRINT '=== Q7. The call sheet of day 2: crew call, then each actor''s call time and the scenes they are in.';
SELECT sd.shoot_date, sd.crew_call_time, cs.status AS sheet_status, a.full_name AS actor, l.call_time,
       STRING_AGG(CAST(va.scene_number AS VARCHAR(5)), ', ') WITHIN GROUP (ORDER BY va.start_time) AS scenes
FROM call_sheet cs
JOIN shooting_day sd     ON sd.shooting_day_id = cs.shooting_day_id
JOIN call_sheet_line l   ON l.call_sheet_id = cs.call_sheet_id
JOIN actor a             ON a.actor_id = l.actor_id
LEFT JOIN v_schedule_actor va ON va.shooting_day_id = cs.shooting_day_id AND va.actor_id = l.actor_id
                             AND va.status <> 'CANCELLED'
WHERE sd.day_number = 2
GROUP BY sd.shoot_date, sd.crew_call_time, cs.status, a.full_name, l.call_time
ORDER BY l.call_time, a.full_name;
GO

-- Q8. Shooting order is not script order: the plan per day, with the place and the drive from the base.
PRINT '=== Q8. Shooting order is not script order: the plan per day, with the place and the drive from the base.';
SELECT sd.day_number, ss.start_time, s.scene_number, s.time_of_day, l.location_name, l.travel_min_from_base, ss.status
FROM scene_schedule ss
JOIN scene s         ON s.scene_id = ss.scene_id
JOIN shooting_day sd ON sd.shooting_day_id = ss.shooting_day_id
JOIN location l      ON l.location_id = ss.location_id
ORDER BY sd.day_number, ss.start_time;
GO

-- Q9. What is not ready: scenes with no (active) schedule, and scenes with a character that is not cast yet.
PRINT '=== Q9. What is not ready: scenes with no (active) schedule, and scenes with a character that is not cast yet.';
SELECT s.scene_number, s.heading, 'not scheduled' AS problem
FROM scene s
WHERE NOT EXISTS (SELECT 1 FROM scene_schedule ss WHERE ss.scene_id = s.scene_id AND ss.status IN ('PLANNED','SHOT'))
UNION ALL
SELECT s.scene_number, s.heading, N'character not cast: ' + c.character_name
FROM scene s
JOIN scene_character sc ON sc.scene_id = s.scene_id
JOIN film_character c   ON c.character_id = sc.character_id
WHERE c.actor_id IS NULL
ORDER BY scene_number;
GO

-- Q10. Truck list: vehicles and props to load for each day (planned scenes only).
PRINT '=== Q10. Truck list: vehicles and props to load for each day (planned scenes only).';
SELECT sd.day_number, e.equipment_type, e.equipment_name, MAX(se.quantity) AS quantity
FROM scene_schedule ss
JOIN shooting_day sd    ON sd.shooting_day_id = ss.shooting_day_id
JOIN scene_equipment se ON se.scene_id = ss.scene_id
JOIN equipment e        ON e.equipment_id = se.equipment_id
WHERE ss.status = 'PLANNED' AND e.equipment_type IN ('VEHICLE','PROP')
GROUP BY sd.day_number, e.equipment_type, e.equipment_name
ORDER BY sd.day_number, e.equipment_type, e.equipment_name;
GO
