import { db } from './firebase';
import {
  collection,
  query,
  where,
  getDocs,
  doc,
  getDoc,
  updateDoc,
  orderBy,
  limit
} from 'firebase/firestore';

export const trainingService = {
  /**
   * Get pending training submissions
   */
  async getPendingTraining(pageSize = 50) {
    try {
      const q = query(
        collection(db, 'training_submissions'),
        where('status', '==', 'pending'),
        orderBy('submittedAt', 'asc'),
        limit(pageSize)
      );
      const snapshot = await getDocs(q);
      return snapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }));
    } catch (error) {
      throw new Error(error.message || 'Failed to fetch training submissions');
    }
  },

  /**
   * Get training submission by ID
   */
  async getTrainingById(trainingId) {
    try {
      const docSnapshot = await getDoc(doc(db, 'training_submissions', trainingId));
      if (!docSnapshot.exists()) throw new Error('Training submission not found');
      return { id: docSnapshot.id, ...docSnapshot.data() };
    } catch (error) {
      throw new Error(error.message || 'Failed to fetch training');
    }
  },

  /**
   * Approve training
   */
  async approveTraining(trainingId, workerId) {
    try {
      await updateDoc(doc(db, 'training_submissions', trainingId), {
        status: 'approved',
        approvedAt: new Date(),
        approvedBy: 'admin'
      });
      
      // Update worker training status
      await updateDoc(doc(db, 'workers', workerId), {
        trainingCompleted: true,
        trainingCompletedAt: new Date()
      });
    } catch (error) {
      throw new Error(error.message || 'Failed to approve training');
    }
  },

  /**
   * Reject training with reason
   */
  async rejectTraining(trainingId, workerId, reason) {
    try {
      await updateDoc(doc(db, 'training_submissions', trainingId), {
        status: 'rejected',
        rejectedAt: new Date(),
        rejectionReason: reason,
        rejectedBy: 'admin'
      });
      
      await updateDoc(doc(db, 'workers', workerId), {
        trainingRejectionReason: reason
      });
    } catch (error) {
      throw new Error(error.message || 'Failed to reject training');
    }
  },

  /**
   * Get training stats
   */
  async getTrainingStats() {
    try {
      const pending = await getDocs(
        query(collection(db, 'training_submissions'), where('status', '==', 'pending'))
      );
      const approved = await getDocs(
        query(collection(db, 'training_submissions'), where('status', '==', 'approved'))
      );
      
      return {
        pending: pending.size,
        approved: approved.size
      };
    } catch (error) {
      throw new Error(error.message || 'Failed to fetch training stats');
    }
  }
};
