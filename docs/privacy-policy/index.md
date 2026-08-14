---
layout: default
title: Privacy Policy
description: Privacy Policy for Sanji Chatbot and its Facebook Messenger service.
permalink: /privacy-policy/
---

# Privacy Policy

<p class="meta"><strong>Effective date:</strong> August 14, 2026 &nbsp; <strong>Last updated:</strong> August 14, 2026</p>

This Privacy Policy explains how **دروس خصوصية إبتدائي Online** ("we," "us," or "our"), based in Tunisia, processes information through Sanji Chatbot (the "Service"). The Service responds to customer-support and education-service inquiries submitted through Facebook Messenger. We are the operator responsible for the Service.

## 1. Scope

This policy applies to information processed by Sanji Chatbot when a person sends a message to a connected Facebook Page. Facebook and other service providers also process information under their own policies. This policy does not replace Facebook's privacy policy or control Facebook's independent processing of Messenger data.

## 2. Information We Process

Depending on the message and the data supplied by Meta, the Service may process:

- The content of Messenger messages and information voluntarily included in them.
- The available Messenger conversation history between the user and the connected Facebook Page, including earlier messages, replies, timestamps, sender roles, and related metadata returned by Meta when conversation-context retrieval is enabled.
- A Page-Scoped User ID (PSID), which identifies a Messenger user in relation to a particular Facebook Page.
- Facebook Page ID, sender and recipient identifiers, message ID, timestamp, and related conversation metadata.
- The webhook event and request metadata supplied by Meta, which may include event types or attachment metadata that the chatbot does not respond to.
- Technical workflow and delivery information needed to receive, route, troubleshoot, secure, and reply to a message.

We receive this information from the user through Facebook Messenger and from Meta's Messenger Platform. We do not ask for Facebook passwords, payment-card information, government identification numbers, health information, or other sensitive information through the chatbot. Users should not send sensitive or confidential information in Messenger messages.

## 3. How We Use Information

We process information only as reasonably necessary to:

- Receive and respond to customer-support and education-service questions.
- Retrieve the available Messenger conversation history from Meta and send that history to OpenAI to provide context and generate a response when conversation-context retrieval is enabled.
- Operate, secure, test, troubleshoot, and prevent misuse of the workflow.
- Comply with applicable law and valid legal requests.

We do not sell personal information. We do not use chatbot information for third-party advertising, automated credit or employment decisions, or unrelated profiling.

Depending on the circumstances and applicable law, processing is based on the user's request for a response, our legitimate interest in operating and securing customer support, consent where legally required, and compliance with legal obligations.

## 4. Storage and Workflow Records

Sanji Chatbot does not maintain a separate customer-profile or conversation-history database. The current repository workflow processes each accepted message independently, but the planned App Review version will retrieve the available Messenger conversation history from Meta whenever a new text message is accepted and send that history to OpenAI as context for the reply. The history is fetched on demand from Meta rather than maintained in a separate Sanji database. Meta continues to display and retain the Messenger conversation in its systems.

n8n Cloud runs the workflow. Depending on our n8n workspace configuration and plan, n8n execution records may contain the incoming webhook payload, Messenger identifiers, the retrieved conversation history, intermediate workflow data, the AI-generated response, and delivery results. Operational logs may also contain workflow diagnostics. These records are not used as a customer database, but they are stored copies and are subject to n8n configuration, plan limits, pruning, backups, and security or legal exceptions.

## 5. Service Providers and Disclosures

The information processed by each provider differs:

- **Meta Platforms, Inc. / Facebook Messenger:** delivers incoming messages and outgoing replies and maintains the Messenger conversation. See [Meta's Privacy Policy](https://www.facebook.com/privacy/policy/).
- **n8n:** runs the cloud automation workflow and processes the webhook payload, Messenger identifiers, conversation history retrieved from Meta, intermediate data, generated reply, and delivery result. Execution records and logs may be retained according to our workspace configuration and plan. See [n8n's Privacy Policy](https://n8n.io/legal/privacy/).
- **OpenAI:** receives our customer-support instructions and, when conversation-context retrieval is enabled, the available Messenger conversation history retrieved for the interaction. This can include both the user's earlier messages and the Page's earlier replies. We intend to exclude PSIDs, Page IDs, message IDs, and other technical identifiers from model input where they are not needed to generate a response. See [OpenAI API data controls](https://platform.openai.com/docs/guides/your-data), the [OpenAI Services Agreement](https://openai.com/policies/services-agreement/), and [OpenAI's Privacy Policy](https://openai.com/policies/privacy-policy/).
- **GitHub:** hosts these public legal pages and project documentation. GitHub is not used to process or store Messenger conversations. See the [GitHub Privacy Statement](https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement).

We may also disclose information if required by law, to respond to valid legal process, or to protect users, the Service, and the rights and safety of others. We do not authorize providers to use message data for their own advertising.

## 6. OpenAI API Processing

Each non-empty text message accepted by the current workflow is sent to the OpenAI API to generate a reply using the `gpt-5-mini` model. The current repository export sends the current message only. The planned App Review version will retrieve the available Messenger conversation history from Meta for every accepted text message and send that history to OpenAI so the model can generate a context-aware reply. This means earlier messages may be transmitted to OpenAI again each time a new message is processed. The model may change as the Service is updated; this policy will be updated if a change materially affects data processing.

OpenAI states that data sent to its API is not used to train or improve OpenAI models unless the API customer explicitly opts in. We do not use customer messages to train our own models. The current n8n node uses OpenAI's Responses API. Under OpenAI's standard controls, response application state may be stored for at least 30 days, and prompts, outputs, conversation history included in a request, and related metadata may also be retained in abuse-monitoring logs for up to 30 days. Each later request that includes the conversation history may create a new provider-side retention period for the data included in that request. Longer retention may apply when required by law or reasonably necessary to protect OpenAI's services or third parties. Different retention controls apply only when the relevant OpenAI organization and endpoint are configured and eligible for them. Current details are available in [OpenAI's API data controls documentation](https://platform.openai.com/docs/guides/your-data).

## 7. Retention

We retain information under our control only for as long as reasonably needed to operate, secure, and troubleshoot the Service and comply with legal obligations. We do not maintain a separate customer-profile or conversation-history database; conversation history is retrieved on demand from Meta when the context feature is enabled.

Meta retains the Messenger conversation according to the user's Facebook settings and Meta's policies. n8n execution records and operational logs are retained according to our workspace settings, plan limits, and applicable provider backup and security processes. We do not state a fixed n8n period here because it depends on those operational settings; we will review records accessible to us and delete applicable records in response to a verified request unless retention is required for security or legal compliance. OpenAI retention is described in Section 6.

## 8. International Processing

Meta, n8n, OpenAI, GitHub, and their subprocessors may process information in countries outside Tunisia. Those countries may have different data-protection laws. We use these providers subject to their contractual, privacy, and security commitments and limit the information sent to what is needed to operate the Service.

## 9. Security

We use reasonable technical and organizational safeguards appropriate to the Service, including provider credential storage, restricted access, and data minimization. However, no online transmission or system is completely secure. Users should avoid sending sensitive or confidential information through Messenger.

## 10. Children and Students

The education service concerns school-age students, but the chatbot is intended to be used through a Facebook account in accordance with Meta's age requirements. We do not verify age through the chatbot. A minor should use the Service only with the involvement and permission of a parent or legal guardian where required. Children below the minimum age permitted by Meta must not independently use the Service; a parent or guardian should contact us on their behalf.

Because a parent or guardian may provide information about a student, they should provide only what is necessary for the inquiry and should not provide health or disability information, precise location, school records, identification documents, or other sensitive information. Accepted text and, when enabled, earlier conversation history may be sent to OpenAI as described above. If we learn that a child submitted information contrary to these restrictions, we will review and delete records under our control unless retention is legally required. A parent or guardian may submit a deletion request.

## 11. User Rights and Choices

Subject to applicable law, a user may ask us to:

- Confirm whether we hold personal information about them.
- Provide access to or correct information under our control.
- Delete information under our control.
- Object to or restrict certain processing.
- Withdraw consent where processing depends on consent.

Instructions are available on our [User Data Deletion page]({{ '/data-deletion/' | relative_url }}). We may request limited information to verify the requester and locate the relevant interaction. We cannot directly delete copies controlled independently by Meta, OpenAI, or another provider, but we will address information under our control and explain relevant provider controls where applicable.

Users may also delete messages or manage account data using Facebook's settings and may contact Meta regarding data controlled by Meta.

## 12. Changes to This Policy

We may update this policy when the Service, providers, or legal requirements change. We will post the revised policy at this URL and update the date above. Material changes will be communicated where required by law.

## 13. Contact

**Operator:** دروس خصوصية إبتدائي Online<br>
**Location:** Tunisia<br>
**Email:** [coursenligne789@gmail.com](mailto:coursenligne789@gmail.com)

For privacy questions or rights requests, use the email above with a clear description of the request.
