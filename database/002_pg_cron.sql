-- Prerequisites, performed by the VPS PostgreSQL operator:
--   1. Install pg_cron for the PostgreSQL version in use.
--   2. Add pg_cron to shared_preload_libraries and restart PostgreSQL.
--   3. Create the extension once in the configured cron metadata database.
--
-- Run this script in that cron metadata database. pg_cron can be installed in
-- only one database per PostgreSQL cluster, so schedule the work against the
-- isolated `sanji` database with cron.schedule_in_database().

SELECT cron.schedule_in_database(
  'sanji-create-conversation-partitions',
  '5 0 * * *',
  $$SELECT sanji.ensure_conversation_partitions(14)$$,
  'sanji',
  'sanji_maintenance'
);

SELECT cron.schedule_in_database(
  'sanji-drop-expired-conversation-partitions',
  '20 0 * * *',
  $$SELECT sanji.drop_expired_conversation_partitions(7)$$,
  'sanji',
  'sanji_maintenance'
);

-- This phase intentionally configures no external pg_cron reporting. If job
-- run history is not wanted in PostgreSQL either, the operator may set
-- cron.log_run = off at the cluster level before scheduling these jobs.
