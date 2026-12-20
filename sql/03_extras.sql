-- 03_extras.sql: one view, one trigger and one stored procedure. Each one answers a sentence of the story.
USE Scene42Simple;
GO

-- [S3][S7] v_schedule_actor: who must be on set for each scheduled scene (schedule -> scene -> character -> actor).
-- Used by queries Q1, Q4, Q5 and by the procedure below. Uncast characters have no actor, so they are left out here
-- (query Q9 lists them).
CREATE VIEW v_schedule_actor AS
SELECT ss.scene_schedule_id, ss.scene_id, s.scene_number, ss.shooting_day_id, sd.day_number, sd.shoot_date,
       ss.location_id, ss.start_time, ss.status, c.character_id, c.character_name, c.actor_id, a.full_name AS actor_name
FROM scene_schedule ss
JOIN scene s            ON s.scene_id = ss.scene_id
JOIN shooting_day sd    ON sd.shooting_day_id = ss.shooting_day_id
JOIN scene_character sc ON sc.scene_id = ss.scene_id
JOIN film_character c   ON c.character_id = sc.character_id
JOIN actor a            ON a.actor_id = c.actor_id;
GO

-- [S4][S9] trg_call_sheet_line_check: the AD must never call an actor on a day the agent said is not free.
CREATE TRIGGER trg_call_sheet_line_check ON call_sheet_line
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1
               FROM inserted i
               JOIN call_sheet cs           ON cs.call_sheet_id = i.call_sheet_id
               JOIN shooting_day sd         ON sd.shooting_day_id = cs.shooting_day_id
               JOIN actor_unavailability au ON au.actor_id = i.actor_id AND au.unavailable_date = sd.shoot_date)
    BEGIN
        RAISERROR (N'This actor is not available on that day. Remove the line or change the day.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

-- [S8][S9][S13] sp_actor_unavailable: "an actor becomes unavailable: find the affected scenes and update the call sheet".
-- 1. records the unavailable shooting days, 2. postpones the planned scenes that need the actor on those days,
-- 3. removes the actor from those days' call sheets and marks them REVISED, 4. returns the affected scenes.
-- Everything runs in one transaction, so it is all done or nothing is done.
CREATE PROCEDURE dbo.sp_actor_unavailable
    @actor_id  INT,
    @from_date DATE,
    @to_date   DATE,
    @reason    NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @to_date < @from_date
    BEGIN
        RAISERROR (N'to_date must be on or after from_date.', 16, 1);
        RETURN;
    END;

    DECLARE @affected TABLE (scene_schedule_id INT PRIMARY KEY);

    BEGIN TRANSACTION;

    -- 1. one row per shooting day in the range that is not recorded yet
    --    (unavailable_date is a foreign key to shooting_day, so only shooting days are stored)
    INSERT INTO actor_unavailability (actor_id, unavailable_date, reason)
    SELECT @actor_id, sd.shoot_date, @reason
    FROM shooting_day sd
    WHERE sd.shoot_date BETWEEN @from_date AND @to_date
      AND NOT EXISTS (SELECT 1 FROM actor_unavailability au
                      WHERE au.actor_id = @actor_id AND au.unavailable_date = sd.shoot_date);

    -- 2. planned scenes that need this actor in the range
    INSERT INTO @affected (scene_schedule_id)
    SELECT DISTINCT scene_schedule_id
    FROM v_schedule_actor
    WHERE actor_id = @actor_id AND status = 'PLANNED' AND shoot_date BETWEEN @from_date AND @to_date;

    UPDATE scene_schedule SET status = 'POSTPONED'
    WHERE scene_schedule_id IN (SELECT scene_schedule_id FROM @affected);

    -- 3. update the call sheets of those days
    UPDATE cs SET status = 'REVISED', last_updated = SYSDATETIME()
    FROM call_sheet cs
    JOIN shooting_day sd ON sd.shooting_day_id = cs.shooting_day_id
    WHERE sd.shoot_date BETWEEN @from_date AND @to_date
      AND EXISTS (SELECT 1 FROM call_sheet_line l WHERE l.call_sheet_id = cs.call_sheet_id AND l.actor_id = @actor_id);

    DELETE l
    FROM call_sheet_line l
    JOIN call_sheet cs   ON cs.call_sheet_id = l.call_sheet_id
    JOIN shooting_day sd ON sd.shooting_day_id = cs.shooting_day_id
    WHERE l.actor_id = @actor_id AND sd.shoot_date BETWEEN @from_date AND @to_date;

    COMMIT TRANSACTION;

    -- 4. report: what was postponed
    SELECT sd.shoot_date, s.scene_number, s.heading, ss.status
    FROM @affected f
    JOIN scene_schedule ss ON ss.scene_schedule_id = f.scene_schedule_id
    JOIN scene s           ON s.scene_id = ss.scene_id
    JOIN shooting_day sd   ON sd.shooting_day_id = ss.shooting_day_id
    ORDER BY sd.shoot_date, ss.start_time;
END;
GO
