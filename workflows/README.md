# n8n Workflows

## Sanji Chatbot

[`sanji-chatbot.json`](sanji-chatbot.json) is a sanitized export of the current Facebook Messenger and OpenAI workflow.

This export sends only the current accepted message to OpenAI. It does not yet implement the planned App Review behavior of retrieving the full available Messenger conversation history from Meta and sending that history to OpenAI for every accepted message.

Before importing or activating it:

1. Replace `REPLACE_WITH_WEBHOOK_VERIFY_TOKEN` with a new private webhook verification value.
2. Select an OpenAI API credential in `Generate AI Reply`.
3. Select the Facebook Page Access Token credential in `Send Messenger Reply`.
4. Configure n8n not to save successful production executions if execution history is not required, and set an appropriate pruning period for failed executions and logs.
5. Validate Meta's `X-Hub-Signature-256` before processing production POST events. The current export does not yet implement signature validation and must not be treated as a hardened production template.
6. Activate the workflow only after testing GET verification and real signed Messenger POST events.

The public export is intentionally inactive. It omits the original verification secret, n8n credential IDs, workflow/instance IDs, and message text or sender identifiers from diagnostic log statements. Credential values were not present in the source export.
