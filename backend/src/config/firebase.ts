import * as admin from 'firebase-admin';
import * as dotenv from 'dotenv';
import * as path from 'path';

dotenv.config();

// Initialize Firebase Admin SDK
const initializeFirebase = () => {
  try {
    // Option 1: Using service account file path
    if (process.env.FIREBASE_SERVICE_ACCOUNT_PATH) {
      // Resolve path from project root (where package.json is)
      const projectRoot = process.cwd();
      const relativePath = process.env.FIREBASE_SERVICE_ACCOUNT_PATH.replace(/^\.\//, '');
      const serviceAccountPath = path.join(projectRoot, relativePath);
      
      console.log(`📁 Loading service account from: ${serviceAccountPath}`);
      
      const serviceAccount = require(serviceAccountPath);

      admin.initializeApp({
        credential: admin.credential.cert(serviceAccount),
      });

      console.log('✅ Firebase initialized successfully');
    }
    // Option 2: Using individual credentials from environment
    else if (
      process.env.FIREBASE_PROJECT_ID &&
      process.env.FIREBASE_CLIENT_EMAIL &&
      process.env.FIREBASE_PRIVATE_KEY
    ) {
      admin.initializeApp({
        credential: admin.credential.cert({
          projectId: process.env.FIREBASE_PROJECT_ID,
          clientEmail: process.env.FIREBASE_CLIENT_EMAIL,
          privateKey: process.env.FIREBASE_PRIVATE_KEY.replace(/\\n/g, '\n'),
        }),
      });

      console.log('✅ Firebase initialized successfully');
    } else {
      throw new Error(
        'Firebase credentials not found. Please set FIREBASE_SERVICE_ACCOUNT_PATH or individual Firebase credentials in .env'
      );
    }
  } catch (error) {
    console.error('❌ Firebase initialization failed:', error);
    process.exit(1);
  }
};

initializeFirebase();

// Export Firebase Admin services
export const auth = admin.auth();
export const db = admin.firestore();

export default admin;
