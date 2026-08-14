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
- n8n Cloud
- OpenAI API

## Workflow

The sanitized current export and import requirements are in [`workflows/`](workflows/).

## Security

Do not commit access tokens, API keys, app secrets, webhook verification secrets, or exported credentials.

## Status

Early development. The workflow generates replies with OpenAI, but real signed Messenger webhook delivery and request-signature validation still need to be completed before production use.
