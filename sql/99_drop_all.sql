-- 99_drop_all.sql: drops the whole database so you can start again from 00_create_db.sql.
USE master;
GO
IF DB_ID('Scene42Simple') IS NOT NULL
BEGIN
    ALTER DATABASE Scene42Simple SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE Scene42Simple;
END
GO
