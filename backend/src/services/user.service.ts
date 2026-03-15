import { db } from '../config/firebase';
import { UserRole } from '../middlewares/role.middleware';

export interface UserDocument {
  uid: string;
  email: string;
  role: UserRole;
  status: 'active' | 'blocked';
  createdAt: FirebaseFirestore.Timestamp;
  updatedAt?: FirebaseFirestore.Timestamp;
}

/**
 * Get user document from Firestore
 */
export const getUserDocument = async (uid: string): Promise<UserDocument | null> => {
  try {
    const userDoc = await db.collection('users').doc(uid).get();
    
    if (!userDoc.exists) {
      return null;
    }

    return userDoc.data() as UserDocument;
  } catch (error) {
    console.error('Error fetching user document:', error);
    throw error;
  }
};

/**
 * Create user document in Firestore
 * Role is determined by the client app type
 */
export const createUserDocument = async (
  uid: string,
  email: string,
  role: UserRole
): Promise<UserDocument> => {
  try {
    const userData: UserDocument = {
      uid,
      email,
      role,
      status: 'active',
      createdAt: db.FieldValue.serverTimestamp() as FirebaseFirestore.Timestamp,
    };

    await db.collection('users').doc(uid).set(userData);

    console.log(`✅ User document created: ${uid} (${role})`);

    // Return the data with current timestamp since serverTimestamp resolves later
    return {
      ...userData,
      createdAt: db.Timestamp.now() as FirebaseFirestore.Timestamp,
    };
  } catch (error) {
    console.error('Error creating user document:', error);
    throw error;
  }
};

/**
 * Get or create user document
 * Auto-creates if doesn't exist
 */
export const getOrCreateUser = async (
  uid: string,
  email: string,
  roleFromClient?: UserRole
): Promise<UserDocument> => {
  try {
    // Try to get existing user
    let user = await getUserDocument(uid);

    if (user) {
      return user;
    }

    // User doesn't exist, create new one
    // Role is determined by client app (passed in header)
    const role = roleFromClient || 'worker'; // Default to worker if not specified
    
    user = await createUserDocument(uid, email, role);
    return user;
  } catch (error) {
    console.error('Error in getOrCreateUser:', error);
    throw error;
  }
};

/**
 * Update user status (for admin operations)
 */
export const updateUserStatus = async (
  uid: string,
  status: 'active' | 'blocked'
): Promise<void> => {
  try {
    await db.collection('users').doc(uid).update({
      status,
      updatedAt: db.FieldValue.serverTimestamp(),
    });

    console.log(`✅ User status updated: ${uid} → ${status}`);
  } catch (error) {
    console.error('Error updating user status:', error);
    throw error;
  }
};
