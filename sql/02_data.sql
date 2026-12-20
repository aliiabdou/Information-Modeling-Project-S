-- 02_data.sql: sample data. The film, the people and all dates are fictional.
-- [S14] What is ready today: the first 15 of the 40 shooting days (2027-03-01 to 2027-03-15) and 20 of the 120 scenes.
-- Days 1 to 8 are fully planned. Days 9 to 15 exist with a DRAFT call sheet, but no scene is scheduled on them yet.
-- Awkward cases on purpose (each is used by a query in 04_queries.sql):
--   * scene 42 is shot on two days (day 2 and day 6)                       [S7]
--   * script order is not shooting order (day 1 shoots 3, 5, 7, 90)         [S7]
--   * "EXT. ALEXANDRIA STATION" (scene 45) is shot at Ramses station, Cairo [S7]
--   * one actor plays two characters (Laila Hosny)                          [S3]
--   * one character is not cast yet (Ticket inspector)                      [S3]
--   * Ramses permit expired on 03-03, renewal still PENDING                [S5]
--   * Khan El-Khalili permit was REVOKED                                    [S5]
--   * Tamer Fouad is busy on 03-06 but scene 42 (day 6) still needs him     [S4]
--   * the only sound mixer is sick on 03-05, script supervisor off on 03-08 [S10]
--   * the leather jacket is clean before scene 41 and torn after it         [S12]
--   * scene 21 was cancelled, scene 77 is not scheduled yet                 [S8]
USE Scene42Simple;
GO

INSERT INTO script VALUES (1, N'Last Train to Alexandria', 120, 40, '2027-03-01');

INSERT INTO scene (scene_id, script_id, scene_number, heading, int_ext, time_of_day, est_minutes) VALUES
( 1, 1,  3, N'INT. KARIM''S APARTMENT - KITCHEN',       'INT', 'DAY',   4),
( 2, 1,  5, N'EXT. SHUBRA STREET',                      'EXT', 'DAY',   3),
( 3, 1,  7, N'INT. KARIM''S APARTMENT - LIVING ROOM',   'INT', 'NIGHT', 5),
( 4, 1, 12, N'EXT. KHAN EL-KHALILI - SPICE ALLEY',      'EXT', 'DAY',   3),
( 5, 1, 15, N'EXT. KHAN EL-KHALILI - CAFE',             'EXT', 'DAY',   6),
( 6, 1, 18, N'INT. POLICE STATION - OFFICE',            'INT', 'DAY',   4),
( 7, 1, 21, N'INT. POLICE STATION - CELL',              'INT', 'DAY',   3),
( 8, 1, 24, N'EXT. NILE CORNICHE',                      'EXT', 'DUSK',  4),
( 9, 1, 30, N'EXT. NILE CORNICHE - PARKING',            'EXT', 'NIGHT', 3),
(10, 1, 33, N'EXT. NILE CORNICHE - BIKE CHASE',         'EXT', 'NIGHT', 5),
(11, 1, 40, N'INT. RAMSES STATION - MAIN HALL',         'INT', 'DAY',   5),
(12, 1, 41, N'EXT. RAMSES STATION - PLATFORM 4',        'EXT', 'DAY',   4),
(13, 1, 42, N'EXT. RAMSES STATION - TRAIN CHASE',       'EXT', 'DAY',  12),
(14, 1, 43, N'INT. TRAIN CARRIAGE - SECOND CLASS',      'INT', 'DAY',   6),
(15, 1, 44, N'INT. TRAIN CARRIAGE - CORRIDOR',          'INT', 'DAY',   4),
(16, 1, 45, N'EXT. ALEXANDRIA STATION',                 'EXT', 'DAY',   3),
(17, 1, 50, N'EXT. MONTAZA GARDENS - BENCH',            'EXT', 'DAY',   4),
(18, 1, 61, N'EXT. MONTAZA GARDENS - SEA WALL',         'EXT', 'DUSK',  5),
(19, 1, 77, N'INT. HOSPITAL - ROOM 12',                 'INT', 'DAY',   4),
(20, 1, 90, N'INT. KARIM''S APARTMENT - LIVING ROOM',   'INT', 'NIGHT', 6);

INSERT INTO actor (actor_id, full_name, phone) VALUES
( 1, N'Youssef Adel',  '0100-000-0001'),
( 2, N'Hana Samir',    '0100-000-0002'),
( 3, N'Tamer Fouad',   '0100-000-0003'),
( 4, N'Laila Hosny',   '0100-000-0004'),
( 5, N'Sherif Ramzy',  '0100-000-0005'),
( 6, N'Mahmoud Gaber', '0100-000-0006'),
( 7, N'Rana Magdy',    '0100-000-0007'),
( 8, N'Omar Kassem',   '0100-000-0008'),
( 9, N'Ziad Nabil',    '0100-000-0009'),
(10, N'Nadia Farid',   '0100-000-0010'),
(11, N'Wael Shawky',   '0100-000-0011'),
(12, N'Medhat Saleh',  '0100-000-0012'),
(13, N'Ihab Tawfik',   '0100-000-0013'),
(14, N'Gamal Selim',   '0100-000-0014'),
(15, N'Soha Ezzat',    '0100-000-0015');

INSERT INTO film_character (character_id, script_id, character_name, actor_id) VALUES
( 1, 1, N'Karim',                  1),
( 2, 1, N'Salma',                  2),
( 3, 1, N'Asem',                   3),
( 4, 1, N'Umm Karim',              4),
( 5, 1, N'Inspector Raafat',       5),
( 6, 1, N'Taxi driver',            6),
( 7, 1, N'Dina',                   7),
( 8, 1, N'Station master',         8),
( 9, 1, N'Karim (stunt double)',   9),
(10, 1, N'Nurse Mona',            10),
(11, 1, N'Old woman on the train', 4),     -- same actor as Umm Karim
(12, 1, N'Ticket inspector',    NULL),     -- not cast yet
(13, 1, N'Doctor Fathy',          11),
(14, 1, N'Hospital guard',        12),
(15, 1, N'Officer Sabry',         13),
(16, 1, N'Cellmate',              14),
(17, 1, N'Lawyer Hoda',           15);

INSERT INTO scene_character (scene_id, character_id) VALUES
(1,1),(1,4),
(2,1),(2,6),
(3,1),(3,2),
(4,2),(4,7),
(5,1),(5,2),(5,3),
(6,5),(6,1),
(7,5),(7,3),(7,15),(7,16),(7,17),
(8,1),(8,2),
(9,3),(9,5),
(10,1),(10,9),(10,3),
(11,1),(11,8),(11,2),
(12,1),(12,3),
(13,1),(13,9),(13,3),(13,12),
(14,1),(14,2),(14,11),
(15,1),(15,3),
(16,1),(16,2),
(17,2),(17,7),(17,10),
(18,1),(18,2),
(19,1),(19,10),(19,4),(19,13),(19,14),
(20,1),(20,4),(20,2);

INSERT INTO location (location_id, location_name, city, travel_min_from_base) VALUES
(1, N'Studio Misr - Stage 2',     N'Giza',       0),
(2, N'Ramses Railway Station',    N'Cairo',     35),
(3, N'Nile Corniche - Maadi',     N'Cairo',     25),
(4, N'Khan El-Khalili',           N'Cairo',     40),
(5, N'Old apartment - Shubra',    N'Cairo',     45),
(6, N'Montaza Gardens',           N'Alexandria',180),
-- places of later scenes; scouted, not used in days 1 to 8 yet
( 7, N'Abdeen Palace Square',      N'Cairo',     30),
( 8, N'Cairo Tower',               N'Cairo',     20),
( 9, N'Qasr El Nil Bridge',        N'Cairo',     20),
(10, N'Al-Azhar Park',             N'Cairo',     35),
(11, N'Downtown cafe - Talaat Harb', N'Cairo',   25),
(12, N'Old hospital - Abbasiya',   N'Cairo',     40),
(13, N'Desert road - km 60',       N'Giza',      70),
(14, N'Stanley Bridge',            N'Alexandria',185),
(15, N'Alexandria Corniche',       N'Alexandria',180);

INSERT INTO permit (permit_id, location_id, permit_number, valid_from, valid_to, status) VALUES
(1, 1, 'STU-2027-014',  '2027-02-15', '2027-04-30', 'ACTIVE'),   -- studio rental contract
(2, 2, 'CAI-RR-0301',   '2027-03-01', '2027-03-03', 'ACTIVE'),   -- expires after day 3
(3, 2, 'CAI-RR-0307',   '2027-03-07', '2027-03-10', 'PENDING'),  -- renewal not approved yet
(4, 3, 'CAI-NC-0301',   '2027-03-01', '2027-03-15', 'ACTIVE'),
(5, 4, 'CAI-KK-0301',   '2027-03-01', '2027-03-05', 'REVOKED'),  -- revoked after a complaint
(6, 4, 'CAI-KK-0306',   '2027-03-06', '2027-03-08', 'ACTIVE'),
(7, 5, 'CAI-SH-0220',   '2027-02-20', '2027-03-31', 'ACTIVE'),
(8, 6, 'ALX-MZ-0307',   '2027-03-07', '2027-03-08', 'ACTIVE'),
( 9,  7, 'CAI-AB-0310', '2027-03-10', '2027-03-11', 'ACTIVE'),
(10,  8, 'CAI-CT-0312', '2027-03-12', '2027-03-12', 'PENDING'),  -- not approved yet
(11,  9, 'CAI-QN-0309', '2027-03-09', '2027-03-09', 'ACTIVE'),
(12, 10, 'CAI-AP-0313', '2027-03-13', '2027-03-14', 'ACTIVE'),
(13, 11, 'CAI-TH-0309', '2027-03-09', '2027-03-15', 'ACTIVE'),
(14, 12, 'CAI-HA-0314', '2027-03-14', '2027-03-15', 'ACTIVE'),
(15, 13, 'GIZ-DR-0315', '2027-03-15', '2027-03-15', 'ACTIVE'),
(16, 14, 'ALX-SB-0320', '2027-03-20', '2027-03-21', 'PENDING'),  -- after day 15
(17, 15, 'ALX-CO-0320', '2027-03-20', '2027-03-22', 'ACTIVE');

INSERT INTO shooting_day (shooting_day_id, day_number, shoot_date, crew_call_time) VALUES
(1, 1, '2027-03-01', '07:00'),
(2, 2, '2027-03-02', '06:30'),
(3, 3, '2027-03-03', '07:30'),
(4, 4, '2027-03-04', '06:30'),
(5, 5, '2027-03-05', '16:00'),   -- night shoot
(6, 6, '2027-03-06', '06:30'),
(7, 7, '2027-03-07', '05:00'),   -- 3-hour drive to Alexandria
(8, 8, '2027-03-08', '06:30'),
-- days 9 to 15: dates fixed, scenes not scheduled yet
( 9,  9, '2027-03-09', '07:00'),
(10, 10, '2027-03-10', '06:30'),
(11, 11, '2027-03-11', '06:30'),
(12, 12, '2027-03-12', '07:00'),
(13, 13, '2027-03-13', '06:30'),
(14, 14, '2027-03-14', '07:00'),
(15, 15, '2027-03-15', '05:30');

INSERT INTO actor_unavailability (actor_id, unavailable_date, reason) VALUES
(3, '2027-03-03', N'TV series shoot'),
(3, '2027-03-06', N'TV series shoot'),
(5, '2027-03-08', N'Theatre matinee'),
(2, '2027-03-12', N'Festival appearance'),
(2, '2027-03-13', N'Festival appearance');

INSERT INTO scene_schedule (scene_schedule_id, scene_id, shooting_day_id, location_id, start_time, status) VALUES
-- day 1: all apartment scenes together, out of script order
( 1,  1, 1, 5, '08:00', 'SHOT'),
( 2,  2, 1, 5, '11:00', 'SHOT'),
( 3,  3, 1, 5, '14:00', 'SHOT'),
( 4, 20, 1, 5, '17:00', 'SHOT'),
-- day 2: Ramses station, then the Corniche at dusk
( 5, 11, 2, 2, '08:00', 'PLANNED'),
( 6, 12, 2, 2, '11:00', 'PLANNED'),
( 7, 13, 2, 2, '14:00', 'PLANNED'),   -- scene 42, first half
( 8,  8, 2, 3, '17:00', 'PLANNED'),
-- day 3: studio (police station set)
( 9,  6, 3, 1, '09:00', 'PLANNED'),
(10,  7, 3, 1, '12:00', 'CANCELLED'), -- cut in the script rewrite
-- day 4: Khan El-Khalili
(11,  4, 4, 4, '08:00', 'PLANNED'),
(12,  5, 4, 4, '11:00', 'PLANNED'),
-- day 5: night on the Corniche
(13,  9, 5, 3, '18:00', 'PLANNED'),
(14, 10, 5, 3, '20:00', 'PLANNED'),
-- day 6: scene 42 second half at Ramses, then the train set in the studio
(15, 13, 6, 2, '08:00', 'PLANNED'),
(16, 14, 6, 1, '14:00', 'PLANNED'),
-- day 7: Alexandria
(17, 17, 7, 6, '10:00', 'PLANNED'),
(18, 18, 7, 6, '16:00', 'PLANNED'),
-- day 8: studio, then Ramses standing in for Alexandria station
(19, 15, 8, 1, '08:00', 'PLANNED'),
(20, 16, 8, 2, '13:00', 'PLANNED');

INSERT INTO call_sheet (call_sheet_id, shooting_day_id, status, last_updated) VALUES
(1, 1, 'ISSUED', '2027-02-28 18:00'),
(2, 2, 'ISSUED', '2027-03-01 19:00'),
(3, 3, 'ISSUED', '2027-03-02 19:00'),
(4, 4, 'DRAFT',  '2027-03-01 12:00'),
(5, 5, 'DRAFT',  '2027-03-01 12:00'),
(6, 6, 'DRAFT',  '2027-03-01 12:00'),
(7, 7, 'DRAFT',  '2027-03-01 12:00'),
(8, 8, 'DRAFT',  '2027-03-01 12:00'),
-- days 9 to 15: empty DRAFT sheets; lines are added when the scenes are scheduled
( 9,  9, 'DRAFT',  '2027-03-01 12:00'),
(10, 10, 'DRAFT',  '2027-03-01 12:00'),
(11, 11, 'DRAFT',  '2027-03-01 12:00'),
(12, 12, 'DRAFT',  '2027-03-01 12:00'),
(13, 13, 'DRAFT',  '2027-03-01 12:00'),
(14, 14, 'DRAFT',  '2027-03-01 12:00'),
(15, 15, 'DRAFT',  '2027-03-01 12:00');

-- Call time = first scene of the actor that day minus 90 minutes (make-up and costume).
INSERT INTO call_sheet_line (call_sheet_id, actor_id, call_time) VALUES
(1, 1, '06:30'), (1, 4, '06:30'), (1, 6, '09:30'), (1, 2, '12:30'),
(2, 1, '06:30'), (2, 2, '06:30'), (2, 8, '06:30'), (2, 3, '09:30'), (2, 9, '12:30'),
(3, 5, '07:30'), (3, 1, '07:30'),
(4, 2, '06:30'), (4, 7, '06:30'), (4, 1, '09:30'), (4, 3, '09:30'),
(5, 3, '16:30'), (5, 5, '16:30'), (5, 1, '18:30'), (5, 9, '18:30'),
(6, 1, '06:30'), (6, 9, '06:30'), (6, 2, '12:30'), (6, 4, '12:30'),   -- Tamer (3) left off: busy that day
(7, 2, '08:30'), (7, 7, '08:30'), (7, 10, '08:30'), (7, 1, '14:30'),
(8, 1, '06:30'), (8, 3, '06:30'), (8, 2, '11:30');

INSERT INTO crew_role (crew_role_id, role_name, is_essential) VALUES
( 1, N'Director',                1),
( 2, N'Assistant Director',      1),
( 3, N'Director of Photography', 1),
( 4, N'Camera Operator',         0),
( 5, N'Sound Mixer',             1),
( 6, N'Gaffer',                  0),
( 7, N'Script Supervisor',       1),
( 8, N'Costume Designer',        0),
( 9, N'Stunt Coordinator',       0),
(10, N'Location Manager',        0);

INSERT INTO crew_member (crew_member_id, full_name, crew_role_id) VALUES
( 1, N'Mostafa Reda',  1),
( 2, N'Heba Sameh',    2),
( 3, N'Khaled Wagdy',  3),
( 4, N'Nader Ashraf',  4),
( 5, N'Samir Lotfy',   4),
( 6, N'Dalia Farouk',  5),
( 7, N'Adel Zaki',     6),
( 8, N'Yara Nabil',    7),
( 9, N'Rania Soliman', 8),
(10, N'Tarek Hamdy',   9),
(11, N'Reem Mansour', 10),
(12, N'Hossam Hegazy', 2),
(13, N'Hany Ragab',    6),
(14, N'Sally Fawzy',   8),
(15, N'Bassem Eid',    4);

INSERT INTO crew_unavailability (crew_member_id, unavailable_date, reason) VALUES
(5, '2027-03-02', N'Day off'),          -- second camera operator covers
(6, '2027-03-05', N'Sick'),             -- the only sound mixer
(2, '2027-03-06', N'Family event'),     -- second AD covers
(8, '2027-03-08', N'Day off');          -- the only script supervisor

INSERT INTO equipment (equipment_id, equipment_name, equipment_type, needs_continuity) VALUES
( 1, N'Camera crane',            'CAMERA',   0),
( 2, N'LED night light kit',     'LIGHTING', 0),
( 3, N'Wireless mic set',        'SOUND',    0),
( 4, N'Yellow taxi',             'VEHICLE',  0),
( 5, N'Vintage sedan',           'VEHICLE',  0),
( 6, N'Motorbike',               'VEHICLE',  0),
( 7, N'Vintage train carriage',  'VEHICLE',  0),
( 8, N'Karim leather jacket',    'COSTUME',  1),
( 9, N'Salma red scarf',         'COSTUME',  1),
(10, N'Asem black suit',         'COSTUME',  1),
(11, N'Karim pocket watch',      'PROP',     1),
(12, N'Sealed letter',           'PROP',     1),
(13, N'Photo of Salma',          'PROP',     1),
(14, N'Pistol replica',          'PROP',     0),
(15, N'Spice stall dressing',    'PROP',     0),
(16, N'Newspaper',               'PROP',     0),
(17, N'Medical case',            'PROP',     0),
(18, N'Stunt rigging set',       'OTHER',    0);

INSERT INTO scene_equipment (scene_id, equipment_id, quantity, continuity_note) VALUES
( 1, 11, 1, N'watch working, 07:15'),
( 1,  8, 1, N'clean'),
( 2,  4, 1, NULL),
( 2,  8, 1, N'clean'),
( 3, 13, 1, N'photo in frame'),
( 3,  2, 1, NULL),
( 4,  9, 1, N'scarf on head'),
( 4, 15, 1, NULL),
( 5,  9, 1, N'scarf on shoulders'),
( 5,  8, 1, N'clean'),
( 5, 10, 1, N'jacket buttoned'),
( 5, 14, 1, NULL),
( 6, 16, 2, NULL),
( 8,  9, 1, N'scarf on shoulders'),
( 8,  8, 1, N'clean'),
( 9,  5, 1, NULL),
( 9, 10, 1, N'jacket open'),
( 9,  2, 2, NULL),
(10,  6, 1, NULL),
(10,  8, 2, N'clean'),          -- two copies: actor and stunt double
(10, 18, 1, NULL),
(10,  2, 2, NULL),
(11, 11, 1, N'watch working, 10:40'),
(11,  8, 1, N'clean'),
(11,  9, 1, N'scarf on shoulders'),
(11, 12, 1, N'letter sealed'),
(12,  8, 1, N'sleeve gets torn in this scene'),
(12, 14, 1, NULL),
(13,  8, 2, N'torn left sleeve'),
(13, 11, 1, N'watch glass cracked'),
(13,  7, 1, NULL),
(13,  1, 1, NULL),
(13, 18, 1, NULL),
(14,  8, 1, N'torn left sleeve'),
(14,  9, 1, N'scarf in hand'),
(14, 12, 1, N'letter opened'),
(14,  7, 1, NULL),
(15,  8, 1, N'torn left sleeve'),
(15, 10, 1, N'jacket open'),
(15, 14, 1, NULL),
(15,  7, 1, NULL),
(16,  8, 1, N'torn left sleeve'),
(16,  9, 1, N'scarf in hand'),
(17,  9, 1, N'scarf on head'),
(17,  3, 1, NULL),
(18,  8, 1, N'torn left sleeve'),
(18, 11, 1, N'watch glass cracked'),
(19, 17, 1, NULL),
(20, 11, 1, N'watch stopped'),
(20, 13, 1, N'photo torn in half');
GO
