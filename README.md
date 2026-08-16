# Sanji Chatbot

Sanji Chatbot is an AI-powered social-media customer-support bot for an online education business.

The current workflow connects one Facebook Page to Messenger and n8n, sends accepted text messages to OpenAI, and returns the generated response to the same Messenger user. The next planned version will fetch the available Messenger conversation history for every accepted message and send it to OpenAI as context without maintaining a separate conversation database. Support for additional pages and platforms will be added incrementally.

See [`SANJI_CHATBOT_CONTEXT.md`](SANJI_CHATBOT_CONTEXT.md) for the current architecture, setup status, constraints, and roadmap.

## Website

The public bilingual education-business website and legal pages are hosted at [ahmedbenyahia.github.io/SanjiChatbot](https://ahmedbenyahia.github.io/SanjiChatbot/).

## Legal Documents

- [Privacy Policy](https://ahmedbenyahia.github.io/SanjiChatbot/privacy-policy/)
- [Terms of Service](https://ahmedbenyahia.github.io/SanjiChatbot/terms/)
- [User Data Deletion](https://ahmedbenyahia.github.io/SanjiChatbot/data-deletion/)

## Current Stack

- Meta Messenger Platform and Graph API
- Self-hosted n8n Community Edition at `n8n.noworkjustgame.online`
- OpenAI API

## Workflow

The sanitized current export and import requirements are in [`workflows/`](workflows/).

## Security

Do not commit access tokens, API keys, app secrets, webhook verification secrets, or exported credentials.

## Operations and disaster recovery

- Shared VPS inventory: <https://github.com/AhmedBenyahia/vps-infrastructure>
- n8n deployment: <https://github.com/AhmedBenyahia/n8n-server>
- Shared PostgreSQL backup runbook: <https://github.com/AhmedBenyahia/vps-infrastructure/blob/main/postgres-backup/README.md>

The PostgreSQL backup covers both the `n8n` and `courses_platform` databases. Timestamped backups are retained for 90 days and the latest successful backup is retained indefinitely.

## Status

Early development. The workflow generates replies with OpenAI, but real signed Messenger webhook delivery and request-signature validation still need to be completed before production use.
