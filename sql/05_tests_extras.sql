-- 05_tests_extras.sql: tests the trigger and the procedure from 03_extras.sql.
-- Every test runs inside a transaction that is rolled back, so the sample data does not change.
USE Scene42Simple;
GO
SET NOCOUNT ON;
GO

-- Test 1. The trigger refuses a call sheet line for an actor who is not free that day.
-- Tamer Fouad (3) is busy on 2027-03-06 (day 6, call sheet 6).
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO call_sheet_line (call_sheet_id, actor_id, call_time) VALUES (6, 3, '06:30');
    PRINT 'Test 1 FAILED: the line was accepted.';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'Test 1 PASSED: refused with "' + ERROR_MESSAGE() + '"';
END CATCH;
GO

-- Test 2. The trigger accepts a line for an actor who is free.
BEGIN TRANSACTION;
INSERT INTO call_sheet_line (call_sheet_id, actor_id, call_time) VALUES (6, 5, '07:00');
IF EXISTS (SELECT 1 FROM call_sheet_line WHERE call_sheet_id = 6 AND actor_id = 5)
    PRINT 'Test 2 PASSED: a free actor can be added.';
ELSE
    PRINT 'Test 2 FAILED.';
ROLLBACK TRANSACTION;
GO

-- Test 3. Critical flow: Hana Samir (2) is sick on 2027-03-07 and 2027-03-08.
BEGIN TRANSACTION;
PRINT 'Test 3: scenes postponed by sp_actor_unavailable:';
EXEC dbo.sp_actor_unavailable @actor_id = 2, @from_date = '2027-03-07', @to_date = '2027-03-08', @reason = N'Sick';

IF (SELECT COUNT(*) FROM scene_schedule WHERE status = 'POSTPONED') = 3
    PRINT 'Test 3a PASSED: 3 scenes postponed (50, 61, 45).';
ELSE
    PRINT 'Test 3a FAILED.';

IF NOT EXISTS (SELECT 1 FROM call_sheet_line WHERE actor_id = 2 AND call_sheet_id IN (7, 8))
   AND (SELECT COUNT(*) FROM call_sheet WHERE call_sheet_id IN (7, 8) AND status = 'REVISED') = 2
    PRINT 'Test 3b PASSED: Hana removed from call sheets 7 and 8, both REVISED.';
ELSE
    PRINT 'Test 3b FAILED.';

IF (SELECT status FROM scene_schedule WHERE scene_schedule_id = 19) = 'PLANNED'
    PRINT 'Test 3c PASSED: scene 44 on day 8 (no Hana) is still PLANNED.';
ELSE
    PRINT 'Test 3c FAILED.';

ROLLBACK TRANSACTION;
GO

-- Test 4. The procedure refuses a date range that ends before it starts.
BEGIN TRY
    EXEC dbo.sp_actor_unavailable @actor_id = 2, @from_date = '2027-03-08', @to_date = '2027-03-07';
    PRINT 'Test 4 FAILED: no error.';
END TRY
BEGIN CATCH
    PRINT 'Test 4 PASSED: refused with "' + ERROR_MESSAGE() + '"';
END CATCH;
GO

-- Test 5. A CHECK constraint: a vehicle cannot be a continuity item.
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO equipment (equipment_id, equipment_name, equipment_type, needs_continuity) VALUES (99, N'Test van', 'VEHICLE', 1);
    PRINT 'Test 5 FAILED: accepted.';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'Test 5 PASSED: refused by ck_equipment_continuity.';
END CATCH;
GO
