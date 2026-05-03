# Hermes Session Viewer

A zero-dependency web viewer for Hermes Agent sessions, served by Caddy.

## Architecture

```
+-----------+     export-sessions.sh      +-------------------+
|  Hermes   |  -------------------------->  |  sessions.jsonl   |
|  SQLite   |     (every 30s via systemd)  |  (webroot)        |
+-----------+                             +-------------------+
                                                  |
+-----------+     fetch('sessions.jsonl')       |
|  Browser  |  <---------------------------------+
|  (you)    |          Caddy (:8080)
+-----------+
```

## Files

| File | Purpose |
|------|---------|
| `index.html` | Session viewer. Pure JS, no build step. Auto-refreshes every 10s. |
| `plan.html` | Plan viewer. Renders markdown + Mermaid diagrams. Copy/print ready. |
| `plans/` | Published plans directory. Each plan is a `.md` file. |
| `Caddyfile` | Caddy config. Serves static files on `:8080`. |
| `export-sessions.sh` | Exports `hermes sessions export` into `sessions.jsonl`. |
| `export-plan.sh` | Publishes a plan `.md` to the webroot for URL sharing. |
| `sessions.jsonl` | Live session data (auto-generated). |
| `README.md` | This file. |

## Quick Start

### 1. Start Caddy (if not already running)

```bash
cd ~/hermes-session-viewer
~/.local/bin/caddy run --config Caddyfile
```

Or background it:

```bash
nohup ~/.local/bin/caddy run --config Caddyfile > caddy.log 2>&1 &
```

### 2. Open in browser

```
http://<your-server-ip>:8080
```

The page auto-loads `sessions.jsonl` and refreshes every 10 seconds.

### 3. Export sessions on demand

```bash
cd ~/hermes-session-viewer && bash export-sessions.sh
```

Or use the systemd timer (already enabled):

```bash
systemctl --user status hermes-session-export.timer
```

## Auto-refresh setup (systemd)

The timer is already installed and running:

```bash
# Check status
systemctl --user status hermes-session-export.timer

# View logs
journalctl --user -u hermes-session-export.service -f

# Disable
systemctl --user disable hermes-session-export.timer
systemctl --user stop hermes-session-export.timer
```

It exports all sessions every **30 seconds**.

## Making it public

Edit `Caddyfile` and change `:8080` to your domain:

```caddy
your-domain.com {
    root * /home/lightning-farron/projects/github/hermes-session-viewer
    file_server
    encode gzip

    # Optional basic auth
    basicauth {
        admin $2a$14$...
    }
}
```

Generate a password hash:

```bash
~/.local/bin/caddy hash-password
```

Then reload Caddy:

```bash
~/.local/bin/caddy reload --config Caddyfile
```

Caddy will automatically handle HTTPS.

## Features

- **Live reload**: page polls `sessions.jsonl` every 10s
- **Session chips**: switch between exported sessions
- **Message cards**: user / assistant / tool / system roles with color coding
- **Tool calls**: formatted JSON arguments
- **Reasoning**: collapsible reasoning boxes
- **Stats bar**: session ID, model, message count, source
- **Manual refresh button**: force-reload without waiting
- **File load**: drop any exported `.jsonl` to view locally

---

## Plan Viewer (`plan.html`)

In addition to session viewing, this setup includes a **Plan Viewer** for sharing markdown plans with Mermaid diagrams via URL.

### Publishing a plan

```bash
bash ~/hermes-session-viewer/export-plan.sh <SESSION_ID> /path/to/plan.md
```

Example:
```bash
bash ~/hermes-session-viewer/export-plan.sh 20260502_060143_db6da5f9 ~/.hermes/plans/migration.md
```

### Viewing a plan

Open the URL in any browser:

```
https://your-domain.com/plan.html?session=20260502_060143_db6da5f9
```

The plan viewer:
- Renders full markdown with GitHub-dark styling
- Renders Mermaid diagrams as SVG (flowcharts, sequence diagrams, etc.)
- **Copy Markdown** button — copies raw markdown to clipboard
- **Print** button — prints or saves as PDF
- Works on mobile

### Writing plans with Mermaid

Include diagrams inline in your markdown:

````markdown
## Architecture

```mermaid
graph TD
    A[Client] --> B[API Gateway]
    B --> C[Service]
```
````

Supported Mermaid types: flowcharts, sequence diagrams, class diagrams, ER diagrams, Gantt charts, state diagrams, pie charts.
