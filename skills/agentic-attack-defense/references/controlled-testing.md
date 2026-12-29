# Controlled attack simulation (authorized only)

Before buying any new "AI defense" product, measure what your current logging and alerting actually catch against an automated attacker. This page is about running such a test **safely**. It does not explain how to attack anything, and this skill will not run a simulation without the conditions below.

## Preconditions (all required)

- **Written authorization** from the system owner, naming the scope (hosts, apps, accounts), the window and the people on call.
- **A staging replica** wherever possible. If only production is faithful, use production-safe settings, strict rate limits, no value-moving endpoints and a named person who can stop the test.
- **Legal and licence check.** Many offensive frameworks are AGPL or similar; running internally is different from modifying and exposing one as a service. Clear rules of engagement with legal.
- **A third party if in doubt.** A reputable penetration-testing firm under contract is often the better route.

## Containment of the tool itself

Offensive tools are a supply-chain risk: forks and container images of popular ones have shipped with backdoors and exposed consoles.

- Use a **maintained, reviewed source, pinned to a commit or image digest.** Read the diff. Never a random fork or a `latest` tag.
- Run it in an **isolated network segment**, with the worker separated from the console and from any secrets.
- **No production credentials** on that host. Restricted egress to the in-scope targets and the model endpoint only.
- A **dedicated model API key with a hard spend cap.**
- **Data residency:** do not send source code, vulnerability details or real customer responses to a consumer model API. Use an enterprise endpoint with zero data retention, or a self-hosted model.
- Tear the environment down afterwards; rotate any credential it held.

## What to measure

Capture proxy, WAF, endpoint, cloud audit, auth, decoy and alerting logs for the window. Report per signal:

- time to first detection;
- time to containment;
- which signals fired, which fired falsely, which stayed silent;
- whether stage-two triggers fired and whether pre-approved containment would have been safe.

Repeat with a second tool so your detections are shown to be behavioral, not tool-specific. Promote to automatic blocking only the signals that were both early and clean.
