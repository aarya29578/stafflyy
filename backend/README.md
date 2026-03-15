# STAFFLY Backend Server

Node.js + Express backend for STAFFLY platform.

## 🏗️ Architecture

- **Framework**: Express.js
- **Language**: TypeScript
- **Authentication**: Firebase Authentication
- **Database**: Firestore (via Firebase Admin SDK)
- **NO Firebase Cloud Functions** - This is a standalone Express server

## 📁 Project Structure

```
backend/
├── src/
│   ├── config/
│   │   └── firebase.ts          # Firebase Admin SDK initialization
│   ├── middlewares/
│   │   └── auth.middleware.ts   # JWT token verification
│   ├── routes/
│   │   └── health.routes.ts     # Health check endpoint
│   ├── app.ts                   # Express app configuration
│   └── server.ts                # Server entry point
├── package.json
├── tsconfig.json
└── .env                         # Environment variables (create from .env.example)
```

## 🚀 Setup Instructions

### 1. Install Dependencies

```bash
cd backend
npm install
```

### 2. Configure Environment Variables

Create a `.env` file from `.env.example`:

```bash
cp .env.example .env
```

Edit `.env` and add your Firebase credentials.

### 3. Add Firebase Service Account Key

1. Go to Firebase Console → Project Settings → Service Accounts
2. Click "Generate New Private Key"
3. Save the JSON file as `serviceAccountKey.json` in the `backend/` folder
4. Update `.env`: `FIREBASE_SERVICE_ACCOUNT_PATH=./serviceAccountKey.json`

### 4. Run Development Server

```bash
npm run dev
```

Server will start on `http://localhost:5000`

## 🧪 Testing

### Test Health Endpoint (Public)

```bash
curl http://localhost:5000/health
```

Expected response:
```json
{
  "status": "ok",
  "timestamp": "2026-01-26T...",
  "service": "STAFFLY Backend"
}
```

### Test Protected Endpoint (Requires Auth)

```bash
curl -H "Authorization: Bearer <FIREBASE_ID_TOKEN>" http://localhost:5000/protected-route
```

## 📝 Available Scripts

- `npm run dev` - Start development server with hot reload
- `npm run build` - Build TypeScript to JavaScript
- `npm start` - Run production server (must build first)
- `npm run clean` - Remove build output

## 🔐 Security

- All business logic is server-side only
- Firebase tokens are verified on every protected request
- Firestore is accessed via Admin SDK (full privileges)
- CORS is enabled (configure for production)

## ⚠️ Important Notes

- DO NOT use Firebase client SDK in backend
- DO NOT hardcode credentials
- ALL business logic must be in backend
- Frontend sends Firebase ID tokens via Authorization header

## 🎯 Next Steps

Wait for instructions to implement:
- User roles & permissions
- Shift management APIs
- Application flow APIs
- Admin APIs
