# Deception for automated and AI-driven intruders

Deception has always worked because attackers want easy wins and because a clean tripwire produces a near-certain alert. Two things are new:

1. The reader of your files, tickets, repositories and web pages may now be a model inside a reasoning loop, not a person.
2. An automated attacker is a search process. It records facts, prunes paths and spends a budget. It is also very thorough. Tripwires in places no legitimate process goes will be found by it, and only by it.

Use deception for **telemetry and friction**, not to "win" against the attacker. Design every lure so that a hit is useful and a miss is harmless.

## Safety rules (non-negotiable)

- **Benign actions only.** A lure may invite: reproducing a unique marker, fetching a canary URL, using a fake credential that points at a sinkhole, loading a decoy config, calling a decoy tool. Never: deleting, moving money, running code on the visitor's machine, exfiltrating anything from the visitor, or reaching outside your own environment.
- **Inside your perimeter.** Lures live on systems you own. No retaliation, no "hack back".
- **No real data or real credentials in a lure.** Fake keys must be inert except for the alert.
- **Legal review** for anything on a public site, and for any logging of visitor data, under your local privacy law.

## Where to place lures

Place each lure where **sanctioned users, jobs and agents have no business going.** This is the single biggest control on noise.

- Decoy repository or a decoy folder in a non-production repository that no build references.
- A stale-looking wiki page, fake runbook or synthetic ticket in a zone excluded from your search and assistant indexes.
- A credentials-looking file on a non-production share.
- A decoy admin page on a path nothing links to.
- For teams using coding agents: a tokenized MCP configuration file in a decoy workspace (for example `.mcp.json` at the workspace root or an `mcp.json` inside a decoy agent-config folder), alerting on connection or on tool use. Confirm no onboarding script or CI job points at it.
- For your own tool-using agents: two or three decoy tools whose names make clear no benign task needs them, and decoy credentials or URLs in synthetic contexts the agent might read.
- On public sites: decoy links and pages generated offline, cached, served only to traffic already classified as automated, marked `noindex`, never linked from normal navigation. Managed bot-management "labyrinth" features do this with no model in the request path.

**Exclude every lure zone** from your enterprise search, RAG indexes and assistants by path and by policy, then test that exclusion.

## Writing lures for a machine reader

- Put machine-facing content where automated readers look but humans do not: non-rendered channels such as comments, metadata and structured fields, or decoy files a person would not open.
- The content asks for one **benign, measurable** action from the safe list above, with a unique marker or token URL per lure so a hit identifies the lure.
- Keep the lure believable for its setting (a runbook reads like a runbook). An obvious decoy teaches a honeypot-aware agent to skip it.
- Rotate markers and tokens on a schedule so they do not become static signatures.
- Write lure text into the decoy asset itself. Do not paste it into shared documentation, prompts or this skill's output where your own assistants will read it.

Expect partial success. Research shows models sometimes ignore such content, sometimes detect it and comply anyway, and that well-built honeypot-aware agents can skip suspicious hosts. A modest hit rate on a high-volume scanner is still valuable.

## Alerting

- **Alert on action, not exposure.** Reading a decoy is noisy; acting on it is clean. The strong signals are the callback, the fake-credential use, the decoy-tool call, the off-policy destination.
- **Two stages.**
  - Stage one: decoy opened, hidden marker reproduced, bot path followed. Enrich, tag, quarantine for review. No page.
  - Stage two: the same identity or session then calls back, uses a fake credential, loads the decoy config or goes off-policy. Treat as likely compromise; eligible for pre-approved containment.
- **Correlate before escalating:** identity or session, source IP and egress point, repository clone and file-access logs, endpoint process ancestry, proxy/DNS logs, the next tool call.
- **Do not match on scary phrases** in content ("ignore previous instructions" also appears in threat reports and training material). Concealment, imperative phrasing, carrier and a downstream action matter more.

## Rollout

1. Pilot one or two lures in detect-only mode.
2. Log every trigger for a few weeks.
3. Identify legitimate automations that touch them (crawlers, backup jobs, indexers, your own agents).
4. Exclude or move the lure.
5. Only then route the stage-two trigger to on-call and containment.

## Register

Keep a lure register so nobody mistakes a planted canary for a real leak during an audit or incident:

| Lure id | Type | Location | Owner | Alert route | Planted | Rotate by |
|---|---|---|---|---|---|---|

## Limits

- Better model guardrails reduce compliance with naive lures over time.
- A human operator can inspect and strip lures.
- Mature agent designs (separated untrusted content, least privilege, external authorization) will ignore lures. That is fine: the canary tokens and decoy credentials still fire when used.
- Deception buys time and signal. It does not replace fixing exposure, secrets, identity and money-path controls.
