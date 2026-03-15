import { db } from './firebase';
import {
  collection,
  query,
  where,
  getDocs,
  doc,
  getDoc,
  orderBy,
  limit
} from 'firebase/firestore';

export const paymentsService = {
  /**
   * Get all payouts
   */
  async getAllPayouts(pageSize = 50) {
    try {
      const q = query(
        collection(db, 'payouts'),
        orderBy('createdAt', 'desc'),
        limit(pageSize)
      );
      const snapshot = await getDocs(q);
      return snapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }));
    } catch (error) {
      throw new Error(error.message || 'Failed to fetch payouts');
    }
  },

  /**
   * Get pending payouts
   */
  async getPendingPayouts() {
    try {
      const snapshot = await getDocs(
        query(collection(db, 'payouts'), where('status', '==', 'pending'))
      );
      return snapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }));
    } catch (error) {
      throw new Error(error.message || 'Failed to fetch pending payouts');
    }
  },

  /**
   * Get completed payouts
   */
  async getCompletedPayouts() {
    try {
      const snapshot = await getDocs(
        query(collection(db, 'payouts'), where('status', '==', 'completed'))
      );
      return snapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }));
    } catch (error) {
      throw new Error(error.message || 'Failed to fetch completed payouts');
    }
  },

  /**
   * Get worker earnings
   */
  async getWorkerEarnings(workerId) {
    try {
      const snapshot = await getDocs(
        query(collection(db, 'payouts'), where('workerId', '==', workerId))
      );
      let totalEarnings = 0;
      snapshot.docs.forEach(doc => {
        totalEarnings += doc.data().amount || 0;
      });
      return totalEarnings;
    } catch (error) {
      throw new Error(error.message || 'Failed to fetch earnings');
    }
  },

  /**
   * Get payment statistics
   */
  async getPaymentStats() {
    try {
      const pending = await getDocs(
        query(collection(db, 'payouts'), where('status', '==', 'pending'))
      );
      const completed = await getDocs(
        query(collection(db, 'payouts'), where('status', '==', 'completed'))
      );
      
      let totalCompleted = 0;
      completed.docs.forEach(doc => {
        totalCompleted += doc.data().amount || 0;
      });
      
      return {
        pendingPayouts: pending.size,
        completedPayouts: completed.size,
        totalPaidOut: totalCompleted
      };
    } catch (error) {
      throw new Error(error.message || 'Failed to fetch payment stats');
    }
  }
};
