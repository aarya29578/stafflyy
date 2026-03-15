import { initializeApp } from 'firebase/app';
import { getAuth } from 'firebase/auth';
import { getFirestore } from 'firebase/firestore';
import { getStorage } from 'firebase/storage';
import { getMessaging } from 'firebase/messaging';

/**
 * STAFFLY ADMIN PANEL - FIREBASE CONFIG
 * Project: staf-e55a4 (matches Flutter apps)
 * This ensures admin panel can access data from Restaurant_app and Worker_app
 */
const firebaseConfig = {
  apiKey: "AIzaSyDIxN1LoockF8SgyNvkgfyvNUKDlk5SiSQ",
  authDomain: "staf-e55a4.firebaseapp.com",
  projectId: "staf-e55a4",
  storageBucket: "staf-e55a4.firebasestorage.app",
  messagingSenderId: "151144545522",
  appId: "1:151144545522:web:a1b2c3d4e5f6"
};

// Initialize Firebase
const app = initializeApp(firebaseConfig);

// Initialize services
export const auth = getAuth(app);
export const db = getFirestore(app);
export const storage = getStorage(app);
export const messaging = getMessaging(app);

export default app;
