# How to Deploy Your App

This guide walks you through putting your app online so real users can access it. No prior server experience is needed — just follow the steps in order.

> **Note:** This guide is automatically updated by the AI as your app evolves. New features, environment variables, and API endpoints will appear here as they are added.

---

## What You'll Need

Before you start, make sure you have:

- **A server or cloud account** — We recommend [DigitalOcean](https://digitalocean.com), [Hetzner](https://hetzner.com), or [Railway](https://railway.app). A $5-10/month server is enough to start.
- **A domain name** (optional but recommended) — e.g. `myapp.com`. You can buy one from [Namecheap](https://namecheap.com) or [Cloudflare](https://cloudflare.com).
- **Your project files** — Download your project from AppMuse (the "Download Project" button).

You do **not** need to install anything on your own computer for the Docker method below. Everything runs on the server.

---

## Option A: Deploy with Docker (Recommended)

This is the easiest method. Docker packages everything your app needs into a single setup that works the same way everywhere.

### Step 1: Get a Server

1. Sign up for [DigitalOcean](https://digitalocean.com) (or any cloud provider)
2. Create a new server (they call it a "Droplet"):
   - **Image:** Ubuntu 24.04
   - **Size:** Basic, $6/month (1 GB RAM) is enough to start
   - **Region:** Pick one close to your users
3. Once created, you'll get an **IP address** (e.g. `142.93.12.34`) — save this

### Step 2: Connect to Your Server

Open a terminal (or use the provider's web console) and connect:

```bash
ssh root@YOUR_SERVER_IP
```

Replace `YOUR_SERVER_IP` with the IP address from Step 1. You'll be asked for a password — use the one from your cloud provider.

### Step 3: Install Docker

Run these commands one by one on your server:

```bash
# Update the system
apt update && apt upgrade -y

# Install Docker
curl -fsSL https://get.docker.com | sh

# Verify it's working (should print a version number)
docker --version
```

### Step 4: Upload Your Project

On **your computer** (not the server), run:

```bash
scp -r ./your-project-folder root@YOUR_SERVER_IP:/root/app
```

This copies your project files to the server. Replace `your-project-folder` with the actual folder name.

### Step 5: Configure Your Settings

On the server:

```bash
cd /root/app

# Create your settings file from the template
cp .env.example .env

# Open it in an editor
nano .env
```

You need to fill in these values:

| Setting | What to Put | Example |
|---------|------------|---------|
| `DATABASE_URL` | Leave as-is (Docker handles this) | `postgresql://postgres:postgres@db:5432/app` |
| `JWT_SECRET` | A long random string (at least 32 characters). You can generate one by running `openssl rand -hex 32` | `a1b2c3d4e5f6...` |
| `JWT_REFRESH_SECRET` | Another long random string (different from the one above) | `f6e5d4c3b2a1...` |
| `PORT` | Leave as `3000` | `3000` |
| `NODE_ENV` | Change to `production` | `production` |
| `CORS_ORIGIN` | Your domain, or `*` for now | `https://myapp.com` |

Save the file: press `Ctrl+X`, then `Y`, then `Enter`.

### Step 6: Start Everything

```bash
docker compose up -d
```

This starts your backend, database, and cache — all in one command. The `-d` flag means it runs in the background.

**Verify it's working:**

```bash
# Check that all services are running (should show 3 services as "Up")
docker compose ps

# Test the backend (should return a JSON response)
curl http://localhost:3000/health
```

Your backend is now running on your server at port 3000.

### Step 7: Make It Accessible from the Internet

Right now the app only works on `localhost:3000` (inside the server). To make it accessible from the internet, you have two options:

**Option A: Quick access (no domain needed)**

Your app is already accessible at `http://YOUR_SERVER_IP:3000`. You can use this for testing, but it's not recommended for production.

**Option B: Set up a domain with HTTPS (recommended)**

1. Point your domain to the server IP (add an A record in your domain's DNS settings)
2. Install a reverse proxy with automatic HTTPS:

```bash
# Install Caddy (handles HTTPS automatically)
apt install -y caddy

# Configure it
cat > /etc/caddy/Caddyfile << 'EOF'
myapp.com {
    reverse_proxy localhost:3000
}
EOF

# Start Caddy
systemctl restart caddy
```

Replace `myapp.com` with your actual domain. Caddy will automatically get an SSL certificate — your app will be live at `https://myapp.com` within a minute.

---

## Option B: Deploy Manually (Without Docker)

Use this if you prefer to install everything yourself, or if your hosting provider doesn't support Docker.

### Step 1: Install Requirements on the Server

```bash
# Node.js 20
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt install -y nodejs

# PostgreSQL 16
apt install -y postgresql postgresql-contrib

# Redis (for caching and sessions)
apt install -y redis-server
```

### Step 2: Set Up the Database

```bash
# Switch to the PostgreSQL user
sudo -u postgres psql

# Inside the PostgreSQL prompt, run:
CREATE DATABASE app;
CREATE USER appuser WITH ENCRYPTED PASSWORD 'your_secure_password';
GRANT ALL PRIVILEGES ON DATABASE app TO appuser;
\q
```

Save this — your `DATABASE_URL` will be: `postgresql://appuser:your_secure_password@localhost:5432/app`

### Step 3: Set Up the Backend

```bash
cd /root/app/backend

# Create your settings file
cp .env.example .env
nano .env
# Fill in DATABASE_URL, JWT_SECRET, etc. (see the table in Step 5 of Option A)

# Install dependencies
npm install

# Set up the database tables
npx prisma db push

# Build the backend
npm run build

# Test it (press Ctrl+C to stop)
npm start
```

### Step 4: Keep It Running Forever

Install `pm2` so the backend stays running even after you close the terminal:

```bash
# Install pm2
npm install -g pm2

# Start the backend with pm2
pm2 start npm --name "app-backend" -- start

# Make it start automatically when the server reboots
pm2 startup
pm2 save
```

**Useful pm2 commands:**

```bash
pm2 status          # Check if it's running
pm2 logs app-backend  # View logs
pm2 restart app-backend  # Restart after changes
```

---

## Building the Mobile App

Once your backend is deployed, you need to update the app to point to your server before building.

### Step 1: Update the API URL

In your Flutter app, find where the API URL is configured and change it to your server's address:

- If you're using a domain: `https://myapp.com`
- If you're using an IP: `http://YOUR_SERVER_IP:3000`

### Step 2: Build for Android

```bash
cd app
flutter build apk --release
```

The built file will be at `build/app/outputs/flutter-apk/app-release.apk`. You can install this on any Android phone or upload it to the Google Play Store.

### Step 3: Build for iOS (requires a Mac)

```bash
cd app
flutter build ios --release
```

You'll need an Apple Developer account ($99/year) to publish to the App Store. Open the project in Xcode to configure signing and submit.

---

## Release Readiness Checklist

Before you publish the app to real users, work through this checklist once:

- **App identity** — Confirm the app name, icon, splash screen, and bundle identifiers/package names are correct for production.
- **API environment** — Verify the Flutter app points at your real production backend URL, not localhost or a staging server.
- **Authentication flow** — Test sign-up, sign-in, password reset, token refresh, and account logout on real devices.
- **Payments & subscriptions** — If your app charges money, verify every purchase path end-to-end in test mode before switching to live keys.
- **Notifications** — Confirm push notifications, email, or SMS flows on both success and failure paths.
- **Analytics / error tracking** — Make sure any analytics, crash reporting, or monitoring tools use production keys and do not log secrets.
- **Backup & recovery** — Decide how you will back up the database and how you would restore it if something breaks.

If you skip this step, the app may still "work" technically while being unready for real users or app store review.

---

## App Store / Play Store Checklist

If you plan to publish the app to Google Play or the Apple App Store, prepare these items before submission:

- **Privacy policy URL** — Required for most serious apps, especially if you collect user data.
- **Support email / contact page** — Stores often expect a reachable support address.
- **Screenshots and store copy** — Prepare real screenshots, a short description, and a full description for each store.
- **Age rating / content disclosures** — Complete the questionnaire honestly based on your app's features and content.
- **Third-party account disclosures** — Document any connected services such as Firebase, analytics, payment processors, AI APIs, or login providers.
- **Demo/test accounts** — If reviewers need login access, prepare a clean review account with clear instructions.
- **Signing / certificates** — Store your Android keystore and Apple signing credentials safely. Losing them can block updates later.

---

## Compliance & Data Handling Checklist

If the app stores personal data, handles payments, or serves customers in regulated regions, review these items:

- **Secrets** — Keep API keys, JWT secrets, database passwords, and webhook secrets only in environment variables.
- **Least privilege** — Give third-party integrations only the permissions they actually need.
- **User data visibility** — Review which roles can view, update, export, or delete user data.
- **Account deletion / data removal** — Decide how users request deletion and how you remove their stored data.
- **Logging policy** — Do not log passwords, tokens, payment details, or sensitive personal information.
- **Processor inventory** — Keep a list of providers you use, such as hosting, analytics, email, push, payments, and AI vendors.
- **Incident response** — Know who will be alerted and what steps you will take if the backend, database, or payment flow fails.

This is not legal advice, but it gives you a strong technical checklist before launch.

---

## Team Handoff Package

If someone else will maintain or ship the app after you, hand over these items together:

1. The GitHub repository or exported source code ZIP
2. The deployment environment variables (shared securely, never in chat or plain text docs)
3. The production URLs for backend, admin surfaces, and mobile API configuration
4. Access to cloud hosting, database, DNS, app store accounts, and payment dashboards
5. A short note describing scheduled jobs, third-party integrations, and known limitations
6. This deploy guide, updated with any project-specific commands, services, or release caveats

Doing this handoff cleanly makes it much easier for a team, client, or future maintainer to take over without guesswork.

---

## Environment Variables Reference

| Variable | Required | Description |
|----------|----------|-------------|
| `DATABASE_URL` | Yes | Connection string for your PostgreSQL database |
| `REDIS_URL` | No | Connection string for Redis (default: `redis://localhost:6379`) |
| `JWT_SECRET` | Yes | A random string used to sign login tokens. Keep this secret! |
| `JWT_REFRESH_SECRET` | Yes | Another random string for refresh tokens. Must be different from `JWT_SECRET` |
| `PORT` | No | Which port the backend runs on (default: `3000`) |
| `HOST` | No | Which address to listen on (default: `0.0.0.0` — all addresses) |
| `NODE_ENV` | No | Set to `production` on your server |
| `CORS_ORIGIN` | No | Your frontend URL, or `*` to allow all (default: `*`) |

> This table is automatically updated as new features are added to your app.

---

## API Endpoints

> This section is automatically updated as new endpoints are created.

---

## Troubleshooting

**"Connection refused" when accessing the app**
- Check that the backend is running: `docker compose ps` or `pm2 status`
- Check that the port is open: `curl http://localhost:3000/health`
- Make sure your firewall allows traffic on port 3000: `ufw allow 3000`

**"Database connection failed"**
- Verify `DATABASE_URL` is correct in your `.env` file
- Check that PostgreSQL is running: `systemctl status postgresql`
- With Docker: check `docker compose logs db`

**App loads but API calls fail**
- Make sure `CORS_ORIGIN` in `.env` matches your frontend URL
- Check that you updated the API URL in the Flutter app before building
- Check backend logs: `docker compose logs backend` or `pm2 logs`

**Need to update your app?**
1. Download the updated project from AppMuse
2. Upload it to the server (same `scp` command as before)
3. Restart: `docker compose down && docker compose up -d --build` or `pm2 restart app-backend`

---

## Need Help?

If you get stuck, come back to the chat in AppMuse and describe the problem — the AI can help you debug deployment issues.
