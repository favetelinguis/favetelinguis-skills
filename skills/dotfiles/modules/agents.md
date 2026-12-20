# Coding Agents (`pi`)

## Platform scope

Any OS (Linux, macOS, WSL, headless servers).

## Dependencies

- [`packages-and-mise.md`](packages-and-mise.md) for `pi-coding-agent`, `node`/`npx` (for Playwright MCP), and `java-index` (`jindex`, optional for Java MCP).
- [`dev-skills.md`](dev-skills.md) for installing `~/.agents/skills` (Matt's skills and personal skills).

## Install

Install `npm:@earendil-works/pi-coding-agent` via `mise` (see [`packages-and-mise.md`](packages-and-mise.md)).

## Configure & adapt

All `pi` configuration lives under `~/.pi/agent/`. Inspect existing files first and merge keys rather than wiping machine-generated fields (`deviceId`, changelog versions) or auth files (`auth.json`, `mcp-auth.json`).

### 1. Global agent instructions (`~/.pi/agent/AGENTS.md`)

Include the sections relevant to the host (omit the Voxtype section on machines without Voxtype):

```markdown
## Terminal (Herdr + Bash)

Use Herdr for terminal control across panes, tabs, and workspaces.

When running commands in Herdr panes or tabs, write idiomatic Bash so the live session stays native for the human watching.

## Dictation (Voxtype)

Prompts are often dictated via Voxtype; decode phonetic mishearings in context.

When you catch a clear mishearing, suggest a `"heard" = "intended"` entry for `[text.replacements]` in `~/.config/voxtype/config.toml`; leave the file untouched unless asked.
```

Adapt `Bash` in the Herdr section if the host's primary shell is `Zsh` or `Fish`.

### 2. Settings (`~/.pi/agent/settings.json`)

Merge these portable keys into `~/.pi/agent/settings.json` (preserve any existing `deviceId`, `lastChangelogVersion`, or `extensionChangelogVersions`):

```json
{
  "defaultProvider": "openrouter",
  "defaultTools": ["+codemode"],
  "theme": "light",
  "treeFilterMode": "no-tools",
  "hideThinkingBlock": false,
  "packages": [
    "npm:pi-web-access",
    "npm:@alignfirst/pi-subagent"
  ],
  "compaction": {
    "keepRecentTokens": 40000
  }
}
```

Ask the user if they want to pin specific `enabledModels` or model-specific `compaction.modelOverrides` on this machine, since preferred models change over time.

### 3. MCP servers (`~/.pi/agent/mcp.json`)

Merge into `~/.pi/agent/mcp.json`, resolving all paths dynamically for the target host (never hardcode another user's home directory):
- **`playwright`**: resolve `<cache-dir>` to `${XDG_CACHE_HOME:-$HOME/.cache}/pi/playwright-mcp` (create directory if needed).
- **`java-index`**: include only when `jindex` is installed; resolve `<jindex-path>` via `mise which jindex` or `command -v jindex`.

```json
{
  "mcpServers": {
    "playwright": {
      "command": "npx",
      "args": [
        "-y",
        "@playwright/mcp@latest",
        "--browser",
        "chromium",
        "--headless",
        "--isolated",
        "--viewport-size",
        "1440x900",
        "--output-dir",
        "<cache-dir>"
      ],
      "exposure": "codemode",
      "description": "Automated browser testing: navigate pages, inspect accessibility snapshots, interact with UI, take screenshots, and run Playwright assertions."
    },
    "java-index": {
      "command": "<jindex-path>",
      "args": ["mcp"],
      "exposure": "codemode",
      "description": "Java code navigation: inspect APIs, callers, implementations, file outlines, types and Spring or Quarkus configuration."
    }
  }
}
```

### 4. Authentication (manual post-step)

Never copy `auth.json` or `mcp-auth.json`. Remind the user to authenticate `pi` (for example OpenRouter API key) on the new machine.

## Verify

- `pi --version` succeeds.
- `jq empty ~/.pi/agent/settings.json` and `jq empty ~/.pi/agent/mcp.json` exit `0`.
- Every `command` binary in `~/.pi/agent/mcp.json` resolves on this host.
