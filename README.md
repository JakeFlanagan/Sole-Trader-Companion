# Sole-Trader Companion

Stock, sales and tax tracking for people who resell on Vinted, eBay and similar sites. It follows
each item from purchase to payment, works out the real profit after fees and postage, and totals
things up by tax year.

<p>
  <img src="docs/dashboard.webp" width="49%" alt="Dashboard">
  <img src="docs/stock.webp" width="49%" alt="Stock list">
</p>

**Looking for something to use? Try [Trading-Companion-Lite](https://github.com/JakeFlanagan/Trading-Companion-Lite).** It's the
smaller single-user version I use now, and it opens the same database files.

This is the original, with accounts, an offline-first app and an admin console. It's finished and
no longer maintained, but it can still be self-hosted.

## What's in here

| Folder | What it is | Built with |
| --- | --- | --- |
| [`backend/`](backend) | JSON API, accounts, databases and backups | Python, Flask, SQLite |
| [`app/`](app) | The app itself, for web, Android and desktop. Works offline and syncs later | Flutter |
| [`admin/`](admin) | Console for whoever runs the server | Flutter |

The app and the admin console both talk to the backend.

## Running it

Start with the backend:

```bash
cd backend
pip install -r requirements.txt
python3 app.py
# http://localhost:5000/api/v1
```

Then the app, in another terminal:

```bash
cd app
flutter pub get
flutter run -d chrome
```

Each folder's README covers setup, Docker and tests in full.

These were separate repos, joined here with their commit history.

## License

AGPLv3, see [LICENSE](LICENSE).
