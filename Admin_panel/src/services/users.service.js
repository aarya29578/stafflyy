// Users service - all data from Firebase Firestore
import { db } from './firebase';
import { 
  collection, 
  getDocs, 
  query, 
  where, 
  updateDoc, 
  doc, 
  serverTimestamp, 
  getDoc,
  setDoc,
  deleteDoc,
  deleteField,
  onSnapshot
} from 'firebase/firestore';

export const usersService = {
  async getAllWorkers(pageSize = 50) {
    try {
      const workersRef = collection(db, 'workers');
      const snapshot = await getDocs(workersRef);
      
      const workers = snapshot.docs.map(doc => ({
        id: doc.id,
        ...doc.data()
      }));
      
      console.log('✅ Fetched workers from Firestore:', workers);
      return workers;
    } catch (error) {
      console.error('❌ Error fetching workers:', error);
      return [];
    }
  },

  async getWorkerById(workerId) {
    try {
      const workerRef = doc(db, 'workers', workerId);
      const snapshot = await getDoc(workerRef);
      
      if (!snapshot.exists()) {
        console.warn('⚠️ Worker not found:', workerId);
        return null;
      }
      
      return { id: snapshot.id, ...snapshot.data() };
    } catch (error) {
      console.error('❌ Error fetching worker:', error);
      return null;
    }
  },

  async updateWorkerStatus(workerId, status) {
    try {
      const workerRef = doc(db, 'workers', workerId);
      await updateDoc(workerRef, { status });
      console.log('✅ Worker status updated:', workerId, status);
      return true;
    } catch (error) {
      console.error('❌ Error updating worker status:', error);
      throw error;
    }
  },

  async getAllRestaurants(pageSize = 50) {
    try {
      console.log('🔵 [GET APPROVED] Starting getAllRestaurants...');
      const restaurantsRef = collection(db, 'restaurants');
      
      console.log('🔵 [GET APPROVED] Creating query: approved == true');
      const q = query(restaurantsRef, where('approved', '==', true));
      
      console.log('🔵 [GET APPROVED] Executing query with getDocs...');
      const snapshot = await getDocs(q);
      console.log(`✅ [GET APPROVED] Query executed. Found ${snapshot.docs.length} approved restaurants`);
      
      const restaurants = snapshot.docs.map((doc, idx) => {
        const data = doc.data();
        console.log(`✅ [GET APPROVED] Processing doc ${idx}:`, {
          id: doc.id,
          restaurantName: data.restaurantName,
          email: data.email,
          approved: data.approved
        });
        
        return {
          id: doc.id,
          ...data,
          name: data.restaurantName || 'N/A',
          email: data.email || '',
          city: data.city || '',
          createdAt: data.createdAt?.toDate() || new Date(),
          isApproved: true,
          isBlocked: false
        };
      });
      
      console.log(`✅ [GET APPROVED] Returning ${restaurants.length} approved restaurants`);
      return restaurants;
    } catch (error) {
      console.error('❌ [GET APPROVED] Error fetching approved restaurants:', error);
      console.error('❌ [GET APPROVED] Error code:', error.code);
      console.error('❌ [GET APPROVED] Error message:', error.message);
      return [];
    }
  },

  subscribeToPendingRestaurantRequests(onSuccess, onError) {
    try {
      const q = query(collection(db, 'restaurants'), where('approved', '==', false));
      return onSnapshot(q, (snapshot) => {
        const pending = snapshot.docs
          .filter(doc => {
            const r = doc.data().rejectionReason;
            return r === undefined || r === null || r === '';
          })
          .map(doc => {
            const data = doc.data();
            return {
              id: doc.id,
              ...data,
              name: data.restaurantName || 'N/A',
              status: 'pending',
              createdAt: data.createdAt?.toDate() || new Date(),
            };
          });
        onSuccess(pending);
      }, (error) => {
        console.error('❌ Error subscribing to pending restaurants:', error);
        if (onError) onError(error);
      });
    } catch (error) {
      console.error('❌ Error setting up pending subscription:', error);
      if (onError) onError(error);
      return () => {};
    }
  },

  subscribeToRestaurantsByStatus(isApproved, onSuccess, onError) {
    try {
      const restaurantsRef = collection(db, 'restaurants');
      const q = query(restaurantsRef, where('approved', '==', isApproved));
      
      const unsubscribe = onSnapshot(q, (snapshot) => {
        const restaurants = snapshot.docs.map(doc => {
          const data = doc.data();
          return {
            id: doc.id,
            ...data,
            name: data.restaurantName || 'N/A',
            email: data.email || '',
            city: data.city || '',
            createdAt: data.createdAt?.toDate() || new Date(),
            isApproved: data.approved === true,
          };
        });
        onSuccess(restaurants);
      }, (error) => {
        console.error('❌ Error subscribing to restaurants:', error);
        onError(error);
      });
      
      return unsubscribe;
    } catch (error) {
      console.error('❌ Error setting up subscription:', error);
      onError(error);
      return () => {};
    }
  },

  async getRestaurantById(restaurantId) {
    return { id: restaurantId, name: 'Sample Restaurant', isApproved: true, isBlocked: false };
  },

  // Get pending restaurant requests from Firestore (excluding rejected ones)
  async getPendingRestaurantRequests() {
    try {
      console.log('🔵 [GET PENDING] Starting getPendingRestaurantRequests...');
      const restaurantsRef = collection(db, 'restaurants');
      
      console.log('🔵 [GET PENDING] Creating query: approved == false');
      const q = query(restaurantsRef, where('approved', '==', false));
      
      console.log('🔵 [GET PENDING] Executing query with getDocs...');
      const snapshot = await getDocs(q);
      
      console.log(`✅ [GET PENDING] Query executed. Returned ${snapshot.docs.length} documents`);
      
      if (snapshot.docs.length === 0) {
        console.log('⚠️  [GET PENDING] No documents found with approved==false');
      }
      
      const pendingRequests = snapshot.docs
        .filter((doc) => {
          // Exclude restaurants that have been rejected (have rejectionReason)
          const hasRejectionReason = doc.data().rejectionReason !== undefined && doc.data().rejectionReason !== null;
          if (hasRejectionReason) {
            console.log(`🔴 [GET PENDING] Filtering OUT rejected restaurant: ${doc.id} (has rejectionReason)`);
          }
          return !hasRejectionReason;
        })
        .map((doc, idx) => {
          const data = doc.data();
          console.log(`✅ [GET PENDING] Processing doc ${idx}:`, {
            id: doc.id,
            restaurantName: data.restaurantName,
            email: data.email,
            approved: data.approved
          });
          
          return {
            id: doc.id,
            ...data,
            name: data.restaurantName || 'N/A',
            email: data.email || '',
            phone: data.phone || '',
            city: data.city || '',
            address: data.address || '',
            createdAt: data.createdAt?.toDate() || new Date(),
            status: 'pending'
          };
        });
      
      console.log(`✅ [GET PENDING] Returning ${pendingRequests.length} pending requests (after filtering rejected)`);
      return pendingRequests;
    } catch (error) {
      console.error('❌ [GET PENDING] Error fetching pending restaurant requests:', error);
      console.error('❌ [GET PENDING] Error code:', error.code);
      console.error('❌ [GET PENDING] Error message:', error.message);
      console.error('❌ [GET PENDING] Full error:', error);
      return [];
    }
  },

  // Get rejected restaurant requests from Firestore
  async getRejectedRestaurantRequests() {
    try {
      console.log('🔵 [GET REJECTED] Starting getRejectedRestaurantRequests...');
      const restaurantsRef = collection(db, 'restaurants');
      
      // Query for documents where approved==false (all pending/rejected)
      console.log('🔵 [GET REJECTED] Creating query: approved == false');
      const q = query(restaurantsRef, where('approved', '==', false));
      
      console.log('🔵 [GET REJECTED] Executing query with getDocs...');
      const snapshot = await getDocs(q);
      
      console.log(`✅ [GET REJECTED] Query executed. Returned ${snapshot.docs.length} documents`);
      
      // Filter for only those with rejectionReason in the app layer
      const rejectedRequests = snapshot.docs
        .filter(doc => {
          const data = doc.data();
          return data.rejectionReason && data.rejectionReason.trim() !== '';
        })
        .map((doc, idx) => {
          const data = doc.data();
          console.log(`✅ [GET REJECTED] Processing doc ${idx}:`, {
            id: doc.id,
            restaurantName: data.restaurantName,
            email: data.email,
            rejectionReason: data.rejectionReason,
            rejectedAt: data.rejectedAt
          });
          
          return {
            id: doc.id,
            ...data,
            name: data.restaurantName || 'N/A',
            email: data.email || '',
            phone: data.phone || '',
            city: data.city || '',
            address: data.address || '',
            createdAt: data.createdAt?.toDate() || new Date(),
            status: 'rejected'
          };
        });
      
      console.log(`✅ [GET REJECTED] Returning ${rejectedRequests.length} rejected requests`);
      return rejectedRequests;
    } catch (error) {
      console.error('❌ [GET REJECTED] Error fetching rejected restaurant requests:', error);
      console.error('❌ [GET REJECTED] Error code:', error.code);
      console.error('❌ [GET REJECTED] Error message:', error.message);
      return [];
    }
  },

  // Approve a restaurant request
  async approveRestaurantRequest(restaurantId) {
    try {
      console.log(`🟢 [APPROVE] ═══════════════════════════════════`);
      console.log(`🟢 [APPROVE] Starting approval for restaurant: ${restaurantId}`);
      
      const restaurantRef = doc(db, 'restaurants', restaurantId);
      console.log(`🟢 [APPROVE] Created document reference`);
      console.log(`🟢 [APPROVE] Collection: restaurants`);
      console.log(`🟢 [APPROVE] Document ID: ${restaurantId}`);
      
      const updateData = {
        approved: true,
        approvedAt: serverTimestamp()
      };
      console.log(`🟢 [APPROVE] Update payload:`, JSON.stringify(updateData, null, 2));
      
      console.log(`🟢 [APPROVE] Attempting updateDoc()...`);
      await updateDoc(restaurantRef, updateData);
      console.log(`✅ [APPROVE] updateDoc() SUCCESS - write completed without error`);
      
      // Verify the update immediately
      console.log(`🟢 [APPROVE] Reading document to verify update...`);
      const verifySnapshot = await getDoc(restaurantRef);
      
      if (verifySnapshot.exists()) {
        const data = verifySnapshot.data();
        console.log(`✅ [APPROVE] Document exists after update`);
        console.log(`✅ [APPROVE] Current approved value: ${data.approved}`);
        console.log(`✅ [APPROVE] Full document:`, data);
        
        if (data.approved === true) {
          console.log(`✅ [APPROVE] ═══ VERIFICATION PASSED ═══`);
          console.log(`✅ [APPROVE] Restaurant successfully approved!`);
        } else {
          console.warn(`⚠️  [APPROVE] Approved field is not true: ${data.approved}`);
        }
      } else {
        console.error(`❌ [APPROVE] Document does not exist after update!`);
      }
      
      console.log(`✅ [APPROVE] ═══════════════════════════════════\n`);
      return true;
    } catch (error) {
      console.error(`❌ [APPROVE] ═══════════════════════════════════`);
      console.error(`❌ [APPROVE] UPDATE FAILED`);
      console.error(`❌ [APPROVE] Error type: ${error.constructor.name}`);
      console.error(`❌ [APPROVE] Error code: ${error.code}`);
      console.error(`❌ [APPROVE] Error message: ${error.message}`);
      console.error(`❌ [APPROVE] Full error:`, error);
      console.error(`❌ [APPROVE] ═══════════════════════════════════\n`);
      throw error;
    }
  },

  // Reject a restaurant request
  async rejectRestaurantRequest(restaurantId, reason = '') {
    try {
      console.log(`🔴 [REJECT] Starting rejection for restaurant: ${restaurantId}, Reason: "${reason}"`);
      
      const restaurantRef = doc(db, 'restaurants', restaurantId);
      console.log(`🔴 [REJECT] Created document reference for: ${restaurantId}`);
      
      const updateData = {
        approved: false,
        rejectionReason: reason,
        rejectedAt: serverTimestamp()
      };
      console.log(`🔴 [REJECT] Update data:`, updateData);
      
      console.log(`🔴 [REJECT] Calling updateDoc...`);
      await updateDoc(restaurantRef, updateData);
      console.log(`✅ [REJECT] updateDoc() completed without error`);
      
      // Verify the update by reading the document immediately
      console.log(`🔴 [REJECT] Verifying update...`);
      const updatedSnapshot = await getDoc(restaurantRef);
      if (updatedSnapshot.exists()) {
        const updatedData = updatedSnapshot.data();
        console.log(`✅ [REJECT] Verification complete! Document now contains:`, {
          approved: updatedData.approved,
          rejectionReason: updatedData.rejectionReason,
          rejectedAt: updatedData.rejectedAt,
          restaurantName: updatedData.restaurantName
        });
      } else {
        console.error(`❌ [REJECT] Document not found after update!`);
      }
      
      return true;
    } catch (error) {
      console.error('❌ [REJECT] Error rejecting restaurant:', error);
      console.error('❌ [REJECT] Error code:', error.code);
      console.error('❌ [REJECT] Error message:', error.message);
      console.error('❌ [REJECT] Full error object:', error);
      throw error;
    }
  },

  async updateRestaurantStatus(restaurantId, updates) {
    try {
      const restaurantRef = doc(db, 'restaurants', restaurantId);
      await updateDoc(restaurantRef, updates);
      console.log('✅ Restaurant status updated:', restaurantId);
      return true;
    } catch (error) {
      console.error('❌ Error updating restaurant status:', error);
      throw error;
    }
  },

  async blockRestaurant(restaurantId) {
    try {
      const restaurantRef = doc(db, 'restaurants', restaurantId);
      await updateDoc(restaurantRef, { 
        blocked: true,
        blockedAt: serverTimestamp()
      });
      console.log('✅ Restaurant blocked:', restaurantId);
      return true;
    } catch (error) {
      console.error('❌ Error blocking restaurant:', error);
      throw error;
    }
  },

  async unblockRestaurant(restaurantId) {
    try {
      const restaurantRef = doc(db, 'restaurants', restaurantId);
      await updateDoc(restaurantRef, { 
        blocked: false,
        unblockedAt: serverTimestamp()
      });
      console.log('✅ Restaurant unblocked:', restaurantId);
      return true;
    } catch (error) {
      console.error('❌ Error unblocking restaurant:', error);
      throw error;
    }
  },

  // Delete a restaurant completely
  async deleteRestaurant(restaurantId) {
    try {
      console.log(`🗑️  [DELETE] Starting deletion for restaurant: ${restaurantId}`);
      const restaurantRef = doc(db, 'restaurants', restaurantId);
      await deleteDoc(restaurantRef);
      console.log(`✅ [DELETE] Restaurant deleted successfully: ${restaurantId}`);
      return true;
    } catch (error) {
      console.error('❌ [DELETE] Error deleting restaurant:', error);
      throw error;
    }
  },

  // Move approved restaurant back to pending for re-review
  async moveRestaurantToPending(restaurantId) {
    try {
      console.log(`📋 [MOVE TO PENDING] Moving restaurant to pending: ${restaurantId}`);
      const restaurantRef = doc(db, 'restaurants', restaurantId);
      
      await updateDoc(restaurantRef, {
        approved: false,
        approvedAt: deleteField(),
        rejectionReason: deleteField(),
        rejectedAt: deleteField()
      });
      
      console.log(`✅ [MOVE TO PENDING] Restaurant moved to pending: ${restaurantId}`);
      return true;
    } catch (error) {
      console.error('❌ [MOVE TO PENDING] Error moving restaurant to pending:', error);
      throw error;
    }
  },

  async createRestaurant(restaurantData) {
    try {
      const restaurantsRef = collection(db, 'restaurants');
      const docRef = doc(restaurantsRef);
      await setDoc(docRef, {
        ...restaurantData,
        approved: false,
        createdAt: serverTimestamp()
      });
      console.log('✅ Restaurant created:', docRef.id);
      return docRef.id;
    } catch (error) {
      console.error('❌ Error creating restaurant:', error);
      throw error;
    }
  },

  async getWorkerStats() {
    try {
      const workersRef = collection(db, 'workers');
      const snapshot = await getDocs(workersRef);
      
      const workers = snapshot.docs.map(doc => doc.data());
      const active = workers.filter(w => w.status === 'active').length;
      const blocked = workers.filter(w => w.status === 'blocked').length;
      
      return { 
        total: snapshot.docs.length, 
        active, 
        blocked 
      };
    } catch (error) {
      console.error('❌ Error fetching worker stats:', error);
      return { total: 0, active: 0, blocked: 0 };
    }
  },

  // Diagnostic function to test Firestore connection
  async testFirestoreConnection() {
    try {
      console.log('🔍 [SERVICE] Testing Firestore connection...');
      const restaurantsRef = collection(db, 'restaurants');
      
      console.log('🔍 [SERVICE] Fetching ALL restaurants (no filter)...');
      const allSnapshot = await getDocs(restaurantsRef);
      console.log(`✅ [SERVICE] Got ${allSnapshot.docs.length} total restaurants from collection`);
      
      // List all restaurants
      const allRestaurants = allSnapshot.docs.map(doc => ({
        id: doc.id,
        data: doc.data()
      }));
      
      console.log('📋 [SERVICE] All restaurants:', allRestaurants);
      
      // Now test the pending query
      console.log('🔍 [SERVICE] Querying PENDING restaurants (approved == false)...');
      const pendingQuery = query(restaurantsRef, where('approved', '==', false));
      const pendingSnapshot = await getDocs(pendingQuery);
      console.log(`✅ [SERVICE] Query returned ${pendingSnapshot.docs.length} pending restaurants`);
      
      const pending = pendingSnapshot.docs.map(doc => ({
        id: doc.id,
        data: doc.data()
      }));
      console.log('📋 [SERVICE] Pending restaurants:', pending);
      
      // Query approved
      console.log('🔍 [SERVICE] Querying APPROVED restaurants (approved == true)...');
      const approvedQuery = query(restaurantsRef, where('approved', '==', true));
      const approvedSnapshot = await getDocs(approvedQuery);
      console.log(`✅ [SERVICE] Query returned ${approvedSnapshot.docs.length} approved restaurants`);
      
      const approved = approvedSnapshot.docs.map(doc => ({
        id: doc.id,
        data: doc.data()
      }));
      
      // Count no status
      const noStatus = allRestaurants.filter(r => r.data.approved === undefined);
      
      console.log(`📊 [SERVICE] Final Stats - Total: ${allRestaurants.length}, Pending: ${pending.length}, Approved: ${approved.length}, No Status: ${noStatus.length}`);
      
      return {
        connected: true,
        totalCount: allRestaurants.length,
        pendingCount: pending.length,
        approvedCount: approved.length,
        noStatusCount: noStatus.length,
        restaurants: allRestaurants
      };
    } catch (error) {
      console.error('❌ [SERVICE] Firestore connection failed:', error);
      console.error('❌ [SERVICE] Error code:', error.code);
      console.error('❌ [SERVICE] Error message:', error.message);
      return {
        connected: false,
        error: error.message,
        errorCode: error.code,
        message: `Failed to connect to Firestore: ${error.message}`
      };
    }
  },

  // Advanced diagnostics for security rules
  async diagnosticsSecurityRules() {
    try {
      console.log('🔍 Running security rules diagnostics...');
      
      // Test 1: Can we read the collection?
      try {
        const restaurantsRef = collection(db, 'restaurants');
        const readSnapshot = await getDocs(restaurantsRef);
        console.log('✅ READ permission: OK (can read restaurants collection)');
      } catch (readError) {
        console.error('❌ READ permission: DENIED -', readError.message);
      }
      
      // Test 2: Check specific pending documents
      try {
        const restaurantsRef = collection(db, 'restaurants');
        const pendingQuery = query(restaurantsRef, where('approved', '==', false));
        const pendingSnapshot = await getDocs(pendingQuery);
        console.log(`✅ Query pending (approved=false): OK - Found ${pendingSnapshot.docs.length} documents`);
      } catch (queryError) {
        console.error('❌ Query pending: FAILED -', queryError.message);
      }
      
      // Test 3: Check approved documents
      try {
        const restaurantsRef = collection(db, 'restaurants');
        const approvedQuery = query(restaurantsRef, where('approved', '==', true));
        const approvedSnapshot = await getDocs(approvedQuery);
        console.log(`✅ Query approved (approved=true): OK - Found ${approvedSnapshot.docs.length} documents`);
      } catch (queryError) {
        console.error('❌ Query approved: FAILED -', queryError.message);
      }
      
      return {
        diagnosticsRun: true,
        message: 'Check console logs for detailed results'
      };
    } catch (error) {
      console.error('❌ Diagnostics error:', error);
      return {
        diagnosticsRun: false,
        error: error.message
      };
    }
  }
};
