/**
 * STAFFLY ADMIN - JOBS SERVICE (Production-Ready)
 * 
 * Real-time Firestore integration for shift monitoring.
 * Uses onSnapshot for live updates from "shifts" collection.
 * 
 * Required Firestore Composite Index:
 * - Collection: shifts
 * - Field 1: status (Ascending)
 * - Field 2: shiftStartTime (Descending)
 */

import {
  collection,
  query,
  where,
  orderBy,
  onSnapshot,
  getDocs
} from 'firebase/firestore';
import { db } from './firebase';

/**
 * Parse and map raw Firestore shift document
 */
const mapFirestoreShift = (doc) => {
  const data = doc.data();
  return {
    id: doc.id,
    role: data.title || data.role || 'Unknown Role',
    restaurantName: data.restaurantName || 'Unknown Restaurant',
    payRate: data.payRate || 0,
    shiftStartTime: data.shiftStartTime?.toDate?.() || new Date(data.shiftStartTime || 0),
    status: data.status || 'unknown',
    totalApplications: data.acceptedWorkers || 0,
    description: data.description || '',
    location: data.location || '',
    endTime: data.endTime?.toDate?.() || null,
    restaurantId: data.restaurantId || ''
  };
};

/**
 * Format error response with proper error detection
 */
const formatError = (error) => {
  const isIndexError = error.code === 'failed-precondition';
  
  if (isIndexError) {
    console.error('❌ Firestore composite index required');
    console.error('   Collection: shifts');
    console.error('   Field 1: status (Ascending)');
    console.error('   Field 2: shiftStartTime (Descending)');
  }

  return {
    code: error.code,
    message: error.message,
    isIndexError,
    userMessage: isIndexError
      ? 'Composite index required: shifts (status ASC, shiftStartTime DESC)'
      : error.message
  };
};

export const jobsService = {
  /**
   * Real-time listener for shifts filtered by status
   * Returns unsubscribe function
   * 
   * WORKAROUND: Removed orderBy temporarily until composite index is created
   * Sorting is done client-side (JavaScript) instead
   */
  subscribeToShiftsByStatus(status, onSuccess, onError) {
    try {
      // Query without orderBy - works without composite index
      // Sorting happens client-side in mapFirestoreShift callback
      const q = query(
        collection(db, 'shifts'),
        where('status', '==', status)
      );

      console.log(`[Firestore] Subscribing to status="${status}"`);

      return onSnapshot(
        q,
        (snapshot) => {
          let shifts = snapshot.docs.map(mapFirestoreShift);
          
          // Client-side sorting: newest shifts first
          shifts.sort((a, b) => b.shiftStartTime - a.shiftStartTime);
          
          console.log(`✅ [${status}] ${shifts.length} shifts loaded (real-time)`);
          onSuccess(shifts);
        },
        (error) => {
          console.error(`❌ [${status}] Error:`, error.code, error.message);
          
          // If this is composite index error, provide special handling
          if (error.code === 'failed-precondition') {
            console.error('📍 Firebase Console Link (click to create index):');
            const link = error.message.split('here: ')[1];
            if (link) {
              console.error(link);
            }
          }
          
          const formattedError = formatError(error);
          if (onError) onError(formattedError);
        }
      );
    } catch (error) {
      console.error(`❌ Exception subscribing to ${status}:`, error);
      if (onError) onError(formatError(error));
      return () => {};
    }
  },

  /**
   * Subscribe to OPEN shifts (status: "open")
   */
  subscribeToActiveShifts(onSuccess, onError) {
    return this.subscribeToShiftsByStatus('open', onSuccess, onError);
  },

  /**
   * Subscribe to COMPLETED shifts (status: "completed")
   */
  subscribeToCompletedShifts(onSuccess, onError) {
    return this.subscribeToShiftsByStatus('completed', onSuccess, onError);
  },

  /**
   * Subscribe to CANCELLED shifts (status: "cancelled")
   */
  subscribeToCancelledShifts(onSuccess, onError) {
    return this.subscribeToShiftsByStatus('cancelled', onSuccess, onError);
  }
};
