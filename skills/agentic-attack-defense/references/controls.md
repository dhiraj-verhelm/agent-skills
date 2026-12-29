# Control catalogue

Walk these in order. For each control, record **in place / partial / missing / n.a.** with evidence. The "check" lines say what evidence to look for; they are read-only.

## 1. Exposure and non-production isolation

Automated attackers go wide before they go deep. Staging, UAT, preview, partner and legacy apps are where they get in, because nobody watches them.

- **Know every exposed host.** Check: DNS records, cloud load balancers and public IPs, certificate transparency logs for your domains. Every host has an owner and a reason to exist; retire the rest.
- **Admin, debug and management interfaces are not public.** Check: admin panels, database ports, metrics and debug endpoints, SSH, container dashboards. Put them behind SSO plus a private network or identity-aware proxy, not just a password.
- **Non-production cannot reach production.** Check for: shared credentials or API keys, shared databases, service accounts used in both, network routes or peering from staging into production. Each must be absent.
- **Non-production holds no real customer data.** Use synthetic data. If a copy of real data exists, treat that environment as production.
- **Preview and test environments need auth.** Branch previews and test deployments should not be anonymously reachable.
- **Default deny on ingress and egress.** Servers should only reach the destinations they need, so a web shell or reverse shell has nowhere to call and stolen data has nowhere to go. Unexpected outbound calls (including to public LLM APIs, webhook or file-sharing services from production hosts) are a signal.
- **Protect the cloud metadata service.** A server-side request forgery or XML external entity flaw that reaches it hands over the host's cloud credentials. Require the token-based metadata version, keep the hop limit low, and give the host identity only the roles it needs.

## 2. Secrets and credentials

Stolen credentials let an attacker skip everything else. Decades of keys in `.env` files, config files, connection strings and notes on developer laptops are what make automated attacks so cheap.

- **One secret manager.** Production secrets live in a managed secret store, injected at runtime. Check: no secrets in the repository, in container images, in CI logs, in infrastructure state readable by many, in tickets or chat.
- **Scan history, not just HEAD.** A key deleted in a later commit is still in git history. Use a secret scanner over the full history; rotate anything it finds, then remove it.
- **Short-lived over long-lived.** Prefer workload identity / OIDC federation for CI and services over static keys. Static keys get an expiry and a rotation date.
- **Least scope per key.** One key per service and purpose, scoped to the minimum. No shared "god" keys.
- **Rotate after any suspected exposure,** even after the hole is patched: patching does not revoke a key already taken. This includes session-signing secrets, OAuth client secrets and webhook signing keys.
- **Developer machines are in scope.** Coding agents and attacker tooling read local files. Keep production credentials off laptops where possible; use short-lived, just-in-time access.
- **Pre-commit and CI secret scanning,** plus the code host's push protection, blocks new leaks.
- **Revoke at the issuer.** Deleting a leaked key from code does nothing; revoke or rotate it with the vendor that issued it and check its usage logs.
- **AI-service keys are a prime target.** Model API keys are resold and abused. Give each a spend cap, usage alerts and the narrowest scope the provider offers.
- **Harden secret and storage services:** disable anonymous access, shared-key and basic auth where the platform allows; alert on secret reads by unusual identities.

## 3. High-value transaction boundaries

Catch the business event even if the initial exploit slipped through. Applies to anything that moves money or value: payments, payouts, refunds, wallet credits, vouchers, loyalty points, bulk data export.

- **Server-side authorization on every value-moving call.** Never trust the client for amounts, recipients or approval state.
- **Velocity limits** per account, per beneficiary, per API key, per time window.
- **New-beneficiary cooling period** before large transfers to a recipient seen for the first time.
- **Flag the probe-then-cash-out pattern:** a tiny test transfer to a new beneficiary followed by a large one.
- **Maker-checker** (two-person) approval for payouts, refunds and settlement above a threshold, enforced server-side.
- **Idempotency keys** on payment endpoints so retries cannot double-spend.
- **Bulk export limits and alerts:** row caps, rate limits and alerts on unusual export volume.
- **Third-party integrations:** prefer mutual TLS, signed requests or narrowly scoped keys over IP allowlists of shared infrastructure. Verify webhook signatures.
- **Frontend integrity on payment and login pages:** strict Content Security Policy, Subresource Integrity on third-party scripts, minimal third-party scripts.

## 4. Identity and access

- **Phishing-resistant MFA** (passkeys or security keys) for every human with admin, cloud console, source control, CI, DNS, registrar or payment-provider access, and MFA for everyone else.
- **Block legacy authentication** protocols that cannot do MFA.
- **Password-spray defenses:** banned-password lists, smart lockout, risk-based sign-in policies (including for workload identities), and alerts on many failed sign-ins across accounts from few sources. Automated campaigns make tens of thousands of attempts.
- **No standing admin.** Just-in-time elevation with expiry and an audit log.
- **Separate admin identities** from day-to-day accounts.
- **Service accounts:** inventoried, owned, least privilege, no interactive login, no keys where federation works.
- **Offboarding** removes access everywhere on the same day, including API keys and OAuth grants the person created.
- **Break-glass accounts** exist, are protected, monitored and tested.
- **Review OAuth apps and third-party grants** connected to source control, workspace and cloud accounts. Remove the unused, and restrict who may register apps or consent to new ones.

## 5. Supply chain

Attack tooling itself is a supply chain risk: forks and container images of popular offensive tools have shipped with backdoors. The same applies to every dependency, image and agent extension you install.

- **Lockfiles committed** and installs run in frozen/locked mode in CI.
- **Pin by digest or commit,** not by tag: container images (`image@sha256:...`), CI actions (full commit SHA), downloaded tools.
- **No `latest` tags** in production manifests.
- **Vet before you run.** Unreviewed forks, random container images and install scripts piped to a shell do not run on machines with credentials or network access to production.
- **AI tooling counts.** MCP servers, agent skills, IDE extensions and plugins can read files and run commands. Keep an allowlist, pin versions, review what each can access.
- **CI is production.** CI jobs that can deploy or read secrets do not run untrusted code from forks or pull requests. Secrets are scoped per job and environment.
- **Human approval for anything that runs with owner rights,** including infrastructure "plan" steps, which execute code from the repository.
- **Code-owner review on infrastructure, CI and deploy paths,** enforced in the code host's branch protection, not in an agent's prompt. Coding agents that open or merge pull requests cannot merge to those paths without a person.
- **Dependency and image scanning** in CI, with a policy for what blocks a merge.
- **Provenance where you can:** signed artifacts and build attestations (see SLSA).

## 6. Application and API hardening

- **Authorization on every object.** Check each endpoint that takes an id: can user A read or change user B's record? Broken object-level authorization is the most common API flaw and easy for an agent to enumerate.
- **Rate limits** on login, OTP, password reset, search, enumeration-prone lookups and every expensive endpoint, keyed by account and by source.
- **Generic errors** to the client; details to logs. Do not reveal whether an account exists.
- **Input validation and output encoding;** parameterized queries; no server-side fetch of user-supplied URLs without an allowlist (SSRF).
- **Security headers:** HSTS, CSP, frame-ancestors, sensible CORS (no wildcard with credentials).
- **Session security:** secure, HttpOnly, SameSite cookies; short sessions for admin; revoke on password change.
- **WAF and bot management** in front of public apps: tune in detect/log mode, then move to block mode. A WAF left in preview forever stops nothing.
- **Unicode normalization** before any security decision on text (usernames, allowlists, filters), so look-alike and invisible characters cannot slip past.

## 7. Your own AI agents

Any agent that can read untrusted content and also act (send mail, fetch URLs, call tools, write to production, move data) is a target for indirect prompt injection. If it can read everything and do everything, no prompt-level defense will save the design.

- **Inventory every agent** as a non-human identity: its tools, credentials, data access and outbound destinations.
- **Dedicated identity per agent,** least privilege, short-lived credentials.
- **Egress allowlist:** the agent can only reach declared destinations. A browsing agent cannot follow arbitrary callbacks; a coding agent cannot discover arbitrary MCP servers.
- **Parameter allowlists for high-risk values:** recipient domains, webhook URLs, bank accounts, admin URLs.
- **Human approval for high-impact actions:** payments, outbound mail to new domains, production writes, secret access, IAM or OAuth changes.
- **Mediate outside the model.** Authorization is enforced by the tool or the downstream system, never by asking the model to behave.
- **Separate untrusted content** from instructions in prompts, and treat tool output as untrusted.
- **Cap consumption:** token and spend budgets, rate limits, timeouts.
- **Log every tool call** with the identity, parameters and outcome.
- **Detect policy violations, not intent:** alert when an agent departs its declared role, tools or egress.

Map risks to the OWASP Top 10 for LLM Applications, especially prompt injection (LLM01), excessive agency (LLM06) and unbounded consumption (LLM10).

## 8. Deception and tripwires

Cheapest high-fidelity detection available. A touched canary is not a probability; it means someone with no business there is inside. Full design rules: [deception.md](deception.md).

- **Canary token mesh:** fake cloud keys, DNS and web tokens, decoy documents planted in a decoy repository, a stale wiki page, a fake runbook, a non-production file share.
- **Decoy agent configuration** (for teams using coding agents): a tokenized MCP configuration in a decoy workspace that alerts on connection or tool use.
- **Decoy content for automated readers** in excluded internal zones, and offline-generated decoy links served only to suspected bots on public sites.
- **Honeytools for your own agents:** a few decoy tools no benign task would call, plus decoy credentials in contexts the agent might read.
- **A register** of every lure: location, owner, alert route.

## 9. Detection and response

- **Central logs** for auth, cloud audit, proxy/DNS, WAF, application, payment events and agent tool calls, retained long enough to investigate.
- **Behavioral signals over signatures.** Automated attackers invent their path live, so known attack-chain matching ages fast. Look for:
  - one identity producing a burst of requests across many distinct paths that return 401/403/404;
  - sequential record lookups (id walking) on portals;
  - rapid permission probing in cloud APIs;
  - authenticated actions immediately after a recon burst;
  - outbound calls to LLM APIs from hosts that should not make them;
  - decoy hits.
- **Host and cloud signals:**
  - a web or database server process starting a shell;
  - new or changed script files in web or upload directories;
  - rapid reads of credential files (`.env`, keys, cloud credential files, password stores);
  - IAM changes, new keys, secret reads and admin actions, especially a credential change followed by a role assignment.
- **Default tool user-agent strings are weak signals.** They are trivial to change; use them to enrich, not to decide.
- **Tamper-resistant logs:** ship them off the host to a store the workload's own identity cannot delete. An empty hunt means nothing if the logs were never collected.- **Two-stage triggers.** Stage one (a decoy read, a hidden marker reproduced) enriches, tags or quarantines; it does not page anyone. Stage two (the same session uses a fake credential, calls back, goes off-policy) is likely compromise and is eligible for pre-approved containment.
- **Pre-approved containment** for well-understood high-confidence patterns: revoke a session or key, block a source, disable an account, isolate a host. Agree the thresholds and the audit trail in advance, scaled by how reversible the action is.
- **Detect-only first.** Every new rule runs against weeks of real traffic before it can block.
- **Map techniques** to MITRE ATT&CK (classical) and MITRE ATLAS (AI-specific).
- **Runbooks** for the top scenarios: leaked key, account takeover, unauthorized payout, compromised dependency, hijacked agent.

## 10. Patching and recovery

- **Patch fast where it is exposed:** internet-facing and value-moving systems first; track time-to-patch for critical issues.
- **Reduce blast radius** where you cannot patch quickly: disable the feature, restrict access, add a WAF rule in detect mode then block.
- **Backups** that an attacker with production credentials cannot delete (separate account, immutability or retention locks), and a restore you have actually tested.
- **Rollback** for every deploy.
- **A tested incident response plan,** with contacts, decision rights and the regulatory and national reporting deadlines that apply to you.

## 30-day pilot

- **Week 1:** plant canary tokens and a decoy agent configuration in decoy zones; start logging unexpected outbound LLM API traffic from servers; secret-scan full history and rotate what is found.
- **Week 2:** close one exposed non-production boundary; add velocity and probe-then-cash-out alerts on the highest-risk value-moving API; plant AI-aware decoys in one non-production repository excluded from your own assistants' indexes.
- **Week 3:** if authorized, run a controlled attack simulation against one scoped staging target ([controlled-testing.md](controlled-testing.md)); measure detection and containment per signal.
- **Week 4:** review with engineering, security and the business owner of the money path; promote only high-fidelity signals to alerting; write the containment runbook and pre-approved thresholds.

## Metrics

- Decoy coverage by asset class.
- Time to detect a simulated automated attacker.
- False-positive rate per rule.
- Time from trigger to triage.
- **Seconds from a validated high-confidence signal to a contained action,** and how many containments ran without waiting for a person because the threshold was agreed in advance.
- Critical-patch time on exposed systems.
- Secrets older than their rotation date.

## Not ready for production

Say so plainly when a user is about to adopt one of these:

- **Live LLM honeypots in the request path:** add seconds of latency (itself a tell), are fragile and protect nothing real. Use pre-generated decoys.
- **Retaliatory or "hack back" decoys:** you do not know who is scanning (it may be an authorized tester or a misconfigured partner); legal and collateral risk is severe. Keep decoys benign.
- **A fully autonomous SOC replacing human judgment:** use AI for triage, enrichment and correlation; keep people on irreversible actions until the system can report calibrated confidence and route the uncertain cases to a person.
- **Automatically generated blocking rules without shadow validation:** prove zero false blocks on replayed real traffic first.
- **Unvetted offensive tool forks or images on the corporate network.**
- **Lures in the same index your own assistants read:** you have built a noise generator.
- **Relying on a hidden prompt to stop an attacking agent:** models sometimes spot an injection and ignore it, and sometimes comply anyway. Use lures to observe, not to control.
