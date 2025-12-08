# Swaddling Clothes - Setup Guide

A Rails 8 application for managing client visits and item distribution at Swaddling Clothes ministry.

## Prerequisites

- Ruby 3.3+
- PostgreSQL
- Node.js (for Tailwind CSS)

## Local Development Setup

### 1. Clone and Install Dependencies

```bash
cd /path/to/swaddling_clothes_new
bundle install
```

### 2. Database Setup

```bash
bin/rails db:create
bin/rails db:migrate
bin/rails db:seed  # Creates test users and sample data
```

### 3. Run the Development Server

```bash
bin/dev
```

Visit http://localhost:3000

**Test Credentials:**
- Admin: `admin@example.com` / `password123`
- Employee: `employee@example.com` / `password123`

---

## Heroku Deployment

### 1. Create Heroku App

```bash
heroku create your-app-name
heroku addons:create heroku-postgresql:essential-0
```

### 2. Deploy

```bash
git push heroku main
heroku run rails db:migrate
```

### 3. Create Admin User

```bash
heroku run "ADMIN_EMAIL=your@email.com ADMIN_PASSWORD=securepassword ADMIN_NAME='Your Name' bin/rails migrate_data:create_admin"
```

---

## Migrating Data from Old Production Database

### Option A: Direct Database Connection

If you can connect to the old Heroku database directly:

```bash
# Get the old database URL
heroku config:get DATABASE_URL --app OLD_APP_NAME

# Run migration task on new app
heroku run "OLD_DATABASE_URL='postgres://user:pass@host/db' bin/rails migrate_data:from_old_db" --app NEW_APP_NAME
```

### Option B: Using Database Dump

```bash
# 1. Capture backup from old app
heroku pg:backups:capture --app OLD_APP_NAME

# 2. Download the backup
heroku pg:backups:download --app OLD_APP_NAME
# Creates: latest.dump

# 3. Restore to new app (WARNING: This replaces all data)
heroku pg:backups:restore latest.dump DATABASE_URL --app NEW_APP_NAME --confirm NEW_APP_NAME

# 4. Run migrations to add new columns
heroku run rails db:migrate --app NEW_APP_NAME
```

**Note:** Option B copies the entire database including old schema. You may need to run migrations to add new fields (like `user_id` on visits).

---

## Application Structure

### User Roles

- **Admin**: Can manage items, categories, and users
- **Employee**: Can search clients, create visits, add items to visits

### Main Workflow

1. Employee logs in
2. Searches for or creates a client
3. Views client details and children
4. Starts a new visit
5. Uses checkout screen to add items with +/- buttons
6. Visit is automatically saved with employee's name

### Key Models

| Model | Description |
|-------|-------------|
| User | Employee accounts (email, password, admin flag) |
| Client | Families receiving assistance |
| Child | Children belonging to clients |
| Category | Item categories (Diapers, Formula, etc.) |
| Item | Individual items with default quantities |
| Visit | A client visit on a specific date |
| VisitItem | Items given during a visit with quantities |

---

## Rake Tasks

### Create Admin User
```bash
ADMIN_EMAIL=email ADMIN_PASSWORD=pass ADMIN_NAME=name bin/rails migrate_data:create_admin
```

### Import from Old Database
```bash
OLD_DATABASE_URL=postgres://... bin/rails migrate_data:from_old_db
```

---

## PWA Installation

The app is configured as a Progressive Web App. On mobile:

1. Visit the app in Chrome/Safari
2. Tap "Add to Home Screen"
3. The app will work like a native app

---

## Environment Variables

| Variable | Description | Required |
|----------|-------------|----------|
| `DATABASE_URL` | PostgreSQL connection string | Yes (Heroku sets automatically) |
| `SECRET_KEY_BASE` | Rails secret key | Yes (Heroku sets automatically) |
| `RAILS_ENV` | Environment (production) | Yes |

---

## Troubleshooting

### "You must be an admin to access this page"
Your user doesn't have admin privileges. Run:
```bash
heroku run rails console
> User.find_by(email_address: 'your@email.com').update(admin: true)
```

### Tailwind styles not loading
Run:
```bash
bin/rails tailwindcss:build
```

### Database connection issues
Check your DATABASE_URL:
```bash
heroku config:get DATABASE_URL
```
