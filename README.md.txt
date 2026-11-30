# Wellnest - Health and Wellness Tracker

Wellnest is a role-based health and wellness tracking web application for schools and institutions. It supports student daily self-check-ins, term summaries, counselling referrals and consent controls, critical wellness alerts, audit logging, and role-aware CSV reporting.

The project combines a React frontend, a PHP 8.1+ API, and a MySQL or MariaDB database.

## Table of Contents

- [Features](#features)
- [Technology Stack](#technology-stack)
- [Requirements](#requirements)
- [Installation with XAMPP](#installation-with-xampp)
- [Demo Accounts](#demo-accounts)
- [Database Configuration](#database-configuration)
- [User Roles](#user-roles)
- [How to Use](#how-to-use)
- [Daily Wellness Values](#daily-wellness-values)
- [Project Structure](#project-structure)
- [API Overview](#api-overview)
- [Building the Frontend](#building-the-frontend)
- [Privacy and Security](#privacy-and-security)
- [Troubleshooting](#troubleshooting)

## Features

- Student account registration and secure sign-in
- Daily wellness check-ins for mood, sleep, physical activity, stress, and nutrition
- Updating a check-in for an existing date
- Personal mood and stress trend chart
- Automatic term summaries for mood, fitness, sleep, nutrition, and stress
- Critical stress alerts for scores of 7 or higher
- Acknowledgement of alerts by administrators and wellness officers
- Consent-aware counsellor summaries
- Separate dashboards for students, counsellors, administrators, wellness officers, head teachers, and board members
- Aggregate-only reporting for leadership roles
- CSV exports restricted by account role
- Audit records for account registration, check-ins, and alert actions
- Responsive interface for desktop and mobile screens
- CSRF protection and PDO database access

## Technology Stack

| Area | Technology |
| --- | --- |
| Frontend | React 18, JavaScript, CSS |
| Frontend build tool | Vite 6 |
| Backend | PHP 8.1+ |
| Database | MySQL or MariaDB |
| Database access | PHP PDO |
| Local server | Apache through XAMPP |
| Reports | CSV download |

## Requirements

- Windows with XAMPP
- Apache and MySQL enabled in XAMPP
- PHP 8.1 or newer
- Node.js and npm
- A modern web browser

## Installation with XAMPP

1. Copy or move the project folder into the XAMPP web directory:

   ```text
   C:\xampp\htdocs\
   ```

   The folder name should remain `Health and Wellness Tracker web`, because the instructions and example URL use that name.

2. Start **Apache** and **MySQL** from the XAMPP Control Panel.

3. Open a terminal in the project folder.

4. Install and build the React frontend:

   ```powershell
   npm install
   npm run build
   ```

5. Open phpMyAdmin:

   ```text
   http://localhost/phpmyadmin
   ```

6. Import [`database.sql`](./database.sql).

   The script creates the separate database `health_wellness_tracker_app`, 20 application tables, the base wellness indicators, two counsellor records, and demo users. Importing the script does not overwrite an existing database with a different name or schema.

7. Open the application:

   ```text
   http://localhost/Health%20and%20Wellness%20Tracker%20web/
   ```

The project also can be accessed from `index.php` or `login.php` while it is hosted under XAMPP.

## Demo Accounts

The seed script creates these local evaluation accounts:

| Role | Username | Password |
| --- | --- | --- |
| Student | `student` | `Wellness123!` |
| Administrator | `admin` | `Wellness123!` |

The demo password is not suitable for a live deployment. Remove or replace both demo accounts and change the database password before using real student data.

The seeded student account is linked to Alex Morgan. A new student can also create an account through the public registration form.

## Database Configuration

The default database settings in [`config.php`](./config.php) match a standard local XAMPP installation:

| Setting | Default |
| --- | --- |
| Host | `127.0.0.1` |
| Database | `health_wellness_tracker_app` |
| User | `root` |
| Password | Empty |

To use other values, set these environment variables in the PHP process:

| Environment variable | Database setting |
| --- | --- |
| `HWT_DB_HOST` | Host |
| `HWT_DB_NAME` | Database name |
| `HWT_DB_USER` | Database username |
| `HWT_DB_PASSWORD` | Database password |

For example, PowerShell environment variables may be set before starting PHP or a server session:

```powershell
$env:HWT_DB_HOST = "127.0.0.1"
$env:HWT_DB_NAME = "health_wellness_tracker_app"
$env:HWT_DB_USER = "root"
$env:HWT_DB_PASSWORD = "your-password"
```

Do not commit real database credentials to the project.

## User Roles

| Role | Available capabilities |
| --- | --- |
| Student | Register, sign in, submit personal daily check-ins, view personal trends and summaries |
| Administrator | View wellness records and alerts, acknowledge critical alerts, export detailed reports |
| Wellness Officer | View wellness records and alerts, acknowledge critical alerts, export detailed reports |
| Counsellor | View student-level summaries only when the student has consented to sharing |
| Head Teacher | View aggregate institutional trends and export aggregate-only reports |
| Board Member | View aggregate institutional trends and export aggregate-only reports |

Public registration creates a Student account only. It does not allow staff roles to be selected or created.

## How to Use

### Student

1. Sign in or select **Create an account**.
2. Complete the full name, email, gender, school level, and password fields.
3. Open **New check-in** from the student dashboard.
4. Choose a date no later than today.
5. Enter mood, sleep, activity, stress, and/or nutrition values.
6. Save the check-in.

Submitting the same indicator for the same student on the same date updates the existing record. The student dashboard is then refreshed with the latest values and term summaries.

### Administrator or Wellness Officer

1. Sign in with an account assigned to one of these roles.
2. Review the institution dashboard, recent records, and open alerts.
3. Acknowledge critical high-stress alerts when appropriate.
4. Download role-authorized CSV reports.

### Counsellor

A counsellor dashboard shows consented counselling summaries. Student details and summaries appear only where the student record has counselling sharing enabled.

### Head Teacher or Board Member

Leadership dashboards and exports show institution-level totals and averages. Student names, admission numbers, and individual measurements are excluded.

## Daily Wellness Values

| Indicator | Unit | Allowed range | Step |
| --- | --- | --- | --- |
| Daily mood | Score / 10 | 1–10 | 0.1 |
| Stress level | Score / 10 | 1–10 | 0.1 |
| Sleep duration | Hours | 0–14 | 0.5 |
| Active minutes | Minutes | 0–300 | 1 |
| Nutrition balance | Score / 10 | 0–10 | 0.1 |

A stress level of 7 or higher creates or refreshes a critical alert. The application prevents duplicate open alerts for the same student and indicator on the same day.

## Project Structure

```text
Health and Wellness Tracker web/
├── index.php                  React application entry point
├── login.php                  Login entry compatibility page
├── api.php                    JSON and CSV API endpoints
├── auth.php                   Session, login, role, CSRF helpers
├── config.php                 Application and database configuration
├── db.php                     PDO database connection
├── summaries.php              Term summary calculation helpers
├── database.sql               Database schema and seed data
├── style.css                  Application shell styling
├── src/
│   ├── main.jsx               React bootstrap
│   ├── App.jsx                Main UI and application state
│   ├── api.js                 Frontend API helper
│   └── app.css                Component styling
├── react-dist/                Production React build
├── vite.config.js             Vite configuration
├── package.json               Frontend dependencies and build script
├── admin_dashboard.php        Legacy role entry page
├── counsellor_dashboard.php   Legacy role entry page
├── leadership_dashboard.php   Legacy role entry page
├── student_dashboard.php     Legacy role entry page
├── reports.php                Standalone CSV report export
└── README.md                  Project documentation
```

The database schema includes terms, students, indicators, counsellors, users, indicator values, five wellness summary tables, counselling summaries, dashboards, dashboard widgets, report definitions, generated and scheduled reports, alerts, data sources, and audit records.

## API Overview

The React frontend communicates with `api.php` using JSON requests.

| Action | Method | Purpose |
| --- | --- | --- |
| `bootstrap` | GET | Get the session CSRF token and current user |
| `register` | POST | Create a student profile and Student account |
| `login` | POST | Authenticate a user |
| `logout` | POST | End the current session |
| `dashboard` | GET | Return role-specific dashboard data |
| `checkin-data` | GET | Return indicators and saved values for a date |
| `checkin` | POST | Save or update daily indicator values |
| `acknowledge` | POST | Acknowledge a wellness alert |
| `export` | GET | Download a role-appropriate CSV report |

State-changing API requests require the session CSRF token. Passwords are stored using PHP password hashing. Database statements use prepared PDO queries.

## Building the Frontend

Run the build after changing any file in `src/`:

```powershell
npm run build
```

Vite writes the production bundle to `react-dist/`. Apache serves this bundle and `api.php` from the same project folder.

For a clean rebuild, remove the generated build folder only when it is safe to do so, then run:

```powershell
npm run build
```

## Privacy and Security

Wellnest is a wellness tracking starter application, not a medical device or emergency service. It must not replace professional medical or mental-health care.

Before production use:

- Enable HTTPS.
- Replace demo accounts and credentials.
- Use strong, unique database credentials.
- Restrict access to phpMyAdmin and database tools.
- Establish secure account administration and password reset procedures.
- Review staff role assignments.
- Define data retention and deletion policies.
- Obtain appropriate consent before collecting or sharing student wellness information.
- Complete an institutional privacy and security assessment.
- Configure database backups and application error logging.
- Do not expose detailed records or personal information through public or shared systems.

## Troubleshooting

### “The React frontend has not been built”

Run:

```powershell
npm install
npm run build
```

Confirm that `react-dist/manifest.json` exists.

### Database connection failed

- Confirm MySQL is running in XAMPP.
- Re-import [`database.sql`](./database.sql).
- Confirm the database settings in [`config.php`](./config.php).
- Confirm the `HWT_DB_*` environment variables, if used.

### Login fails

- Confirm that `database.sql` was imported.
- Use `student` or `admin` and password `Wellness123!` for local demo accounts.
- Confirm that the account is active in the `users` table.

### Apache returns 404

Confirm that the project is directly inside `C:\xampp\htdocs\` and open:

```text
http://localhost/Health%20and%20Wellness%20Tracker%20web/
```

If the folder was renamed, replace the URL folder name with its actual name.

### Changes in React do not appear

Run `npm run build`, then refresh the browser. Disable a cached page or perform a hard refresh if necessary.
