-- Apply as the owner of the isolated `sanji` database.
-- This migration deliberately contains no login, password, host, or credential data.

CREATE SCHEMA IF NOT EXISTS sanji;

CREATE TABLE IF NOT EXISTS sanji.conversation_messages (
  id bigint GENERATED ALWAYS AS IDENTITY,
  page_id text NOT NULL,
  psid text NOT NULL,
  direction text NOT NULL CHECK (direction IN ('inbound', 'outbound')),
  meta_message_id text,
  message_text text NOT NULL CHECK (btrim(message_text) <> ''),
  created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
  workflow_execution_id text
) PARTITION BY RANGE (created_at);

CREATE INDEX IF NOT EXISTS conversation_messages_context_idx
  ON sanji.conversation_messages (page_id, psid, created_at DESC, id DESC);

CREATE INDEX IF NOT EXISTS conversation_messages_inbound_dedupe_idx
  ON sanji.conversation_messages (page_id, meta_message_id)
  WHERE direction = 'inbound' AND meta_message_id IS NOT NULL;

CREATE OR REPLACE FUNCTION sanji.ensure_conversation_partitions(days_ahead integer DEFAULT 14)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, sanji
AS $$
DECLARE
  partition_day date;
  partition_start timestamptz;
  partition_end timestamptz;
  partition_name text;
BEGIN
  IF days_ahead < 0 OR days_ahead > 31 THEN
    RAISE EXCEPTION 'days_ahead must be between 0 and 31';
  END IF;

  FOR day_offset IN 0..days_ahead LOOP
    partition_day := (CURRENT_TIMESTAMP AT TIME ZONE 'UTC')::date + day_offset;
    partition_start := partition_day::timestamp AT TIME ZONE 'UTC';
    partition_end := (partition_day + 1)::timestamp AT TIME ZONE 'UTC';
    partition_name := format('conversation_messages_%s', to_char(partition_day, 'YYYYMMDD'));

    EXECUTE format(
      'CREATE TABLE IF NOT EXISTS sanji.%I PARTITION OF sanji.conversation_messages FOR VALUES FROM (%L) TO (%L)',
      partition_name,
      partition_start,
      partition_end
    );
  END LOOP;
END;
$$;

CREATE OR REPLACE FUNCTION sanji.drop_expired_conversation_partitions(retention_days integer DEFAULT 7)
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, sanji
AS $$
DECLARE
  cutoff_day date;
  partition_name text;
  dropped_count integer := 0;
BEGIN
  IF retention_days < 1 OR retention_days > 31 THEN
    RAISE EXCEPTION 'retention_days must be between 1 and 31';
  END IF;

  cutoff_day := (CURRENT_TIMESTAMP AT TIME ZONE 'UTC')::date - retention_days;

  FOR partition_name IN
    SELECT child.relname
    FROM pg_inherits
    JOIN pg_class parent ON parent.oid = pg_inherits.inhparent
    JOIN pg_namespace parent_namespace ON parent_namespace.oid = parent.relnamespace
    JOIN pg_class child ON child.oid = pg_inherits.inhrelid
    WHERE parent_namespace.nspname = 'sanji'
      AND parent.relname = 'conversation_messages'
      AND child.relname ~ '^conversation_messages_[0-9]{8}$'
      AND to_date(substring(child.relname FROM '([0-9]{8})$'), 'YYYYMMDD') < cutoff_day
  LOOP
    EXECUTE format('DROP TABLE sanji.%I', partition_name);
    dropped_count := dropped_count + 1;
  END LOOP;

  RETURN dropped_count;
END;
$$;

REVOKE ALL ON FUNCTION sanji.ensure_conversation_partitions(integer) FROM PUBLIC;
REVOKE ALL ON FUNCTION sanji.drop_expired_conversation_partitions(integer) FROM PUBLIC;

SELECT sanji.ensure_conversation_partitions(14);

-- Replace this placeholder role with the restricted login created outside Git.
-- GRANT USAGE ON SCHEMA sanji TO sanji_workflow;
-- GRANT SELECT, INSERT, DELETE ON sanji.conversation_messages TO sanji_workflow;
-- GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA sanji TO sanji_workflow;
-- GRANT EXECUTE ON FUNCTION sanji.ensure_conversation_partitions(integer) TO sanji_maintenance;
-- GRANT EXECUTE ON FUNCTION sanji.drop_expired_conversation_partitions(integer) TO sanji_maintenance;
