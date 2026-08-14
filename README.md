# Sanji Chatbot

Sanji Chatbot is an AI-powered social-media customer-support bot for an online education business.

The initial milestone connects one Facebook Page to Messenger and n8n, receives customer messages, and replies to the same Messenger user. AI-generated responses and support for additional pages and platforms will be added incrementally.

See [`SANJI_CHATBOT_CONTEXT.md`](SANJI_CHATBOT_CONTEXT.md) for the current architecture, setup status, constraints, and roadmap.

## Legal Documents

- [Privacy Policy](https://ahmedbenyahia.github.io/SanjiChatbot/privacy-policy/)
- [Terms of Service](https://ahmedbenyahia.github.io/SanjiChatbot/terms/)
- [User Data Deletion](https://ahmedbenyahia.github.io/SanjiChatbot/data-deletion/)

## Current Stack

- Meta Messenger Platform and Graph API
- n8n Cloud
- OpenAI API (planned next)

## Security

Do not commit access tokens, API keys, app secrets, webhook verification secrets, or exported credentials.

## Status

Early development. The current Messenger round trip has been tested through Postman and n8n; direct delivery of live Messenger webhook events still needs to be re-validated.
