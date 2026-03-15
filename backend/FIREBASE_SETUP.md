# 🔥 Firebase Setup Guide

## Step 1: Get Firebase Service Account Key

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your STAFFLY project
3. Click the gear icon ⚙️ → **Project Settings**
4. Go to **Service Accounts** tab
5. Click **Generate New Private Key**
6. A JSON file will be downloaded

## Step 2: Add Service Account to Backend

1. Rename the downloaded file to `serviceAccountKey.json`
2. Place it in the `backend/` folder (same level as package.json)
3. Make sure `.gitignore` includes `serviceAccountKey.json` ✅

## Step 3: Verify .env Configuration

Your `.env` file should have:

```
FIREBASE_SERVICE_ACCOUNT_PATH=./serviceAccountKey.json
```

## ⚠️ IMPORTANT SECURITY NOTES

- **NEVER commit** `serviceAccountKey.json` to Git
- **NEVER share** this file publicly
- This file has **FULL ADMIN ACCESS** to your Firebase project
- Keep it secure like a password

## Alternative: Use Environment Variables (Production)

For production deployments (Heroku, AWS, etc.), use individual credentials instead:

```
FIREBASE_PROJECT_ID=your-project-id
FIREBASE_CLIENT_EMAIL=firebase-adminsdk-xxxxx@your-project.iam.gserviceaccount.com
FIREBASE_PRIVATE_KEY="-----BEGIN PRIVATE KEY-----\n...\n-----END PRIVATE KEY-----\n"
```

Extract these from your `serviceAccountKey.json` file.

## 🧪 Test Firebase Connection

Once configured, start the server:

```bash
npm run dev
```

You should see:
```
✅ Firebase Admin initialized with service account file
🚀 STAFFLY Backend Server
📍 Server running on port: 5000
```

If you see errors, check:
- File path is correct
- JSON file is valid
- Firebase project is active
