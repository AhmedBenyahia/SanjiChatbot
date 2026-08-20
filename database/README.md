# Sanji Conversation Storage

This directory contains the PostgreSQL schema and scheduled-maintenance scripts for the short-lived Messenger conversation context used by the n8n workflow.

## Retention

- All accepted inbound text messages and successfully sent bot replies are stored.
- The workflow retrieves only the latest 20 messages for a Page ID and PSID when building OpenAI context.
- Messages are range-partitioned by UTC day.
- The daily cleanup job drops partitions older than the seven-day cutoff. Because cleanup and partition boundaries are daily, the effective retention window is approximately seven to eight days.
- The `sanji` database must remain excluded from the shared 90-day and indefinite PostgreSQL backup policy. Conversation context is intentionally disposable after a disaster.

## Production Status

The schema and schedules were provisioned on 2026-08-20. Do not rerun `002_pg_cron.sql` unchanged on that cluster because its named schedules already exist.

## Apply Order

1. Create the isolated `sanji` database, a restricted `sanji_workflow` login, and a separate `sanji_maintenance` login outside this repository. Do not commit their passwords.
2. Apply `001_conversation_storage.sql` as the database owner.
3. Confirm that the current and next 14 UTC partitions exist.
4. Configure `pg_cron` at the PostgreSQL cluster level, then apply `002_pg_cron.sql` from its metadata database.
5. Create an n8n PostgreSQL credential using `sanji_workflow` and attach it to the persistence nodes.

The database owner, not `sanji_workflow`, owns the partition-maintenance functions. Grant only `sanji_maintenance` permission to execute them. n8n only needs access to insert, select, and delete conversation rows.

## User Data Deletion

Delete a user's retained context by Page ID and PSID from the partitioned parent table. This removes rows from all active partitions. Meta Messenger retains its own conversation data under Meta's policies; this procedure covers only the chatbot's PostgreSQL copy.

## No Observability Store

This phase intentionally adds no external log service, audit store, or pg_cron result reporting. n8n execution-saving behavior is unchanged by this storage implementation.
