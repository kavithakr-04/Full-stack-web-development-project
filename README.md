# CineBook — Full-Stack Movie Ticket Booking Web Application

CineBook is a full-stack movie ticket booking web application built with **Python**, **Django**, **SQLite3**, **HTML/CSS**, and **JavaScript (AJAX)**. It supports role-based access for **Users** and **Admins**, real-time seat availability checks across tiered seating, ID verification uploads, session and cookie preference persistence, and downloadable booking receipts.

---

## Features

### User Module
- **Authentication & Dashboard:** Secure registration, login/logout, profile image updates, and a personal dashboard (`user_dashboard`) to view or manage active reservations.
- **Dynamic Movie & Showtime Browsing:** Browse active catalog titles, dates, and showtimes with real-time seat availability loaded asynchronously via AJAX (`JsonResponse`) without page reloads.
- **Tiered Theater Seat Selection:** Interactive 126-seat theater grid ordered by tier (**Gold**, **Diamond**, and **Platinum**) with conflict validation to prevent double-booking.
- **ID Card Upload & Validation:** Upload ID verification images (`.jpg`, `.jpeg`, `.png` up to 2 MB) with instant preview and download options before booking confirmation.
- **Session & Cookie Preferences:** Saves user seat-tier preferences and session state across visits.
- **Payment & Downloadable Tickets:** Simulated payment confirmation flow generating printable receipts and downloadable `.txt` ticket files.

### Admin Module
- **Catalog & Showtime Management:** Add, update, and manage active movies, posters, showtimes, and seat allocations.
- **Booking Oversight:** View and manage all customer bookings and verification records across the platform.

---

## Tech Stack

- **Backend:** Python 3.13, Django 6.1
- **Database:** SQLite3 (3NF-normalized schema with Django ORM + SQL query scripts)
- **Frontend:** HTML5, CSS3, Vanilla JavaScript, Fetch/AJAX
- **Media Handling:** Pillow (`ImageField` for movie posters, profile photos, and ID uploads)

---

## Project Structure

```text
Full-stack-web-development-project/
├── djangosite/
│   ├── djangoapp/          # Main CineBook app (models, views, forms, URLs, migrations)
│   ├── djangosite/         # Project settings, root URLs, WSGI/ASGI configuration
│   ├── media/              # Uploaded movie posters, profile images, and ID cards
│   ├── db.sqlite3          # SQLite3 database with sample catalog & booking data
│   ├── 12_Queries.sql      # Relational SQL queries for database evaluation
│   └── manage.py           # Django management utility
└── .gitignore              # Excludes virtual environments and cache artifacts
