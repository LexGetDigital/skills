# T3 Code quickstart: pick the right topology

T3 Code runs coding agents (Claude Code, Codex, OpenCode, …) as **threads** on a **T3 server**.
The desktop app, phone app and CLI are all clients of a server. Most confusion comes from not
knowing which server a client is talking to, so this guide starts there.

Written against T3 `0.1.15` (Dec 2026). Menu names can change; the concepts shouldn't.

## The four building blocks

- **Server (environment).** One per machine and user. It runs the agents and stores threads in `~/.t3/`.
  Only **one** server can own a `~/.t3` at a time.
- **Desktop app.** Either it **runs its own server** (the default, alive only while the app is open) or it's a
  **thin client** of a background service on the same machine.
- **Background service** (`t3 service install`). The same server, but always on: it survives closing the app
  and logging out (Linux/macOS; on Windows it starts at logon).
- **T3 Connect.** Your T3 account's relay. Every server you sign in to Connect shows up on all your
  devices (desktop + phone). Nothing listens on your LAN, and you don't need any network config.

There are also **three different "pairings"**. Mixing them up is the #1 source of pain:

1. **Connect sign-in** (`t3 up --connect`): puts a server on *your account*, so *you* can see it everywhere.
2. **`t3 pair`**: lets the desktop app on the *same machine* use the background service (thin client).
3. **`t3 pair --tailscale` + `t3 environment link`**: lets an *agent/automation on another machine*
   drive this server. This is advanced, and most people never need it.

## Decide your level

### Level 0: one machine, just the app (start here)
Install the desktop app from the GitHub release (`pingdotgg/t3code`), sign in to a harness, add a project
folder and start a thread. **No service, no Connect, no pairing.**
Stay here if you only use T3 while sitting at that machine.

### Level 1: reach it from your phone or another computer, via T3 Connect
Add Connect when you want to **watch, approve or start threads while away from the machine**.
Sign in through the app, or headless: `t3 up --connect --no-lan --headless`, then approve the device code at the URL it prints.
- On the phone, a new environment is **listed but hidden by default**. Flip its visibility toggle.
- Connect is for **humans**. You don't need linking to see all your machines; Connect already does that.

### Level 2: an always-on machine, with the background service
Install the service **only on a machine that should keep running agents when the app is closed**: a desktop
that stays on, a home server, or a box with local models. **Don't** install it on a laptop you only use interactively.
```bash
t3 service install
t3 environment name "my-box"   # how it appears on your devices
t3 status                      # expect: Service installed
```
- **Linux:** enable lingering (`sudo loginctl enable-linger $USER`) or it stops at logout.
- **Windows:** it's a per-user scheduled task that starts **at logon**, so after a reboot it's offline until you log in.
- **API keys:** the service does **not** read your `~/.bashrc`/`~/.zshrc`. Put harness keys in
  `~/.t3/service.env` (`chmod 600`), then `t3 service restart`.

**The desktop app on a service machine must become a thin client.** Otherwise it fights the service for
`~/.t3` ("This T3 home is unavailable … the background service is using this T3 home").
1. Close the app. In `~/.t3/userdata/desktop-settings.json` (Windows: `%USERPROFILE%\.t3\userdata\…`),
   **merge** in `"localEnvironmentEnabled": false`. Don't replace the file.
2. Start the app, run `t3 pair` in a terminal, and open the `t3code://pair…` link it prints (or use Settings → Environments → Add environment).
3. **Don't** set a global `T3CODE_HOME` to "separate" them. That also redirects the CLI, and pairing breaks.

**On a machine without the service**, leave the app alone: it runs its own server (Level 0).

### Level 3: one machine's agents drive another machine (linking)
Only do this if an **agent or automation** on machine A (the *driver*) needs to launch and steer threads on
machine B (the *target*). For example, an orchestrator that hands work to a box with a GPU. Humans don't need it.
Requirements, in this order (the pairing code expires in about 15 minutes, so do the networking first):
1. Both machines are on **Tailscale**, with MagicDNS + HTTPS certificates on. Tag them, then add an ACL grant
   from the driver's tag to the target's tag on **`tcp:443` only**. Remove any default allow-all rule
   that would also reach the target.
2. On **both** machines, merge `"linkedEnvironmentsEnabled": true` into `~/.t3/userdata/settings.json`
   (Settings → Labs), then `t3 service restart`.
3. On the **target**: `t3 pair --tailscale --ttl 15m --label driver`. This publishes the server via Tailscale Serve
   and prints a one-time pairing URL. It's a short-lived secret, so don't paste it anywhere permanent.
4. On the **driver**: `t3 environment link --from - --access <level>` with `<url> <code>` on stdin, then
   `t3 environment list` should show `reachable`.

Gotchas:
- Create the link **on the driver**. The target's "Link this machine to another machine" dialog goes the
  *opposite* way, and it defaults to full access.
- Access is the **lowest** of the link's level and the caller's own mode. Start with `approval-required`.
- `ping` works but every TCP port times out? That's the ACL.
- macOS with the standalone Tailscale app: `tailscale` isn't on the PATH, and a symlink crashes. Use a wrapper
  script: `TAILSCALE_BE_CLI=1 exec /Applications/Tailscale.app/Contents/MacOS/Tailscale "$@"`.

## Quick checks when something's wrong

- Thread fails instantly with no output → that harness isn't logged in **on the machine running the server**.
- Model "missing" from a list → lists are paged; launch with the model explicitly to be sure.
- App says the T3 home is unavailable → there's a service on this machine; make the app a thin client (Level 2).
- Link refused: "Linked environments is off on that machine" → set the flag on the **target**, restart, and retry
  with the same code. It survives.

## Worked example: a small agent factory (intermediate)

Four devices, one person:
- **orchestrator** (always-on Linux mini PC): runs an AI orchestrator agent. It has the **service**, **Connect** on,
  and no desktop app. It's the **driver** for both links below.
- **model-box** (Mac Studio): runs local models through OpenCode. It has the **service**, Connect on, keys in
  `service.env`, and the Tailscale wrapper script. It's a **link target**.
- **workstation** (Windows desktop, the human's daily machine): has the **service**, and the desktop app as a **thin
  client**. It's a **link target**. It's offline after a reboot until someone logs in, and that's acceptable for it.
- **phone**: the T3 app via Connect only, used to watch and approve threads from anywhere.

Network: Tailscale tags `tag:orchestrator`, `tag:model-box`, `tag:workstation`. Two grants:
`orchestrator → model-box tcp:443` and `orchestrator → workstation tcp:443`. Nothing else reaches the targets,
and the targets can't reach each other or the orchestrator.

Why it's shaped this way:
- Only the orchestrator has links, because only it automates. The human sees everything through Connect.
- Service everywhere work must continue unattended; thin client where a human also uses the app.
- The cheap local model on model-box does bulk work, and paid models run only where they're needed.
