# AGENTS.md Template for AI-Ops

Copy the section below into the workspace `AGENTS.md` (or a linked ops doc referenced from `AGENTS.md`). Start small with global links and one or two active services, then append new services and gotchas as investigations uncover them.

```markdown
## AI-Ops Environment

- **Timezone:** <UTC or local ops timezone, e.g., Europe/Copenhagen>
- **Default environment:** <prod>
- **Footprint:** Silent read-only only (no ticket writes, no chat posts, no live mutations)

### 1. Recent Changes & Status
Where to check what changed recently and whether dependencies are healthy:

- **Deployments / GitOps:** <repo path, CLI command, or web URL, e.g., ArgoCD / Flux / GitHub Releases>
- **Tickets / Change Calendar:** <Jira / ServiceNow / Linear URL or read-only CLI>
- **Feature Flags / Dynamic Config:** <LaunchDarkly / Unleash / SSM / Consul URL or CLI>
- **Status Pages:** <internal status URL, cloud provider status, key upstream vendor status URLs>

### 2. Running Service Code
Where the source code and deployment configuration for running services live:

| Service | Source Repo / Path | Deploy / Config Location | Runtime | Notes / Dependencies |
|---|---|---|---|---|
| `<service-a>` | `../service-a` or `<git-url>` | `../gitops/apps/service-a` | K8s / ECS / VM | Talks to `<db>`, `<queue>` |
| `<service-b>` | `../service-b` or `<git-url>` | `../terraform/service-b` | Serverless / K8s | Calls `<external-api>` |

### 3. Data & Telemetry
Read-only CLIs, APIs, MCPs, and browser-accessible UIs (Kibana, Dynatrace, Splunk, Grafana, Datadog, Sentry, etc.):

| Signal | Tool | Access | Entry Command or Browser URL | Query / Filter Hints |
|---|---|---|---|---|
| Metrics / APM | <Dynatrace / Grafana / Datadog> | Browser / CLI / MCP | `<url or command>` | Filter by `<tag/entity>`, check RED signals |
| Logs | <Kibana / Splunk / Loki> | Browser / API | `<url or command>` | Index `<prod-*>`, pin time range first |
| Traces | <Dynatrace / Jaeger / Tempo> | Browser / MCP | `<url>` | Note sampling rate (e.g., 10% head-sampled) |
| Runtime State | <kubectl / aws / az / ssh-ro> | CLI (read-only) | `<e.g., kubectl --context=prod-ro>` | Never read secrets or exec into pods |
| Alerts | <Alertmanager / PagerDuty / Opsgenie> | Browser / API | `<url>` | Read-only view only; never ack or silence |

### 4. Topology & Known Gotchas
Unwritten operational facts that prevent wasted investigation loops:

- <Ingress and traffic path, e.g., "Cloudflare -> ALB -> ingress-nginx -> pods">
- <Shared bottlenecks, e.g., "Services A and B share Postgres cluster pg-core">
- <Scheduled noise, e.g., "Nightly billing batch runs 02:00 to 02:30 UTC and raises DB I/O">
- <Deployment lag, e.g., "Merging to main builds an image, then GitOps promotes via PR; main is not prod">
```

## Onboarding Checklist

When running the Setup Gate for the first time, gather at least:

1. One place to inspect **recent changes** (GitOps repo, deploy log, or ticketing view).
2. One place to inspect **service code** (local path or repo URL for the target service).
3. One place to inspect **live telemetry** (a read-only CLI or a browser URL to metrics/logs).
4. The **timezone** used by the team's alerts and dashboards.

Leave unmapped fields as `TBD` rather than blocking an urgent triage; fill them in as you go.
