-- Hibernate/PostgreSQL fold unquoted schema names to lowercase (vokh_dev).
-- Flyway originally created the schema as VOKH_DEV (case-sensitive). Rename so JPA queries match.
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_namespace WHERE nspname = 'VOKH_DEV') THEN
        ALTER SCHEMA "VOKH_DEV" RENAME TO vokh_dev;
    END IF;
END $$;
