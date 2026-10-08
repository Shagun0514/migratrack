# Migratrack 🧠

A simple app to track migraine episodes, triggers, and medication, and to turn that data into easy-to-read reports.

Migratrack has a **Flutter** mobile app and a **Node.js** backend. The app talks to the backend through **REST APIs** using JSON.

---

## Why I built this

Migraines are hard to understand without a record. Many people forget when an attack started, what might have caused it, or which medicine they took. Migratrack makes it easy to log these details and look back at them later, so patterns are easier to spot and can be shared with a doctor.

## Features

- Log migraine episodes (date, time, duration, severity)
- Record possible triggers (for example: sleep, stress, food)
- Track medication used for each episode
- View a history of past episodes
- Backend that stores the data in a structured way and combines it for summaries
- Generate reports from the saved data


## Tech Stack

| Part | Technology |
| --- | --- |
| Mobile app | Flutter (Dart) |
| Backend | Node.js |
| API | REST APIs, JSON |
| Database | MongoDB |
| Testing | Unit and integration tests |

## Project Structure

```
migratrack/
├── frontend/     # Flutter app
├── backend/      # Node.js server and REST APIs
└── README.md
```


## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Node.js](https://nodejs.org/) and npm
- Your database installed and running *(if needed)*

### 1. Clone the repository

```bash
git clone https://github.com/Shagun0514/migratrack.git
cd migratrack
```

### 2. Run the backend

```bash
cd backend
npm install
npm start
```

If your backend needs environment variables (like a database URL or port), create a `.env` file:

```
PORT=3000
DATABASE_URL=your_database_url_here
```

### 3. Run the Flutter app

```bash
cd frontend
flutter pub get
flutter run
```


## API Overview

*(Update the routes below to match your backend.)*

| Method | Endpoint | Description |
| --- | --- | --- |
| GET | `/api/episodes` | Get all migraine episodes |
| POST | `/api/episodes` | Add a new episode |
| PUT | `/api/episodes/:id` | Update an episode |
| DELETE | `/api/episodes/:id` | Delete an episode |
| GET | `/api/reports` | Get a summary report |


## Testing

The project includes unit and integration tests to check that the app and the APIs work correctly together.

```bash
# Backend tests
cd backend
npm test

# Flutter tests
cd frontend
flutter test
```


## What I Learned

- Building a mobile app with Flutter and connecting it to a backend
- Designing and using REST APIs with JSON
- Storing and combining data to create reports
- Writing unit and integration tests and fixing bugs found during testing

## Future Improvements

- Reminders to log episodes and take medicine
- Charts to show trends over time
- Exporting reports as PDF
- User login

## Author

**Shagun Mayank**
GitHub: [@Shagun0514](https://github.com/Shagun0514)

---

> ⚠️ Migratrack is a personal tracking tool and a learning project. It does not give medical advice. Please talk to a doctor about your health.
