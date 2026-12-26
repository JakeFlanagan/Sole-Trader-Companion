# STC Admin

The administrator console for the STC backend: accounts, sessions,
lockouts, and what is on disk. A separate Flutter web app from
`STC-Frontend-Flutter`, served on its own hostname, talking to the same
`/api/v1` backend.

## Why it is a separate app

The user-facing app is for one person's own books. This is for whoever
runs the server, and the two have almost nothing in common beyond the
login form:

- **Different data.** Every screen here reads `/api/v1/admin/*`, which no
  ordinary account can reach at all.
- **Different failure modes.** The app caches to a local drift database so
  it keeps working offline. This one deliberately does not - an operator
  acting on a stale user list disables the wrong account, and a local copy
  of everyone's account data on a laptop is a liability with no upside.
- **Different blast radius.** One button here permanently deletes somebody
  else's databases. That does not belong one tab away from the inventory
  screen.

What the two do share - the Dio client and its refresh interceptor, token
storage, the JWT decoding, the palette and theme - is copied rather than
extracted into a package. That is a deliberate trade: two small copies
that can be diffed, over a shared library that turns every change to
either app into a version bump in three repositories. Keep them in step by
hand, and keep the Flutter version pinned in both Dockerfiles the same.

## What it can do

| Screen | What it is for |
| --- | --- |
| Overview | Headline figures, and a "needs attention" list: lockouts, disabled accounts, orphaned files, and configuration that is silently doing nothing (an unset SMTP host, a missing Redis). |
| Users | Every account with its live session count. Disable, enable, delete, end all sessions, and set a password without knowing the old one. |
| Lockouts | Who is locked out of login and until when, with a button to clear it. Names here need not be real accounts - a page full of usernames nobody owns is what credential stuffing looks like from the inside. |
| Storage | Every database file, by account, with an on-demand encrypted backup. Also the orphaned directories deleted accounts leave behind, and the only way to clear them without an ssh session. |
| Backend | What is running: build sha, uptime, versions, disk, and the non-secret half of the configuration. Read-only, permanently. |

Two actions are irreversible, and both make you type the account name or
user id before the button works: deleting an account, and deleting the
files it left behind.

## What gates it

The backend does, not this app. Every `/api/v1/admin/*` route requires an
access token whose `role` claim is `admin` and answers 403 otherwise (see
`blueprints/admin.py` in STC-Backend-Flask). This console reads the same
claim locally to decide what to *show* - which is a convenience, not a
control: the token is not signature-verified here, so editing your own
stored one to say `admin` gets you a console full of buttons that all
return 403.

There is no way to *become* an admin through the API. `/auth/register`
always creates a `user`, and no route changes a role, so this app has no
"new admin" button either - inventing one would be inventing a
privilege-escalation path the backend does not have. A second admin is
made the way the first one was: `ADMIN_USERNAME` in `settings.cfg` on a
fresh install, or a deliberate edit to `auth.db`.

## Running it locally

```bash
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:5000/api/v1
```

The address is also editable at run time from the login screen or the
sidebar, and is remembered - the compile-time value is only the default.
It is shown on the login screen on purpose: "why is production empty" is
nearly always "you are signed in to staging".

```bash
flutter analyze --fatal-infos
flutter test
```

## Building the image

```bash
docker build -t stc-admin:local \
  --build-arg API_BASE_URL=https://db.sole-traders.uk/api/v1 .
```

Do NOT build this on the production VPS. A Flutter web release build will
not fit alongside everything else on a 4GB box; CI builds it and the
server only ever pulls. See `.github/workflows/ci.yml`, which publishes to
GHCR (and to Docker Hub if `DOCKERHUB_USERNAME`/`DOCKERHUB_TOKEN` are set)
with the same tag scheme as the other two repos: `main`, a semver tag, and
`sha-<commit>`. Deploy by sha; that is what makes a rollback possible at
11pm.

## Deploying it

The console lives on its own hostname. Three things have to line up, and
missing any one of them looks like a different problem than it is:

1. **DNS and the tunnel.** Add an ingress rule for the hostname pointing at
   Caddy, and write the CNAME with
   `cloudflared tunnel route dns <tunnel> admin.sole-traders.uk`.

2. **A single-level subdomain.** Cloudflare's Universal SSL covers
   `example.uk` and `*.example.uk` and nothing deeper. `admin.example.uk`
   works on the free plan; `admin.app.example.uk` fails the TLS handshake
   unless you pay for Advanced Certificate Manager.

3. **CORS.** Add the console's origin to `ALLOWED_ORIGINS` in the
   backend's `settings.cfg` and restart it. Without this every screen
   fails with a CORS error that looks exactly like the backend being down.
   The Backend screen lists the origins currently allowed, which is the
   first place to look when it happens anyway.

The container serves static files, writes nothing, needs no capabilities
and publishes no ports - Caddy reaches it over the internal compose
network. See the `adminui` service in the deployment's compose file.
