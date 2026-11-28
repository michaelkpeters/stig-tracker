<p align="center">
  <svg width="64" height="64" viewBox="0 0 24 24" fill="none" stroke="#2563eb" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
    <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>
  </svg>
</p>

<h1 align="center">STIG Tracker</h1>
<p align="center">
  A lightweight, client-side web application for tracking <b>DISA STIG compliance</b>.
  <br>
  Designed to run in minimal-resource environments like <b>Proxmox LXC containers</b>.
</p>

<p align="center">
  <a href="#features">Features</a> ·
  <a href="#quick-install">Quick Install</a> ·
  <a href="#docker">Docker</a> ·
  <a href="#manual-setup">Manual</a>
</p>

---

## Features

- **SCAP XML Import** — Auto-import DISA SCAP results with system detection
- **Manual STIG Entry** — Add checks by hand with full metadata
- **Role-Based Access Control** — Admin vs. User roles with system-level filtering
- **Compliance History** — See previous scan results per rule over time
- **Age-Based Visual Alerts** — Cards turn yellow (3-6 months) or red (6+ months)
- **Justification Attachments** — Upload screenshots, PDFs, and evidence
- **Audit Log** — Track who did what, with CSV export for external auditors
- **Dark Mode** — Automatic and manual dark theme support
- **Zero External Dependencies** — No database server, no API keys, no cloud

---

## Quick Install

### Proxmox VE (Recommended)

Copy and paste this into your **Proxmox host shell**:

```bash
bash -c "$(wget -qLO - https://raw.githubusercontent.com/michaelkpeters/stig-tracker/main/install/proxmox-lxc.sh)"
```

The script will:
1. Create a Debian 12 LXC container (1 vCPU, 512MB RAM, 8GB disk)
2. Install Docker inside the container
3. Clone this repo and start the application
4. Print your access URL

### Docker

```bash
git clone https://github.com/michaelkpeters/stig-tracker.git
cd stig-tracker
docker compose up -d --build
```

Access at `http://localhost:8765`

### Manual (No Docker)

```bash
git clone https://github.com/michaelkpeters/stig-tracker.git
cd stig-tracker
python3 server.py
```

---

## Default Login

| Field | Value |
|-------|-------|
| Username | `admin` |
| Password | `admin` |

**Change the password immediately** after first login via the **Users** panel.

---

## Updating

### Inside the LXC container:

```bash
bash /opt/stig-tracker/install/update.sh
```

### Docker:

```bash
cd stig-tracker
git pull
docker compose up -d --build
```

---

## Architecture

| Component | Technology |
|-----------|-----------|
| Frontend | Vanilla HTML/CSS/JS |
| Storage | Browser IndexedDB (client-side) |
| Auth | Local users in IndexedDB |
| Server | Python 3 `http.server` |
| Container | Python 3.12 Slim + Docker Compose |

**Why client-side storage?**
- No database server to maintain
- Data stays on your network
- Works offline after first load
- Easy backup via the **Export Audit** button

---

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `PORT` | `8765` | HTTP server port |
| `HOST` | `0.0.0.0` | Bind address |

---

## Screenshots

*Dashboard with filterable card grid, stat cards, and age-based shading.*

---

## License

MIT — Use freely for internal security and compliance tracking.
