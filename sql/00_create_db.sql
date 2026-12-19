-- 00_create_db.sql: creates the database. Run first (SQL Server 2022, localhost, Windows auth).
IF DB_ID('Scene42Simple') IS NULL
    CREATE DATABASE Scene42Simple;
GO
