# Wellnest — Health and Wellness Tracker

A student wellbeing website for daily self check-ins, consent-aware counselling support, wellness alerts, and institutional reporting. The frontend is React, built with Vite; PHP 8.1+ and PDO provide the backend API, with MySQL/MariaDB for storage.

## Run with XAMPP

1. Start **Apache** and **MySQL** in the XAMPP Control Panel.
2. Install Node.js if it is not already installed.
3. In this project folder, run `npm install` and `npm run build`.
4. Open phpMyAdmin at `http://localhost/phpmyadmin`.
5. Import [`database.sql`](./database.sql). The script creates a separate `health_wellness_tracker_app` database, all 20 documented tables, and demo records. The app uses this separate database so an existing database with a different schema is not overwritten.
6. Open `http://localhost/Health%20and%20Wellness%20Tracker%20web/`.
7. Sign in with one of these seeded demo accounts:

   | Role | Username | Password |
   | --- | --- | --- |
   | Student | `student` | `Wellness123!` |
   | Administrator | `admin` | `Wellness123!` |

Both demo passwords are identical and intended only for local evaluation. Change or remove the demo accounts before deployment.

## Database configuration

The default settings match a typical local XAMPP installation: MySQL on `127.0.0.1`, database `health_wellness_tracker_app`, user `root`, and an empty password. To override them, set `HWT_DB_HOST`, `HWT_DB_NAME`, `HWT_DB_USER`, and `HWT_DB_PASSWORD` in the PHP process environment. The database connection uses PDO prepared statements and UTF-8.

Rebuild the production React assets with `npm run build` after changing files in `src/`. Apache serves the generated `react-dist/` assets alongside the PHP API.

## Included workflows

- Student sign-in and private daily check-ins for mood, sleep, activity, stress, and nutrition.
- Open student self-registration with a new student profile and account created together; an admission number is not required. Staff roles cannot register through the public form.
- One check-in per student per day, with database-backed history and mood trend visualisation.
- Automatically refreshed term mood, fitness, sleep, nutrition, and stress summaries.
- Critical alerts for high stress; administrators and wellness officers can acknowledge alerts.
- Separate student, counsellor, administrator, and aggregate-only leadership dashboards. Counsellors see student-level summaries only when the student has opted into sharing.
- Role-aware CSV reports. Head teacher and board reports exclude student identities and individual measurements.
- Audit entries for wellness check-ins and alert acknowledgement.
- Responsive page styling and role-aware navigation.

## Notes before production use

This is a working starter application, not a medical device or emergency service. Do not use the demo accounts with real student data. Before a live deployment, configure HTTPS, replace the demo users and credentials, establish a secure account-administration and password-reset process, review role assignments and retention policies, and complete an institutional privacy/security assessment. Do not expose phpMyAdmin or development database credentials publicly.
