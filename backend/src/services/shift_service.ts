import {
  collection,
  doc,
  addDoc,
  updateDoc,
  getDoc,
  getDocs,
  query,
  where,
  orderBy,
  Timestamp,
  writeBatch,
  runTransaction,
  FirebaseFirestore,
} from 'firebase/firestore';
import { db } from '../config/firebase';

/**
 * PHASE 2: Post Shift
 * Restaurant creates a new job shift
 */
export const postShift = async (
  restaurantId: string,
  restaurantName: string,
  shiftData: {
    role: string;
    date: string; // YYYY-MM-DD
    startTime: string; // HH:MM
    endTime: string; // HH:MM
    payRate: number;
    positionsAvailable: number;
  }
) => {
  try {
    // Verify restaurant is approved
    const restaurantRef = doc(db, 'restaurants', restaurantId);
    const restaurantSnap = await getDoc(restaurantRef);

    if (!restaurantSnap.exists() || !restaurantSnap.data().approved) {
      throw new Error('Restaurant is not approved to post shifts');
    }

    // Calculate shiftStartTime (combine date + startTime into timestamp)
    const [year, month, day] = shiftData.date.split('-').map(Number);
    const [hour, minute] = shiftData.startTime.split(':').map(Number);
    const shiftDateTime = new Date(year, month - 1, day, hour, minute);
    const shiftStartTime = Timestamp.fromDate(shiftDateTime);

    // Create shift document
    const shiftRef = await addDoc(collection(db, 'shifts'), {
      restaurantId,
      restaurantName,
      role: shiftData.role,
      date: shiftData.date,
      startTime: shiftData.startTime,
      endTime: shiftData.endTime,
      payRate: shiftData.payRate,
      positionsAvailable: shiftData.positionsAvailable,
      positionsFilled: 0,
      status: 'open', // "open" or "full"
      shiftStartTime, // For sorting
      createdAt: Timestamp.now(),
    });

    return {
      success: true,
      shiftId: shiftRef.id,
      message: 'Shift posted successfully',
    };
  } catch (error: any) {
    console.error('Error posting shift:', error);
    throw new Error(error.message || 'Failed to post shift');
  }
};

/**
 * PHASE 3: Browse Open Shifts
 * Workers query all available shifts sorted by date
 */
export const getOpenShifts = async () => {
  try {
    const shiftsRef = collection(db, 'shifts');
    const q = query(
      shiftsRef,
      where('status', '==', 'open'),
      orderBy('shiftStartTime', 'asc')
    );

    const querySnapshot = await getDocs(q);
    const shifts: any[] = [];

    querySnapshot.forEach((doc) => {
      shifts.push({
        id: doc.id,
        ...doc.data(),
      });
    });

    return shifts;
  } catch (error: any) {
    console.error('Error fetching open shifts:', error);
    throw new Error(error.message || 'Failed to fetch shifts');
  }
};

/**
 * Stream open shifts for realtime updates
 * Use with snapshot listeners in Flutter
 */
export const streamOpenShifts = (callback: (shifts: any[]) => void, errorCallback: (error: Error) => void) => {
  try {
    const shiftsRef = collection(db, 'shifts');
    const q = query(
      shiftsRef,
      where('status', '==', 'open'),
      orderBy('shiftStartTime', 'asc')
    );

    return getDocs(q).then((snapshot) => {
      const shifts: any[] = [];
      snapshot.forEach((doc) => {
        shifts.push({
          id: doc.id,
          ...doc.data(),
        });
      });
      callback(shifts);
    }).catch(errorCallback);
  } catch (error: any) {
    errorCallback(error);
  }
};

/**
 * PHASE 4: Worker Apply to Shift
 * Check if already applied, then create application
 */
export const applyToShift = async (
  shiftId: string,
  workerId: string,
  workerName: string,
  restaurantId: string
) => {
  try {
    // Check if already applied
    const applicationsRef = collection(db, 'applications');
    const existingQ = query(
      applicationsRef,
      where('shiftId', '==', shiftId),
      where('workerId', '==', workerId)
    );

    const existingSnap = await getDocs(existingQ);

    if (!existingSnap.empty) {
      return {
        success: false,
        message: 'You have already applied to this shift',
      };
    }

    // Create application
    const appRef = await addDoc(applicationsRef, {
      shiftId,
      restaurantId,
      workerId,
      workerName,
      status: 'applied', // "applied", "accepted", "rejected"
      appliedAt: Timestamp.now(),
    });

    return {
      success: true,
      applicationId: appRef.id,
      message: 'Application submitted successfully',
    };
  } catch (error: any) {
    console.error('Error applying to shift:', error);
    throw new Error(error.message || 'Failed to apply to shift');
  }
};

/**
 * PHASE 5: Get Applications for Restaurant
 * Restaurant views all applications for their shifts
 */
export const getRestaurantApplications = async (restaurantId: string) => {
  try {
    const applicationsRef = collection(db, 'applications');
    const q = query(
      applicationsRef,
      where('restaurantId', '==', restaurantId)
    );

    const querySnapshot = await getDocs(q);
    const applications: any[] = [];

    querySnapshot.forEach((doc) => {
      applications.push({
        id: doc.id,
        ...doc.data(),
      });
    });

    return applications;
  } catch (error: any) {
    console.error('Error fetching applications:', error);
    throw new Error(error.message || 'Failed to fetch applications');
  }
};

/**
 * Stream applications for realtime updates
 */
export const streamRestaurantApplications = (
  restaurantId: string,
  callback: (applications: any[]) => void,
  errorCallback: (error: Error) => void
) => {
  try {
    const applicationsRef = collection(db, 'applications');
    const q = query(
      applicationsRef,
      where('restaurantId', '==', restaurantId)
    );

    return getDocs(q).then((snapshot) => {
      const applications: any[] = [];
      snapshot.forEach((doc) => {
        applications.push({
          id: doc.id,
          ...doc.data(),
        });
      });
      callback(applications);
    }).catch(errorCallback);
  } catch (error: any) {
    errorCallback(error);
  }
};

/**
 * Get applications for a specific shift
 */
export const getShiftApplications = async (shiftId: string) => {
  try {
    const applicationsRef = collection(db, 'applications');
    const q = query(
      applicationsRef,
      where('shiftId', '==', shiftId)
    );

    const querySnapshot = await getDocs(q);
    const applications: any[] = [];

    querySnapshot.forEach((doc) => {
      applications.push({
        id: doc.id,
        ...doc.data(),
      });
    });

    return applications;
  } catch (error: any) {
    console.error('Error fetching shift applications:', error);
    throw new Error(error.message || 'Failed to fetch applications');
  }
};

/**
 * Get worker's applications
 */
export const getWorkerApplications = async (workerId: string) => {
  try {
    const applicationsRef = collection(db, 'applications');
    const q = query(
      applicationsRef,
      where('workerId', '==', workerId)
    );

    const querySnapshot = await getDocs(q);
    const applications: any[] = [];

    querySnapshot.forEach((doc) => {
      applications.push({
        id: doc.id,
        ...doc.data(),
      });
    });

    return applications;
  } catch (error: any) {
    console.error('Error fetching worker applications:', error);
    throw new Error(error.message || 'Failed to fetch applications');
  }
};

/**
 * PHASE 6: Accept Application
 * Restaurant accepts a worker - uses transaction for safety
 * Updates application status and increments positionsFilled
 */
export const acceptApplication = async (applicationId: string) => {
  try {
    return await runTransaction(db, async (transaction) => {
      // Get application
      const appRef = doc(db, 'applications', applicationId);
      const appSnap = await transaction.get(appRef);

      if (!appSnap.exists()) {
        throw new Error('Application not found');
      }

      const appData = appSnap.data();
      const shiftId = appData.shiftId;

      // Get shift
      const shiftRef = doc(db, 'shifts', shiftId);
      const shiftSnap = await transaction.get(shiftRef);

      if (!shiftSnap.exists()) {
        throw new Error('Shift not found');
      }

      const shiftData = shiftSnap.data();

      // Check if shift is already full
      if (shiftData.status === 'full') {
        throw new Error('Shift is already full');
      }

      // Check if position already filled by this worker
      if (appData.status === 'accepted') {
        throw new Error('Worker is already accepted for this shift');
      }

      // Calculate new positionsFilled
      const newPositionsFilled = shiftData.positionsFilled + 1;
      const isNowFull = newPositionsFilled >= shiftData.positionsAvailable;

      // Update application
      transaction.update(appRef, {
        status: 'accepted',
      });

      // Update shift
      const shiftUpdate: any = {
        positionsFilled: newPositionsFilled,
      };

      if (isNowFull) {
        shiftUpdate.status = 'full';
      }

      transaction.update(shiftRef, shiftUpdate);

      return {
        success: true,
        message: 'Worker accepted successfully',
        shiftNowFull: isNowFull,
      };
    });
  } catch (error: any) {
    console.error('Error accepting application:', error);
    throw new Error(error.message || 'Failed to accept application');
  }
};

/**
 * PHASE 7: Reject Application
 * Restaurant rejects a worker
 */
export const rejectApplication = async (applicationId: string) => {
  try {
    const appRef = doc(db, 'applications', applicationId);
    await updateDoc(appRef, {
      status: 'rejected',
    });

    return {
      success: true,
      message: 'Application rejected',
    };
  } catch (error: any) {
    console.error('Error rejecting application:', error);
    throw new Error(error.message || 'Failed to reject application');
  }
};

/**
 * Get shift details by ID
 */
export const getShiftDetails = async (shiftId: string) => {
  try {
    const shiftRef = doc(db, 'shifts', shiftId);
    const shiftSnap = await getDoc(shiftRef);

    if (!shiftSnap.exists()) {
      throw new Error('Shift not found');
    }

    return {
      id: shiftSnap.id,
      ...shiftSnap.data(),
    };
  } catch (error: any) {
    console.error('Error fetching shift details:', error);
    throw new Error(error.message || 'Failed to fetch shift details');
  }
};

/**
 * Get restaurant's posted shifts
 */
export const getRestaurantShifts = async (restaurantId: string) => {
  try {
    const shiftsRef = collection(db, 'shifts');
    const q = query(
      shiftsRef,
      where('restaurantId', '==', restaurantId),
      orderBy('shiftStartTime', 'desc')
    );

    const querySnapshot = await getDocs(q);
    const shifts: any[] = [];

    querySnapshot.forEach((doc) => {
      shifts.push({
        id: doc.id,
        ...doc.data(),
      });
    });

    return shifts;
  } catch (error: any) {
    console.error('Error fetching restaurant shifts:', error);
    throw new Error(error.message || 'Failed to fetch shifts');
  }
};

/**
 * Stream restaurant's shifts for realtime updates
 */
export const streamRestaurantShifts = (
  restaurantId: string,
  callback: (shifts: any[]) => void,
  errorCallback: (error: Error) => void
) => {
  try {
    const shiftsRef = collection(db, 'shifts');
    const q = query(
      shiftsRef,
      where('restaurantId', '==', restaurantId)
    );

    return getDocs(q).then((snapshot) => {
      const shifts: any[] = [];
      snapshot.forEach((doc) => {
        shifts.push({
          id: doc.id,
          ...doc.data(),
        });
      });
      callback(shifts);
    }).catch(errorCallback);
  } catch (error: any) {
    errorCallback(error);
  }
};
