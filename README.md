# FlutterHire — LinkedIn Job Application Mailer

A Flutter desktop/mobile app that helps Flutter developers automatically send job application emails to recruiters found in LinkedIn job posts.

## Features
- 📋 Paste LinkedIn job post text → auto-extracts recruiter emails
- 🤖 Auto-generates personalized cover letters
- 📧 Sends emails via Gmail SMTP (using App Password)
- 📊 Tracks status: Pending / Sent / Failed / No Email
- 👁 Preview email before sending
- 🗂 Queue multiple jobs and send all at once
- 💾 Saves your profile locally

---

## Setup Instructions

### 1. Install Flutter
Download Flutter SDK from https://flutter.dev/docs/get-started/install

### 2. Clone/Open Project
```bash
cd flutter_job_mailer
flutter pub get
flutter run
```
App Password: nfmq msvk jthc aajb

### 3. Setup Gmail App Password (REQUIRED)
Gmail blocks direct password logins for apps. You need an **App Password**:

1. Go to your Google Account → **Security**
2. Enable **2-Step Verification** (if not already)
3. Go to **App Passwords** (search for it in Google Account settings)
4. Click **Create App Password**
5. Give it a name like `FlutterHire`
6. Copy the 16-character password shown
7. Paste it in the app's **Profile → Gmail App Password** field

> Your real Gmail password is NEVER stored. Only the App Password is used.

### 4. Fill Your Profile
In the app:
- Enter your **Full Name** and **Gmail Address**
- Paste the **App Password**
- Set your **experience level** and **skills**
- Add your **LinkedIn and Portfolio URLs**
- Optionally write a **custom cover letter template**

---

## How to Use

1. Go to **LinkedIn** → Search "Flutter Developer" jobs
2. Open a job post → **Select all text** (Ctrl+A) → **Copy** (Ctrl+C)
3. In FlutterHire → Click **"Paste Job Post"**
4. Paste the text → Click **"Analyze Post"**
5. If a recruiter email is found → Click **"Add to Queue"**
6. Repeat for multiple jobs
7. Click **"Send All"** to send applications in bulk, or **"Send"** on individual cards

---

## Cover Letter Template Placeholders

Use these in your custom template:
- `{name}` → Your full name
- `{company}` → Company name (auto-detected)
- `{title}` → Job title (auto-detected)
- `{skills}` → Your skills list
- `{experience}` → Your experience level

---

## Dependencies

| Package | Purpose |
|---------|---------|
| `mailer` | Gmail SMTP email sending |
| `google_fonts` | Space Grotesk + Fira Code fonts |
| `shared_preferences` | Local profile storage |
| `flutter_animate` | UI animations |

---

## Platform Support
- ✅ Windows Desktop
- ✅ macOS Desktop
- ✅ Linux Desktop
- ✅ Android
- ✅ iOS

## Notes
- LinkedIn does NOT expose a public API — this app uses the **copy-paste approach** which works 100% reliably
- Email extraction uses regex to find valid email addresses in the pasted text
- Not all LinkedIn posts include recruiter emails — this tool works best with posts from recruiters who include their email in the description
