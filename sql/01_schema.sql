-- 01_schema.sql: the 17 tables of the model, in 3NF, with keys and constraints.
-- Every table points to the part of the story it comes from: [S1] ... [S12] (see 00_Story_Business_Case.md).
-- Naming: singular snake_case, primary key <table>_id or a composite key for link tables.
USE Scene42Simple;
GO

-- ========== 1. Script and cast ==========

-- [S1] One film, one script: 120 scenes in 40 days.
CREATE TABLE script (
    script_id        INT           NOT NULL CONSTRAINT pk_script PRIMARY KEY,
    title            NVARCHAR(100) NOT NULL,
    planned_scenes   INT           NOT NULL CONSTRAINT ck_script_scenes CHECK (planned_scenes > 0),
    planned_days     INT           NOT NULL CONSTRAINT ck_script_days   CHECK (planned_days > 0),
    first_shoot_date DATE          NOT NULL
);

-- [S2] The script is broken down into numbered scenes.
CREATE TABLE scene (
    scene_id     INT           NOT NULL CONSTRAINT pk_scene PRIMARY KEY,
    script_id    INT           NOT NULL CONSTRAINT fk_scene_script REFERENCES script(script_id),
    scene_number INT           NOT NULL CONSTRAINT ck_scene_number CHECK (scene_number > 0),
    heading      NVARCHAR(120) NOT NULL,                       -- e.g. EXT. RAMSES STATION - PLATFORM
    int_ext      CHAR(3)       NOT NULL CONSTRAINT ck_scene_int_ext CHECK (int_ext IN ('INT','EXT')),
    time_of_day  VARCHAR(5)    NOT NULL CONSTRAINT ck_scene_tod     CHECK (time_of_day IN ('DAY','DUSK','NIGHT')),
    est_minutes  INT           NOT NULL CONSTRAINT ck_scene_minutes CHECK (est_minutes > 0),
    CONSTRAINT uq_scene_number UNIQUE (script_id, scene_number)
);

-- [S3] Actors are the real people we hire.
CREATE TABLE actor (
    actor_id  INT          NOT NULL CONSTRAINT pk_actor PRIMARY KEY,
    full_name NVARCHAR(80) NOT NULL CONSTRAINT uq_actor_name UNIQUE,
    phone     VARCHAR(20)  NOT NULL
);

-- [S3] A character is a role in the script. The cast link is actor_id:
-- one actor plays one or more characters, a character is played by one actor,
-- and actor_id is NULL while a small role is not cast yet.
-- Not named "character": CHARACTER is on the ISO/ODBC reserved-word list, which Microsoft advises avoiding (decision D17).
CREATE TABLE film_character (
    character_id   INT          NOT NULL CONSTRAINT pk_film_character PRIMARY KEY,
    script_id      INT          NOT NULL CONSTRAINT fk_character_script REFERENCES script(script_id),
    character_name NVARCHAR(80) NOT NULL,
    actor_id       INT          NULL     CONSTRAINT fk_character_actor  REFERENCES actor(actor_id),
    CONSTRAINT uq_character_name UNIQUE (script_id, character_name)
);

-- [S2][S3] Which characters appear in which scene (many-to-many).
CREATE TABLE scene_character (
    scene_id     INT NOT NULL CONSTRAINT fk_sc_scene     REFERENCES scene(scene_id),
    character_id INT NOT NULL CONSTRAINT fk_sc_character REFERENCES film_character(character_id),
    CONSTRAINT pk_scene_character PRIMARY KEY (scene_id, character_id)
);

-- ========== 2. Places and schedule ==========

-- [S5][S6] A real place we shoot at, with the drive time from the production base.
CREATE TABLE location (
    location_id      INT          NOT NULL CONSTRAINT pk_location PRIMARY KEY,
    location_name    NVARCHAR(80) NOT NULL CONSTRAINT uq_location_name UNIQUE,
    city             NVARCHAR(40) NOT NULL,
    travel_min_from_base INT      NOT NULL CONSTRAINT ck_location_travel CHECK (travel_min_from_base >= 0)
);

-- [S5] A permit lets us shoot at one location between two dates. A location can have several permits over time.
CREATE TABLE permit (
    permit_id     INT         NOT NULL CONSTRAINT pk_permit PRIMARY KEY,
    location_id   INT         NOT NULL CONSTRAINT fk_permit_location REFERENCES location(location_id),
    permit_number VARCHAR(30) NOT NULL CONSTRAINT uq_permit_number UNIQUE,
    valid_from    DATE        NOT NULL,
    valid_to      DATE        NOT NULL,
    status        VARCHAR(10) NOT NULL CONSTRAINT ck_permit_status CHECK (status IN ('ACTIVE','PENDING','REVOKED')),
    CONSTRAINT ck_permit_dates CHECK (valid_to >= valid_from)
);

-- [S7] One of the 40 shooting days, with the time the crew must arrive.
CREATE TABLE shooting_day (
    shooting_day_id INT  NOT NULL CONSTRAINT pk_shooting_day PRIMARY KEY,
    day_number      INT  NOT NULL CONSTRAINT uq_day_number UNIQUE CONSTRAINT ck_day_number CHECK (day_number > 0),
    shoot_date      DATE NOT NULL CONSTRAINT uq_shoot_date UNIQUE,
    crew_call_time  TIME(0) NOT NULL
);

-- [S4] Agents send the days an actor is NOT free; every other day is free.
-- Only shooting days matter, so unavailable_date is a foreign key to shooting_day.shoot_date (a unique key).
-- (This table is part of area 1, Script and cast; it is created here because it needs shooting_day.)
CREATE TABLE actor_unavailability (
    actor_id         INT           NOT NULL CONSTRAINT fk_au_actor REFERENCES actor(actor_id),
    unavailable_date DATE          NOT NULL CONSTRAINT fk_au_day REFERENCES shooting_day(shoot_date),
    reason           NVARCHAR(100) NULL,
    CONSTRAINT pk_actor_unavailability PRIMARY KEY (actor_id, unavailable_date)
);

-- [S7][S8] Which scene is shot on which day, where, and at what time.
-- A long scene can be shot on two days, so the key is its own id and (scene, day) is unique.
CREATE TABLE scene_schedule (
    scene_schedule_id INT         NOT NULL CONSTRAINT pk_scene_schedule PRIMARY KEY,
    scene_id          INT         NOT NULL CONSTRAINT fk_ss_scene    REFERENCES scene(scene_id),
    shooting_day_id   INT         NOT NULL CONSTRAINT fk_ss_day      REFERENCES shooting_day(shooting_day_id),
    location_id       INT         NOT NULL CONSTRAINT fk_ss_location REFERENCES location(location_id),
    start_time        TIME(0)     NOT NULL,
    status            VARCHAR(10) NOT NULL CONSTRAINT df_ss_status DEFAULT 'PLANNED'
                      CONSTRAINT ck_ss_status CHECK (status IN ('PLANNED','SHOT','POSTPONED','CANCELLED')),
    CONSTRAINT uq_ss_scene_day UNIQUE (scene_id, shooting_day_id)
);

-- [S9] One call sheet per shooting day. It is REVISED when something changes at the last minute.
CREATE TABLE call_sheet (
    call_sheet_id   INT         NOT NULL CONSTRAINT pk_call_sheet PRIMARY KEY,
    shooting_day_id INT         NOT NULL CONSTRAINT fk_cs_day REFERENCES shooting_day(shooting_day_id)
                                CONSTRAINT uq_cs_day UNIQUE,
    status          VARCHAR(10) NOT NULL CONSTRAINT ck_cs_status CHECK (status IN ('DRAFT','ISSUED','REVISED')),
    last_updated    DATETIME2(0) NOT NULL CONSTRAINT df_cs_updated DEFAULT SYSDATETIME()
);

-- [S9] Each actor on the call sheet gets a personal call time. (The crew all come at crew_call_time.)
CREATE TABLE call_sheet_line (
    call_sheet_id INT     NOT NULL CONSTRAINT fk_csl_sheet REFERENCES call_sheet(call_sheet_id),
    actor_id      INT     NOT NULL CONSTRAINT fk_csl_actor REFERENCES actor(actor_id),
    call_time     TIME(0) NOT NULL,
    CONSTRAINT pk_call_sheet_line PRIMARY KEY (call_sheet_id, actor_id)
);

-- ========== 3. Crew, equipment and continuity ==========

-- [S10] A job on the set. Essential roles must be covered every day or the day cannot start.
CREATE TABLE crew_role (
    crew_role_id INT          NOT NULL CONSTRAINT pk_crew_role PRIMARY KEY,
    role_name    NVARCHAR(50) NOT NULL CONSTRAINT uq_role_name UNIQUE,
    is_essential BIT          NOT NULL CONSTRAINT df_role_essential DEFAULT 0
);

-- [S10] The crew is hired for the whole shoot; each member has one main role.
CREATE TABLE crew_member (
    crew_member_id INT          NOT NULL CONSTRAINT pk_crew_member PRIMARY KEY,
    full_name      NVARCHAR(80) NOT NULL CONSTRAINT uq_crew_name UNIQUE,
    crew_role_id   INT          NOT NULL CONSTRAINT fk_crew_role REFERENCES crew_role(crew_role_id)
);

-- [S10] Shooting days a crew member cannot come (sick, day off). unavailable_date is a foreign key to shooting_day.shoot_date.
CREATE TABLE crew_unavailability (
    crew_member_id   INT           NOT NULL CONSTRAINT fk_cu_member REFERENCES crew_member(crew_member_id),
    unavailable_date DATE          NOT NULL CONSTRAINT fk_cu_day REFERENCES shooting_day(shoot_date),
    reason           NVARCHAR(100) NULL,
    CONSTRAINT pk_crew_unavailability PRIMARY KEY (crew_member_id, unavailable_date)
);

-- [S11][S12] Props, costumes, vehicles and technical kit. needs_continuity marks the continuity items:
-- only props and costumes can be continuity items (the spec: "props and costume that must match").
CREATE TABLE equipment (
    equipment_id     INT          NOT NULL CONSTRAINT pk_equipment PRIMARY KEY,
    equipment_name   NVARCHAR(80) NOT NULL CONSTRAINT uq_equipment_name UNIQUE,
    equipment_type   VARCHAR(10)  NOT NULL CONSTRAINT ck_equipment_type
                     CHECK (equipment_type IN ('PROP','COSTUME','VEHICLE','CAMERA','LIGHTING','SOUND','OTHER')),
    needs_continuity BIT          NOT NULL CONSTRAINT df_equipment_cont DEFAULT 0,
    CONSTRAINT ck_equipment_continuity CHECK (needs_continuity = 0 OR equipment_type IN ('PROP','COSTUME'))
);

-- [S11][S12] What each scene needs, and for continuity items how the item must look in that scene.
CREATE TABLE scene_equipment (
    scene_id        INT           NOT NULL CONSTRAINT fk_se_scene     REFERENCES scene(scene_id),
    equipment_id    INT           NOT NULL CONSTRAINT fk_se_equipment REFERENCES equipment(equipment_id),
    quantity        INT           NOT NULL CONSTRAINT df_se_qty DEFAULT 1 CONSTRAINT ck_se_qty CHECK (quantity > 0),
    continuity_note NVARCHAR(100) NULL,                        -- e.g. 'torn left sleeve'
    CONSTRAINT pk_scene_equipment PRIMARY KEY (scene_id, equipment_id)
);
GO
