# Sanji ChatBot: Project Context

## Purpose of this file

This file is context for an AI coding agent (OpenCode / Codex / Claude Code) working on the **Sanji ChatBot** project.

The agent should use this document as the current source of project context before making changes.

The project is still in early development. Do not over-engineer it.

---

# 1. Project goal

We are building an AI-powered social-media customer-support bot for an online education business.

The business operates:

- 3 Facebook Pages:
  - Primary school
  - Middle school
  - Secondary / high school
- 1 Instagram account
- 1 YouTube channel

Long term, the system should support:

- Facebook Messenger messages
- Facebook Page comments
- Instagram DMs
- Instagram comments
- YouTube comments

The first implementation is intentionally much smaller:

> **One Facebook Page → Messenger → n8n → reply to the same Messenger user**

Once this is stable, AI-generated replies will be added, then more Pages/platforms.

---

# 2. Current implementation approach

The current stack is:

- **Meta Messenger Platform / Graph API**
- **Self-hosted n8n Community Edition** at `https://n8n.noworkjustgame.online`
- **OpenAI API** for reply generation
- Postman is currently used for testing webhook payloads
- GitHub will be used to store:
  - project documentation
  - privacy policy
  - workflow JSON exports
  - future configuration / prompts where appropriate

For now, the system is built primarily in n8n.

The longer-term preference is a developer-friendly setup:

- keep n8n workflow exports in Git
- keep documentation in the repository
- use coding agents to maintain workflow JSON/configuration where practical
- avoid burying important business logic in undocumented UI-only configuration

Do not introduce a custom backend service yet unless there is a strong reason.

---

# 3. Current Meta app

Meta app name:

`ChatBotSanjiV1.0`

Meta App ID:

`1506489764829735`

The app currently uses the **Messenger** use case.

The current test Page is the primary-school Facebook Page:

`دروس خصوصية ابتدائي Online`

Known Page ID from the current setup:

`381920318343157`

The final system should use **one Meta app for multiple Facebook Pages**, not one Meta app per Page.

Each Page can have its own Page Access Token and webhook subscription while using the same Meta app.

---

# 4. Current Meta permissions

The current Messenger use case needs only the minimum permissions required for the feature being built.

Core permissions:

- `pages_messaging`
- `pages_manage_metadata`

Potentially useful later, depending on implementation:

- `pages_show_list`
- `pages_read_engagement`

Do not request unrelated permissions unless the feature genuinely needs them.

Examples of permissions/features that are NOT currently required:

- Human Agent
- marketing messages
- utility messaging
- advertising permissions
- unrelated Instagram permissions

Keep App Review scope as small as possible.

---

# 5. Current webhook subscription

The important webhook field is:

`messages`

The Meta webhook UI currently shows `messages` as subscribed.

Other Messenger webhook fields such as:

- `message_deliveries`
- `message_reads`
- `message_edits`
- `message_reactions`

are not required for the first version.

Prefer subscribing only to fields we actively use.

---

# 6. Important Meta testing behavior

Meta provides a Webhooks UI with a **Test** action for individual webhook fields.

During development:

- tests for fields such as `mention` successfully reached n8n
- the Meta UI test for `messages` did NOT reliably reach n8n
- manually POSTing the same/similar payload from Postman DID reach n8n

Therefore:

> Do not use Meta's `messages` test button as the only indication that the webhook endpoint is broken.

The n8n webhook itself has already been proven reachable with Postman.

---

# 7. Current n8n workflow

Current workflow version:

**AI-enabled current export (not yet assigned a release version)**

Current workflow name:

`Social Media Chatbot (Sanji)`

Current webhook path:

`meta-messenger`

The production webhook has the general form:

`https://<n8n-host>/webhook/meta-messenger`

Do not use the temporary `/webhook-test/...` URL for Meta's persistent callback.

The n8n workflow must be active for the production webhook to receive requests.

---

# 8. Current n8n node flow

The current workflow contains these important nodes:

1. `Messenger Webhook`
2. `Is Verification (GET)`
3. `Verify Token Matches`
4. `Respond Challenge`
5. `Respond Forbidden`
6. `Respond 200 (EVENT_RECEIVED)`
7. `Extract & Filter Messages`
8. `Generate AI Reply`
9. `Send Messenger Reply`

The current workflow supports both GET webhook verification and POST Messenger events.

---

# 9. Webhook verification behavior

Meta verifies the webhook using a GET request containing values similar to:

- `hub.mode`
- `hub.verify_token`
- `hub.challenge`

The workflow:

1. checks that `hub.mode == subscribe`
2. checks that the verify token matches the configured shared string
3. returns the raw `hub.challenge` with HTTP 200 when valid
4. returns HTTP 403 when invalid

The webhook verify token is:

- NOT the Meta App Secret
- NOT a Meta access token
- simply a shared verification string between Meta and the webhook

Do not put real secrets into documentation or Git.

---

# 10. POST webhook routing detail

The n8n Webhook node supports multiple HTTP methods.

A previous important discovery was that GET and POST are separate outputs.

For Messenger events:

- GET is used for Meta webhook verification
- POST is used for real Messenger events

The POST output must have a downstream connection to the message-processing branch.

If rebuilding the workflow, the simplest logical design is:

```text
GET  -> verification branch
POST -> Respond 200 -> Extract & Filter -> Send Reply
```

The current v1.2.1 workflow may route both outputs through the verification IF node, where POST falls through the false branch. This works, but direct POST routing is easier to understand.

---

# 11. Incoming real Messenger payload format

The parser supports normal Messenger webhook events shaped approximately like:

```json
{
  "object": "page",
  "entry": [
    {
      "id": "PAGE_ID",
      "time": 1786700000000,
      "messaging": [
        {
          "sender": {
            "id": "USER_PSID"
          },
          "recipient": {
            "id": "PAGE_ID"
          },
          "timestamp": 1786700000000,
          "message": {
            "mid": "MESSAGE_ID",
            "text": "Hello"
          }
        }
      ]
    }
  ]
}
```

Important IDs:

- `entry[].id` = Page ID
- `recipient.id` = Page ID
- `sender.id` = user's **PSID** (Page-Scoped User ID)

Do not use a normal/global Facebook profile ID as the Messenger recipient.

---

# 12. Meta Webhooks sample format

Meta's Webhooks test UI displays a different sample format:

```json
{
  "sample": {
    "field": "messages",
    "value": {
      "sender": {
        "id": "12334"
      },
      "recipient": {
        "id": "23245"
      },
      "timestamp": "1527459824",
      "message": {
        "mid": "test_message_id",
        "text": "test_message"
      }
    }
  }
}
```

The current `Extract & Filter Messages` Code node supports both:

- real `entry[].messaging[]` events
- Meta `sample.value` events

Meta's sample IDs are fake and cannot be used to send a real Messenger reply.

---

# 13. Message filtering

The `Extract & Filter Messages` node currently ignores:

- events without a message object
- `message.is_echo === true`
- messages without text
- events without a sender ID
- real events where the sender is the Page itself

This filtering is important to prevent reply loops.

The normalized output contains approximately:

- `senderId`
- `recipientId`
- `pageId`
- `messageId`
- `messageText`

---

# 14. Getting real Messenger IDs

To simulate a full Messenger event from Postman and still receive a real Facebook reply, real IDs are required.

Process used successfully:

1. Send a real Messenger message from a Facebook account to the Page.
2. Generate the Page Access Token from Meta's Messenger setup UI.
3. Use Meta Graph API Explorer.
4. Query:

```text
GET /PAGE_ID/conversations?fields=participants,messages{id,message}
```

5. Inspect `participants`.
6. Identify:
   - Page participant = Page ID
   - other participant = real Messenger user PSID

The Page Access Token can be pasted manually into Graph API Explorer if the Page does not appear in the User/Page dropdown.

---

# 15. Proven Postman end-to-end test

An end-to-end Messenger simulation has been successfully tested using:

- real Page ID
- real user PSID
- a Messenger-shaped POST body
- n8n production webhook
- n8n Graph API reply node

Example test payload:

```json
{
  "object": "page",
  "entry": [
    {
      "id": "YOUR_REAL_PAGE_ID",
      "time": 1786700000000,
      "messaging": [
        {
          "sender": {
            "id": "YOUR_REAL_USER_PSID"
          },
          "recipient": {
            "id": "YOUR_REAL_PAGE_ID"
          },
          "timestamp": 1786700000000,
          "message": {
            "mid": "postman_test_001",
            "text": "Hello from Postman"
          }
        }
      ]
    }
  ]
}
```

With real IDs, the workflow successfully sent the hard-coded reply to the real Messenger user.

This proves:

> Postman -> n8n -> parse -> Meta Graph API -> real Messenger reply

---

# 16. Outgoing Facebook reply

The current final n8n node is:

`Send Messenger Reply`

It uses the Facebook Graph API.

Current configuration is approximately:

- HTTP method: POST
- Graph API version: `v23.0`
- node: `me`
- edge: `messages`
- `recipient` uses the extracted `senderId`
- `messaging_type`: `RESPONSE`

The `message` value uses the text returned by `Generate AI Reply`.

---

# 17. Page Access Token

The Page Access Token is generated in Meta's Messenger setup beside the specific Facebook Page.

It is used in n8n's Facebook Graph API credential for sending Messenger replies.

It is NOT needed by the generic n8n Webhook node merely to receive incoming webhook HTTP requests.

Never commit:

- Page Access Tokens
- Meta App Secret
- OpenAI API keys
- webhook verification secrets

to Git.

Use secret/credential storage instead.

---

# 18. Current OpenAI implementation

OpenAI is currently inserted between:

```text
Extract & Filter Messages
        ->
OpenAI
        ->
Send Messenger Reply
```

The current OpenAI node uses `gpt-5-mini` and receives the current accepted message text. The current export does not yet retrieve earlier messages.

The deployed persistence version stores accepted inbound text messages and successful bot replies in short-lived PostgreSQL partitions. For every accepted message, it retrieves the latest 20 messages for the same Page ID and PSID and sends that text-only context to OpenAI. It does not retrieve Messenger history through Meta's API. Exclude PSIDs, Page IDs, message IDs, and other technical identifiers from model input when they are not required for the reply.

Do NOT add yet:

- long-term conversation memory or a database beyond the approved short-lived PostgreSQL context store
- RAG / vector database
- lead management
- complex human escalation
- multiple Pages in one workflow

The AI instructions require it to:

- respond in the same language as the customer
- reply naturally in Tunisian Arabic when appropriate
- stay concise and helpful
- never invent prices, schedules, teachers, availability, or policies

---

# 19. OpenAI API security direction

OpenAI API access should use a dedicated project for this bot.

Suggested project name:

`Sanji ChatBot`

Use a restricted API key with only the permissions required by n8n.

Do not reuse personal/general API keys unnecessarily.

Budget/rate-limit controls should also be configured conservatively.

---

# 20. Meta App Review status

The Meta app is being prepared for App Review before expanding the workflow.

An app icon based on the education platform's logo has been created. The Privacy Policy, Terms of Service, and User Data Deletion pages are publicly hosted on GitHub Pages. Recheck the Meta dashboard for any remaining category or submission requirements before applying.

---

# 21. Privacy-policy status

The project has its own public Privacy Policy at:

`https://ahmedbenyahia.github.io/SanjiChatbot/privacy-policy/`

This URL is intended for Meta App Settings. Do not replace it with Meta's or OpenAI's privacy policy.

The privacy policy should accurately describe the current/future system.

Likely data processed:

- Messenger message content
- Page-scoped Facebook user identifier (PSID)
- Facebook Page ID
- message ID
- timestamps / conversation metadata
- information voluntarily entered by customers in Messenger

Current purpose:

- responding to customer-support and education-service inquiries

Future AI processing:

- customer messages may be sent to OpenAI through n8n to generate responses

Service providers currently/relevantly involved:

- Meta / Facebook Messenger
- n8n
- OpenAI
- GitHub only for hosting project/public policy content, not Messenger conversation processing

The policy should explain:

- who operates the service
- what data is processed
- why it is processed
- which processors/providers may receive data
- retention approach
- user rights / data deletion
- contact method

Do not claim legal guarantees or retention periods that have not actually been decided.

If a specific retention period is required, flag it for the project owner to decide instead of inventing one.

---

# 22. Data-deletion URL

Meta App Settings also includes a user-data deletion section.

Do NOT point this to `facebook.com`.

A dedicated page is hosted at:

```text
https://ahmedbenyahia.github.io/SanjiChatbot/data-deletion/
```

should explain how a user can request deletion of data associated with Messenger interactions.

This can be hosted in the same GitHub Pages site as the privacy policy.

---

# 23. Repository structure

The GitHub repository is the source-controlled home of the project. Its relevant tracked contents are:

```text
SanjiChatBot/
├── README.md
├── SANJI_CHATBOT_CONTEXT.md
├── docs/
│   ├── _includes/home-content.html
│   ├── _layouts/
│   ├── assets/
│   ├── data-deletion/index.md
│   ├── fr/index.md
│   ├── privacy-policy/index.md
│   ├── terms/index.md
│   └── index.md
├── workflows/
│   ├── README.md
│   └── sanji-chatbot.json
└── .gitignore
```

Important:

- keep workflow JSON exports versioned
- do not store credential values in workflow files if avoidable
- inspect exported n8n JSON for accidentally embedded secrets before committing
- add a clear README describing what the bot does
- document setup steps required outside GitHub/n8n

---

# 24. Current workflow file

The reviewed public workflow export is:

`workflows/sanji-chatbot.json`

It is a sanitized copy of the AI-enabled `Social Media Chatbot (Sanji)` export. The public copy is inactive and omits the real webhook verification value, n8n credential references, workflow/instance IDs, and personal-data diagnostic logging. See `workflows/README.md` for the required post-import configuration and known security limitation.

---

# 25. Important workflow JSON security check

Before committing the workflow JSON:

- search for Page Access Tokens
- search for OpenAI API keys
- search for Meta App Secret
- search for webhook verification secrets
- search for any credential material

n8n exports generally reference credential objects by ID/name rather than exporting the secret itself, but this must still be checked.

The current workflow also contains a webhook verification comparison value in an n8n IF node.

Treat webhook verification values as secrets/configuration and remove/redact/externalize them before publishing the repository if appropriate.

---

# 26. Known unresolved item

The following has been proven:

- Meta webhook verification works
- n8n production webhook works
- Postman can send Messenger-shaped POST events
- n8n parses them
- real Page ID + PSID can be obtained
- n8n can send a real Messenger reply through Meta

However, real live delivery of the `messages` webhook directly from an actual incoming Page Messenger message should still be re-validated separately.

The workflow does not yet validate Meta's `X-Hub-Signature-256` on POST requests. Add signature validation before treating the endpoint as production-hardened. Without it, a forged POST can reach OpenAI and trigger an attempted Messenger reply.

The currently deployed workflow saves successful production executions. Do not change that setting unless the owner explicitly requests it. Failed and manual execution retention must be verified against the deployed n8n settings before making privacy claims.

Meta's own `messages` Webhooks UI test was unreliable during setup.

Do not confuse that UI issue with the successful Postman end-to-end test.

---

# 27. Development principles

When continuing this project:

1. Make one change at a time.
2. Preserve the currently working Messenger round trip.
3. Do not redesign working webhook logic unless necessary.
4. Keep permissions minimal.
5. Never commit secrets.
6. Prefer clear versioned workflow exports.
7. Add complexity only when the previous stage works.
8. Keep Meta App Review requirements in mind.
9. Use one Meta app for the Pages belonging to this same chatbot/business.
10. Document external configuration that cannot be represented in Git.

---

# 28. Immediate next tasks for the coding agent

The public website and legal pages are complete and deployed. No website change is currently pending except connecting a custom domain after the owner supplies one.

Likely next chatbot tasks are:

1. add Meta `X-Hub-Signature-256` validation
2. rotate the webhook verification value exposed in the private source export
3. validate real incoming Messenger events and PostgreSQL persistence end to end
4. test and document the user-data deletion procedure
5. update the sanitized workflow export after validation
6. assign a release version to the AI-enabled workflow

Do not implement unrelated application features unless explicitly requested.

---

# 29. Broader future roadmap

After Meta App Review preparation and the privacy policy are handled, expected development stages are:

1. validate real incoming Messenger events and signature verification
2. add business-specific knowledge
3. add human escalation for sensitive/uncertain cases
4. add remaining Facebook Pages
5. add Facebook comment handling
6. add Instagram messages/comments
7. add YouTube comment handling
8. potentially add lead management after the short-lived conversation-context storage is validated

This roadmap is directional, not a fixed architecture.

---

# 30. Public company website and deployment

The repository also hosts the public company website for the Tunisian education service `دروس خصوصية Online`. `Sanji ChatBot` is an internal project codename and should not be presented as the education business's public brand. The GitHub Pages URL still contains the repository name until a custom domain is connected.

Business positioning:

- fully online, live tutoring
- primary through secondary and baccalaureate levels
- small groups with specialist teachers
- parent follow-up
- supplements Tunisia's public education system and is not a school

Public contact details:

- phone and WhatsApp: `+216 58 794 960`
- email: `coursenligne789@gmail.com`
- primary Facebook Page: `https://www.facebook.com/dorousonline.primaire.tn`
- middle-school Facebook Page: `https://www.facebook.com/coursonline.tn/`
- secondary Facebook Page: `https://www.facebook.com/dorousonline.secondaire.tn/`
- YouTube: `https://www.youtube.com/@OnlineCoursesForYou`

Live routes:

- Arabic, RTL: `https://ahmedbenyahia.github.io/SanjiChatbot/`
- French, LTR: `https://ahmedbenyahia.github.io/SanjiChatbot/fr/`
- Privacy Policy: `https://ahmedbenyahia.github.io/SanjiChatbot/privacy-policy/`
- User Data Deletion: `https://ahmedbenyahia.github.io/SanjiChatbot/data-deletion/`
- Terms of Service: `https://ahmedbenyahia.github.io/SanjiChatbot/terms/`

Implementation notes:

- GitHub Pages publishes from `main/docs`.
- `_includes/home-content.html` contains the shared bilingual homepage content.
- `_layouts/home.html` provides the company-site structure and metadata.
- `assets/style.css` contains the responsive Arabic and French presentation.
- `assets/site.js` handles language navigation and the mobile menu.
- YouTube branding images are hosted locally under `docs/assets/`.
- Legal routes must remain stable for Meta App Review.
- Do not rename the repository solely to improve the public URL; use the future custom domain instead.

Deployment status as of 2026-08-16:

- website commit: `2bd6aae` (`Build bilingual education website`)
- pushed to `origin/main`
- GitHub Pages build completed successfully with HTTPS enforced
- Jekyll build, responsive layouts, links, assets, JavaScript, and accessibility were validated
- accessibility audit reported zero violations after fixes
- repository files contain no em dash characters

The preferred local checkout path is:

`/home/sayto/Projects/SanjiChatBot`

---

# 31. Self-hosted operations and disaster recovery

The authoritative VPS inventory and shared PostgreSQL backup implementation are maintained outside this application repository:

- VPS infrastructure: `https://github.com/AhmedBenyahia/vps-infrastructure`
- PostgreSQL backup runbook: `https://github.com/AhmedBenyahia/vps-infrastructure/blob/main/postgres-backup/README.md`
- n8n deployment: `https://github.com/AhmedBenyahia/n8n-server`

The active PostgreSQL backup protects the `n8n` and `courses_platform` databases plus global roles. Its first S3 backup and disposable restore test passed on 2026-08-16. Daily timestamped backups are retained for 90 days. The current versions under `postgres/latest/` do not expire, so the last successful backup remains recoverable if scheduled backups stop.

n8n recovery metadata is stored in AWS Systems Manager Parameter Store in `eu-north-1`:

- `/sayto-vps/n8n/encryption-key`, `SecureString`
- `/sayto-vps/n8n/db-password`, `SecureString`

These names are configuration metadata, not secret values. Never retrieve or print parameter values in diagnostics, documentation, logs, or agent output. The original n8n encryption key is required to decrypt credentials restored from PostgreSQL.

The VPS receives only a dedicated write-only S3 backup credential. AWS root, administrator, restore, and SSM-reading credentials must never be installed on the VPS. Restore downloads are performed from a trusted operator workstation.

---

# 32. Short-lived PostgreSQL conversation context

The approved persistence design stores accepted inbound text messages and successful bot replies in a dedicated `sanji` PostgreSQL database. It is not part of n8n's internal schema and is intentionally excluded from the shared long-lived backup policy. The VPS database, roles, 15 initial partitions, and pg_cron daily maintenance jobs were provisioned on 2026-08-20. The active n8n workflow now uses the saved PostgreSQL credential.

`sanji.conversation_messages` is partitioned by UTC day. A `pg_cron` job creates upcoming partitions and a second daily job drops partitions older than the seven-day cutoff, yielding approximately seven to eight days of operational retention.

The workflow stores all accepted messages within that window, but queries only the latest 20 messages for the same Page ID and PSID before generating an OpenAI reply. It checks the existing table for an inbound Meta message ID before processing, preventing normal webhook retries from causing duplicate replies. A separate deduplication table is intentionally not used in this first version.

This phase adds no external observability service, audit store, or pg_cron result reporting. n8n execution-saving behavior remains unchanged by owner request. Meta Messenger remains the operational place to inspect customer conversations.

The versioned, secret-free database scripts in `database/` are the source of truth for this deployment. Do not commit database logins, passwords, connection strings, or credentials.
