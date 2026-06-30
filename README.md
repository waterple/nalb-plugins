# nalb-plugins

Personal Claude Code plugin marketplace. Holds one or more plugins; add more under `plugins/` and list them in `.claude-plugin/marketplace.json`.

## Plugins

### codex-consult
Claude stays the main driver and final synthesizer, but consults the local **Codex (GPT) CLI** to cross-check an answer's **logic, structure, and argumentation**. Facts stay grounded in authoritative sources — model agreement is treated as a disagreement detector, not as truth.

- Auto-triggers when you ask for a second opinion / cross-validation / structure-debate (Korean & English triggers), or run `/codex-consult <topic>`.
- Requires the `codex` CLI on PATH, logged in via ChatGPT subscription (`codex login`) — no API key needed.

## Install (local, for development)

```
/plugin marketplace add <path-to-this-repo>
/plugin install codex-consult@nalb-plugins
/reload-plugins
```

## Install (after publishing to GitHub)

```
/plugin marketplace add waterple/nalb-plugins
/plugin install codex-consult@nalb-plugins
```

## Layout

```
nalb-plugins/
  .claude-plugin/marketplace.json     # marketplace manifest (lists plugins)
  plugins/
    codex-consult/
      .claude-plugin/plugin.json      # plugin manifest
      skills/codex-consult/SKILL.md   # auto-trigger workflow + protocol
      commands/codex-consult.md       # /codex-consult slash command
      scripts/                        # optional manual wrappers
        codex-consult.ps1
        codex-consult.sh
```
