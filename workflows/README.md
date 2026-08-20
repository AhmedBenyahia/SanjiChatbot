# n8n Workflows

## Sanji Chatbot

[`sanji-chatbot.json`](sanji-chatbot.json) is a sanitized export of the current Facebook Messenger and OpenAI workflow.

This export sends only the current accepted message to OpenAI. The deployed persistence version stores accepted inbound messages and successful bot replies in short-lived PostgreSQL partitions, then supplies only the most recent 20 turns to OpenAI. It does not retrieve Messenger conversation history from Meta.

Before importing or activating it:

1. Replace `REPLACE_WITH_WEBHOOK_VERIFY_TOKEN` with a new private webhook verification value.
2. Select an OpenAI API credential in `Generate AI Reply`.
3. Select the Facebook Page Access Token credential in `Send Messenger Reply`.
4. Apply the secret-free PostgreSQL scripts in [`../database/`](../database/) and create a restricted n8n PostgreSQL credential for the `sanji` database.
5. Select that credential for the persistence nodes after import.
6. Validate Meta's `X-Hub-Signature-256` before processing production POST events. The current export does not yet implement signature validation and must not be treated as a hardened production template.
7. Activate the workflow only after testing GET verification and real signed Messenger POST events.

The public export is intentionally inactive. It omits the original verification secret, n8n credential IDs, workflow/instance IDs, and message text or sender identifiers from diagnostic log statements. Credential values were not present in the source export. The export must be updated from the live workflow before the persistence configuration is represented publicly.
