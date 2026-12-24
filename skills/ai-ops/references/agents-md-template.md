# AGENTS.md Template for AI-Ops

Copy the section below into the workspace `AGENTS.md` (or a linked ops doc referenced from `AGENTS.md`). Start small with global links and one or two active services, then append new services and gotchas as investigations uncover them.

```markdown
## AI-Ops Environment

- **Timezone:** <UTC or local ops timezone, e.g., Europe/Copenhagen>
- **Default environment:** <prod>
- **Footprint:** Silent read-only only (no ticket writes, no chat posts, no live mutations)

### 1. Incident System (First Input for Tracked Incidents)
Where live incidents are logged so an incident ID (for example, an SC3 `IR` number or `INC` ticket) can be looked up first to pull details, timeline, and all comments:

- **System:** <e.g., SC3 / ServiceNow / PagerDuty / Jira Service Management>
- **Access:** <Browser / CLI / API (read-only only; never add comments, assign, or change status)>
- **Entry / Lookup URL:** <e.g., `https://sc3.internal/...` or direct ticket URL pattern `https://.../incident/<ID>`>
- **ID Format & Lookup Notes:** <e.g., "Input looks like `IR123456`; search in global bar, open Activity / Work Notes tab, and expand all comments and linked changes">

### 2. Recent Changes & Status
Where to check what changed recently and whether dependencies are healthy:

- **Deployments / GitOps:** <repo path, CLI command, or web URL, e.g., ArgoCD / Flux / GitHub Releases>
- **Change Tickets / Calendar:** <Jira / ServiceNow / SC3 change list URL or read-only CLI>
- **Feature Flags / Dynamic Config:** <LaunchDarkly / Unleash / SSM / Consul URL or CLI>
- **Status Pages:** <internal status URL, cloud provider status, key upstream vendor status URLs>

### 3. Running Service Code
Where the source code and deployment configuration for running services live:

| Service | Source Repo / Path | Deploy / Config Location | Runtime | Notes / Dependencies |
|---|---|---|---|---|
| `<service-a>` | `../service-a` or `<git-url>` | `../gitops/apps/service-a` | K8s / ECS / VM | Talks to `<db>`, `<queue>` |
| `<service-b>` | `../service-b` or `<git-url>` | `../terraform/service-b` | Serverless / K8s | Calls `<external-api>` |

### 4. Data & Telemetry
Read-only CLIs, APIs, MCPs, and browser-accessible UIs (Kibana, Dynatrace, Splunk, Grafana, Datadog, Sentry, etc.):

| Signal | Tool | Access | Entry Command or Browser URL | Query / Filter Hints |
|---|---|---|---|---|
| Metrics / APM | <Dynatrace / Grafana / Datadog> | Browser / CLI / MCP | `<url or command>` | Filter by `<tag/entity>`, check RED signals |
| Logs | <Kibana / Splunk / Loki> | Browser / API | `<url or command>` | Index `<prod-*>`, pin time range first |
| Traces | <Dynatrace / Jaeger / Tempo> | Browser / MCP | `<url>` | Note sampling rate (e.g., 10% head-sampled) |
| Runtime State | <kubectl / aws / az / ssh-ro> | CLI (read-only) | `<e.g., kubectl --context=prod-ro>` | Never read secrets or exec into pods |
| Alerts | <Alertmanager / PagerDuty / Opsgenie> | Browser / API | `<url>` | Read-only view only; never ack or silence |

### 5. Prior Incidents, Whiteboards & Runbooks
Institutional memory for known failure patterns, architecture sketches, and existing procedures:

| Source Type | Tool / Location | Access | Entry URL or Path | Search / Usage Notes |
|---|---|---|---|---|
| Runbooks | <Confluence / Git repo / Backstage> | Browser / Local | `<url or path>` | Search by service name or alert title |
| Previous Incident Whiteboards | <Miro / Mural / Excalidraw / Confluence> | Browser / Local | `<board folder or index URL>` | Check past outages, timelines, and recurring failure modes |
| Postmortems / PIRs | <Confluence / SC3 / Notion / Git> | Browser / Local | `<url or path>` | Search by component or error signature |

### 6. Topology & Known Gotchas
Unwritten operational facts that prevent wasted investigation loops:

- <Ingress and traffic path, e.g., "Cloudflare -> ALB -> ingress-nginx -> pods">
- <Shared bottlenecks, e.g., "Services A and B share Postgres cluster pg-core">
- <Scheduled noise, e.g., "Nightly billing batch runs 02:00 to 02:30 UTC and raises DB I/O">
- <Deployment lag, e.g., "Merging to main builds an image, then GitOps promotes via PR; main is not prod">
```

## Onboarding Checklist

When running the Setup Gate for the first time, gather at least:

1. The **incident system** lookup URL and ID format (for example, SC3 `IR` number lookup) if incidents are tracked there.
2. One place to inspect **recent changes** (GitOps repo, deploy log, or change ticketing view).
3. One place to inspect **service code** (local path or repo URL for the target service).
4. One place to inspect **live telemetry** (a read-only CLI or a browser URL to metrics/logs).
5. Where **existing runbooks and previous incident whiteboards or postmortems** live (if available).
6. The **timezone** used by the team's alerts and dashboards.

Leave unmapped fields as `TBD` rather than blocking an urgent triage; fill them in as you go.
