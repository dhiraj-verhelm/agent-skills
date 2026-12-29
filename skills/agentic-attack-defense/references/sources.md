# Sources and further reading

## Primary sources for this skill

The overall approach (boring controls first, four defender asymmetries of speed, cost, assurance and remediation, safe deception, two-stage triggers, pre-approved containment, and the "not ready for production" list) comes from two articles by Sanjeev Singh. This skill restates the ideas in its own words; read the originals for the full argument, data and references.

- ["Boring Scales: A Practical Enterprise Playbook Against Agentic Offensive Frameworks"](https://sanjeev41924.medium.com/boring-scales-a-practical-enterprise-playbook-against-agentic-offensive-frameworks-f80e155104a1), December 2026.
- ["When the Intruder Is an Agent: Can Deception Turn Autonomous AI Attacks Against Themselves?"](https://sanjeev41924.medium.com/when-the-intruder-is-an-agent-can-deception-turn-autonomous-ai-attacks-against-themselves-7e2ab9e67ec5), August 2026.

The articles in turn draw on national advisories (UK NCSC, CISA, FBI, CERT-In), vendor threat research and academic work on honeypots against AI agents, deception-based detection for tool-using agents, and indirect prompt injection observed on the public web. See the articles for those citations.

## Vendor guidance

- Microsoft Security, ["What defenders need to know about ARTEX, the agentic AI framework threat actors abuse"](https://www.microsoft.com/en-us/security/blog/2026/11/25/what-defenders-need-to-know-artex-agentic-ai-framework-threat-actors-abuse/), 25 November 2026: exposure reduction, sign-in hardening, secrets, metadata-service limits, host and network detection signals, and deception including tarpits and honeytokens. The controls in this skill are stated vendor-neutrally.

## Standards and frameworks

- [OWASP Top 10 for LLM Applications](https://genai.owasp.org/llm-top-10/): prompt injection, excessive agency, unbounded consumption.
- [OWASP API Security Top 10](https://owasp.org/www-project-api-security/): object-level authorization, rate limits, inventory.
- [OWASP Application Security Verification Standard (ASVS)](https://owasp.org/www-project-application-security-verification-standard/).
- [NIST Cybersecurity Framework 2.0](https://www.nist.gov/cyberframework).
- [CISA Secure by Design](https://www.cisa.gov/securebydesign).
- [SLSA](https://slsa.dev/): supply-chain levels for software artifacts.
- [MITRE ATT&CK](https://attack.mitre.org/), [MITRE ATLAS](https://atlas.mitre.org/) (AI-specific techniques) and [MITRE Engage](https://engage.mitre.org/) (adversary engagement and deception).

## Tooling referenced

- [Thinkst Canarytokens](https://canarytokens.org/): free canary tokens, including web, DNS, cloud-key and MCP-configuration tokens.
- [Cloudflare AI Labyrinth](https://blog.cloudflare.com/ai-labyrinth/): pre-generated decoy pages served to suspected AI crawlers.

Named products are examples, not endorsements. Choose tools that fit the stack being assessed.
