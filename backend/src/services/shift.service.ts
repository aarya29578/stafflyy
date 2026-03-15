import { db } from '../config/firebase';

export interface ShiftLocation {
  address: string;
  lat: number;
  lng: number;
}

export interface CreateShiftData {
  title: string;
  date: string;
  startTime: string;
  endTime: string;
  payPerHour: number;
  requiredWorkers: number;
  location: ShiftLocation;
}

export interface ShiftDocument extends CreateShiftData {
  id: string;
  restaurantId: string;
  status: 'open' | 'filled' | 'cancelled' | 'completed' | 'active';
  filledWorkers: number;
  createdAt: FirebaseFirestore.Timestamp;
  updatedAt?: FirebaseFirestore.Timestamp;
  startedAt?: FirebaseFirestore.Timestamp;
  activeWorkerId?: string;
  completedAt?: FirebaseFirestore.Timestamp;
}

export interface ShiftFilters {
  date?: string;
  city?: string;
  minPay?: number;
  maxPay?: number;
}

export interface ApplicationDocument {
  id: string;
  shiftId: string;
  workerId: string;
  restaurantId: string;
  status: 'pending' | 'accepted' | 'rejected' | 'active' | 'completed';
  appliedAt: FirebaseFirestore.Timestamp;
  respondedAt?: FirebaseFirestore.Timestamp;
  completedAt?: FirebaseFirestore.Timestamp;
}

export interface CompletedShiftDocument {
  shiftId: string;
  restaurantId: string;
  workerId: string;
  startedAt: FirebaseFirestore.Timestamp;
  completedAt: FirebaseFirestore.Timestamp;
  payPerHour: number;
  totalHours: number;
  totalPay: number;
  createdAt: FirebaseFirestore.Timestamp;
}

/**
 * Create a new shift
 */
export const createShift = async (
  restaurantId: string,
  shiftData: CreateShiftData
): Promise<ShiftDocument> => {
  try {
    const shiftRef = db.collection('shifts').doc();

    const shift: Omit<ShiftDocument, 'id'> = {
      ...shiftData,
      restaurantId,
      status: 'open',
      filledWorkers: 0,
      createdAt: db.FieldValue.serverTimestamp() as FirebaseFirestore.Timestamp,
    };

    await shiftRef.set(shift);

    console.log(`✅ Shift created: ${shiftRef.id} by restaurant ${restaurantId}`);

    return {
      id: shiftRef.id,
      ...shift,
      createdAt: db.Timestamp.now() as FirebaseFirestore.Timestamp,
    };
  } catch (error) {
    console.error('Error creating shift:', error);
    throw error;
  }
};

/**
 * Get shift by ID
 */
export const getShiftById = async (shiftId: string): Promise<ShiftDocument | null> => {
  try {
    const shiftDoc = await db.collection('shifts').doc(shiftId).get();

    if (!shiftDoc.exists) {
      return null;
    }

    return {
      id: shiftDoc.id,
      ...shiftDoc.data(),
    } as ShiftDocument;
  } catch (error) {
    console.error('Error fetching shift:', error);
    throw error;
  }
};

/**
 * Get all shifts for a restaurant
 */
export const getRestaurantShifts = async (restaurantId: string): Promise<ShiftDocument[]> => {
  try {
    const snapshot = await db
      .collection('shifts')
      .where('restaurantId', '==', restaurantId)
      .orderBy('createdAt', 'desc')
      .get();

    return snapshot.docs.map((doc) => ({
      id: doc.id,
      ...doc.data(),
    })) as ShiftDocument[];
  } catch (error) {
    console.error('Error fetching restaurant shifts:', error);
    throw error;
  }
};

/**
 * Get all open shifts
 */
export const getOpenShifts = async (): Promise<ShiftDocument[]> => {
  try {
    const snapshot = await db
      .collection('shifts')
      .where('status', '==', 'open')
      .orderBy('date', 'asc')
      .get();

    return snapshot.docs.map((doc) => ({
      id: doc.id,
      ...doc.data(),
    })) as ShiftDocument[];
  } catch (error) {
    console.error('Error fetching open shifts:', error);
    throw error;
  }
};

/**
 * Get available shifts for workers with filters
 */
export const getAvailableShifts = async (filters: ShiftFilters = {}): Promise<ShiftDocument[]> => {
  try {
    // Get today's date at midnight for comparison
    const today = new Date();
    today.setHours(0, 0, 0, 0);
    const todayString = today.toISOString().split('T')[0];

    // Build query - start with status and date filter
    let query = db
      .collection('shifts')
      .where('status', '==', 'open')
      .orderBy('date', 'asc');

    // Filter by specific date or from today onwards
    if (filters.date) {
      query = query.where('date', '==', filters.date);
    } else {
      query = query.where('date', '>=', todayString);
    }

    const snapshot = await query.get();

    // Map documents
    let shifts = snapshot.docs.map((doc) => ({
      id: doc.id,
      ...doc.data(),
    })) as ShiftDocument[];

    // Apply post-query filters (Firestore doesn't support all filter combinations in a single query)
    
    // Filter: filledWorkers < requiredWorkers
    shifts = shifts.filter((shift) => shift.filledWorkers < shift.requiredWorkers);

    // Filter by city (case-insensitive partial match in address)
    if (filters.city) {
      shifts = shifts.filter((shift) =>
        shift.location.address.toLowerCase().includes(filters.city!)
      );
    }

    // Filter by minPay
    if (filters.minPay !== undefined) {
      shifts = shifts.filter((shift) => shift.payPerHour >= filters.minPay!);
    }

    // Filter by maxPay
    if (filters.maxPay !== undefined) {
      shifts = shifts.filter((shift) => shift.payPerHour <= filters.maxPay!);
    }

    return shifts;
  } catch (error) {
    console.error('Error fetching available shifts:', error);
    throw error;
  }
};

/**
 * Update shift status
 */
export const updateShiftStatus = async (
  shiftId: string,
  status: 'open' | 'filled' | 'cancelled' | 'completed' | 'active'
): Promise<void> => {
  try {
    await db.collection('shifts').doc(shiftId).update({
      status,
      updatedAt: db.FieldValue.serverTimestamp(),
    });

    console.log(`✅ Shift status updated: ${shiftId} → ${status}`);
  } catch (error) {
    console.error('Error updating shift status:', error);
    throw error;
  }
};

/**
 * Apply to a shift (Worker only)
 */
export const applyToShift = async (
  shiftId: string,
  workerId: string
): Promise<ApplicationDocument> => {
  try {
    // Get shift document
    const shift = await getShiftById(shiftId);

    if (!shift) {
      const error = new Error('SHIFT_NOT_FOUND');
      error.name = 'SHIFT_NOT_FOUND';
      throw error;
    }

    // Validate shift is open
    if (shift.status !== 'open') {
      const error = new Error('SHIFT_NOT_OPEN');
      error.name = 'SHIFT_NOT_OPEN';
      throw error;
    }

    // Validate shift is not full
    if (shift.filledWorkers >= shift.requiredWorkers) {
      const error = new Error('SHIFT_FULL');
      error.name = 'SHIFT_FULL';
      throw error;
    }

    // Check if worker has already applied
    const existingApplication = await db
      .collection('applications')
      .where('shiftId', '==', shiftId)
      .where('workerId', '==', workerId)
      .limit(1)
      .get();

    if (!existingApplication.empty) {
      const error = new Error('ALREADY_APPLIED');
      error.name = 'ALREADY_APPLIED';
      throw error;
    }

    // Create application document
    const applicationRef = db.collection('applications').doc();

    const application: Omit<ApplicationDocument, 'id'> = {
      shiftId,
      workerId,
      restaurantId: shift.restaurantId,
      status: 'pending',
      appliedAt: db.FieldValue.serverTimestamp() as FirebaseFirestore.Timestamp,
    };

    await applicationRef.set(application);

    console.log(`✅ Application created: ${applicationRef.id} - Worker ${workerId} applied to shift ${shiftId}`);

    return {
      id: applicationRef.id,
      ...application,
      appliedAt: db.Timestamp.now() as FirebaseFirestore.Timestamp,
    };
  } catch (error) {
    console.error('Error applying to shift:', error);
    throw error;
  }
};

/**
 * Get applications for a specific shift (Restaurant only)
 */
export const getApplicationsForShift = async (
  shiftId: string,
  restaurantId: string
): Promise<ApplicationDocument[]> => {
  try {
    // Verify shift exists
    const shift = await getShiftById(shiftId);

    if (!shift) {
      const error = new Error('SHIFT_NOT_FOUND');
      error.name = 'SHIFT_NOT_FOUND';
      throw error;
    }

    // Verify restaurant owns this shift
    if (shift.restaurantId !== restaurantId) {
      const error = new Error('UNAUTHORIZED_ACCESS');
      error.name = 'UNAUTHORIZED_ACCESS';
      throw error;
    }

    // Fetch applications for this shift
    const snapshot = await db
      .collection('applications')
      .where('shiftId', '==', shiftId)
      .orderBy('appliedAt', 'asc')
      .get();

    return snapshot.docs.map((doc) => ({
      id: doc.id,
      ...doc.data(),
    })) as ApplicationDocument[];
  } catch (error) {
    console.error('Error fetching applications for shift:', error);
    throw error;
  }
};

/**
 * Accept worker application (Restaurant only)
 */
export const acceptWorkerApplication = async (
  shiftId: string,
  applicationId: string,
  restaurantId: string
): Promise<ApplicationDocument> => {
  try {
    // Fetch shift
    const shift = await getShiftById(shiftId);

    if (!shift) {
      const error = new Error('SHIFT_NOT_FOUND');
      error.name = 'SHIFT_NOT_FOUND';
      throw error;
    }

    // Verify restaurant owns this shift
    if (shift.restaurantId !== restaurantId) {
      const error = new Error('UNAUTHORIZED_ACCESS');
      error.name = 'UNAUTHORIZED_ACCESS';
      throw error;
    }

    // Ensure shift is open
    if (shift.status !== 'open') {
      const error = new Error('SHIFT_NOT_OPEN');
      error.name = 'SHIFT_NOT_OPEN';
      throw error;
    }

    // Fetch application
    const applicationDoc = await db.collection('applications').doc(applicationId).get();

    if (!applicationDoc.exists) {
      const error = new Error('APPLICATION_NOT_FOUND');
      error.name = 'APPLICATION_NOT_FOUND';
      throw error;
    }

    const application = {
      id: applicationDoc.id,
      ...applicationDoc.data(),
    } as ApplicationDocument;

    // Verify application belongs to this shift
    if (application.shiftId !== shiftId) {
      const error = new Error('APPLICATION_MISMATCH');
      error.name = 'APPLICATION_MISMATCH';
      throw error;
    }

    // Verify application is pending
    if (application.status !== 'pending') {
      const error = new Error('APPLICATION_NOT_PENDING');
      error.name = 'APPLICATION_NOT_PENDING';
      throw error;
    }

    // Verify shift is not full
    if (shift.filledWorkers >= shift.requiredWorkers) {
      const error = new Error('SHIFT_FULL');
      error.name = 'SHIFT_FULL';
      throw error;
    }

    // Use Firestore transaction for atomic updates
    const acceptedApplication = await db.runTransaction(async (transaction) => {
      const shiftRef = db.collection('shifts').doc(shiftId);
      const applicationRef = db.collection('applications').doc(applicationId);

      // Re-read shift in transaction
      const currentShiftDoc = await transaction.get(shiftRef);
      const currentShift = currentShiftDoc.data() as ShiftDocument;

      const newFilledWorkers = currentShift.filledWorkers + 1;
      const shouldMarkFilled = newFilledWorkers >= currentShift.requiredWorkers;

      // Update application status
      transaction.update(applicationRef, {
        status: 'accepted',
        respondedAt: db.FieldValue.serverTimestamp(),
      });

      // Update shift
      const shiftUpdate: any = {
        filledWorkers: newFilledWorkers,
        updatedAt: db.FieldValue.serverTimestamp(),
      };

      if (shouldMarkFilled) {
        shiftUpdate.status = 'filled';
      }

      transaction.update(shiftRef, shiftUpdate);

      // Reject all other pending applications for this shift
      const pendingAppsSnapshot = await db
        .collection('applications')
        .where('shiftId', '==', shiftId)
        .where('status', '==', 'pending')
        .get();

      pendingAppsSnapshot.docs.forEach((doc) => {
        if (doc.id !== applicationId) {
          transaction.update(doc.ref, {
            status: 'rejected',
            respondedAt: db.FieldValue.serverTimestamp(),
          });
        }
      });

      return {
        ...application,
        status: 'accepted' as const,
        respondedAt: db.Timestamp.now() as FirebaseFirestore.Timestamp,
      };
    });

    console.log(`✅ Application accepted: ${applicationId} for shift ${shiftId}`);

    return acceptedApplication;
  } catch (error) {
    console.error('Error accepting worker application:', error);
    throw error;
  }
};

/**
 * Start shift (Worker only)
 */
export const startShift = async (
  shiftId: string,
  workerId: string
): Promise<{ shift: ShiftDocument; application: ApplicationDocument }> => {
  try {
    // Fetch shift
    const shift = await getShiftById(shiftId);

    if (!shift) {
      const error = new Error('SHIFT_NOT_FOUND');
      error.name = 'SHIFT_NOT_FOUND';
      throw error;
    }

    // Ensure shift is filled
    if (shift.status !== 'filled') {
      const error = new Error('SHIFT_NOT_READY');
      error.name = 'SHIFT_NOT_READY';
      throw error;
    }

    // Check if shift date is today
    const today = new Date().toISOString().split('T')[0];
    if (shift.date !== today) {
      const error = new Error('SHIFT_NOT_TODAY');
      error.name = 'SHIFT_NOT_TODAY';
      throw error;
    }

    // Check if shift already started
    if (shift.activeWorkerId) {
      const error = new Error('SHIFT_ALREADY_STARTED');
      error.name = 'SHIFT_ALREADY_STARTED';
      throw error;
    }

    // Find accepted application for this worker
    const applicationSnapshot = await db
      .collection('applications')
      .where('shiftId', '==', shiftId)
      .where('workerId', '==', workerId)
      .where('status', '==', 'accepted')
      .limit(1)
      .get();

    if (applicationSnapshot.empty) {
      const error = new Error('NOT_ACCEPTED_WORKER');
      error.name = 'NOT_ACCEPTED_WORKER';
      throw error;
    }

    const applicationDoc = applicationSnapshot.docs[0];
    const application = {
      id: applicationDoc.id,
      ...applicationDoc.data(),
    } as ApplicationDocument;

    // Use Firestore transaction for atomic updates
    const result = await db.runTransaction(async (transaction) => {
      const shiftRef = db.collection('shifts').doc(shiftId);
      const applicationRef = db.collection('applications').doc(application.id);

      // Update shift
      transaction.update(shiftRef, {
        status: 'active',
        startedAt: db.FieldValue.serverTimestamp(),
        activeWorkerId: workerId,
        updatedAt: db.FieldValue.serverTimestamp(),
      });

      // Update application
      transaction.update(applicationRef, {
        status: 'active',
      });

      return {
        shift: {
          ...shift,
          status: 'active' as const,
          startedAt: db.Timestamp.now() as FirebaseFirestore.Timestamp,
          activeWorkerId: workerId,
        },
        application: {
          ...application,
          status: 'active' as const,
        },
      };
    });

    console.log(`✅ Shift started: ${shiftId} by worker ${workerId}`);

    return result;
  } catch (error) {
    console.error('Error starting shift:', error);
    throw error;
  }
};

/**
 * Complete shift (Worker or Restaurant)
 */
export const completeShift = async (
  shiftId: string,
  userId: string
): Promise<void> => {
  try {
    // Fetch shift
    const shift = await getShiftById(shiftId);

    if (!shift) {
      const error = new Error('SHIFT_NOT_FOUND');
      error.name = 'SHIFT_NOT_FOUND';
      throw error;
    }

    // Ensure shift is active
    if (shift.status !== 'active') {
      const error = new Error('SHIFT_NOT_ACTIVE');
      error.name = 'SHIFT_NOT_ACTIVE';
      throw error;
    }

    // Ensure shift has started
    if (!shift.startedAt) {
      const error = new Error('SHIFT_NOT_STARTED');
      error.name = 'SHIFT_NOT_STARTED';
      throw error;
    }

    // Check authorization: must be active worker or restaurant owner
    const isWorker = userId === shift.activeWorkerId;
    const isRestaurant = userId === shift.restaurantId;

    if (!isWorker && !isRestaurant) {
      const error = new Error('UNAUTHORIZED_COMPLETE');
      error.name = 'UNAUTHORIZED_COMPLETE';
      throw error;
    }

    // Find active application
    const applicationSnapshot = await db
      .collection('applications')
      .where('shiftId', '==', shiftId)
      .where('status', '==', 'active')
      .limit(1)
      .get();

    if (applicationSnapshot.empty) {
      const error = new Error('ACTIVE_APPLICATION_NOT_FOUND');
      error.name = 'ACTIVE_APPLICATION_NOT_FOUND';
      throw error;
    }

    const applicationDoc = applicationSnapshot.docs[0];
    const application = {
      id: applicationDoc.id,
      ...applicationDoc.data(),
    } as ApplicationDocument;

    // Calculate hours and pay
    const completedAtTime = Date.now();
    const startedAtTime = shift.startedAt.toMillis();
    const totalHours = (completedAtTime - startedAtTime) / (1000 * 60 * 60); // Convert ms to hours
    const totalPay = totalHours * shift.payPerHour;

    // Use Firestore transaction for atomic updates
    await db.runTransaction(async (transaction) => {
      const shiftRef = db.collection('shifts').doc(shiftId);
      const applicationRef = db.collection('applications').doc(application.id);
      const completedShiftRef = db.collection('completed_shifts').doc(shiftId);

      const completedAt = db.FieldValue.serverTimestamp();

      // Update shift status
      transaction.update(shiftRef, {
        status: 'completed',
        completedAt,
        updatedAt: completedAt,
      });

      // Update application status
      transaction.update(applicationRef, {
        status: 'completed',
        completedAt,
      });

      // Create completed_shifts document
      const completedShiftData: Omit<CompletedShiftDocument, 'completedAt' | 'createdAt' | 'startedAt'> & {
        startedAt: FirebaseFirestore.Timestamp;
        completedAt: FirebaseFirestore.FieldValue;
        createdAt: FirebaseFirestore.FieldValue;
      } = {
        shiftId,
        restaurantId: shift.restaurantId,
        workerId: shift.activeWorkerId!,
        startedAt: shift.startedAt,
        completedAt,
        payPerHour: shift.payPerHour,
        totalHours: Math.round(totalHours * 100) / 100, // Round to 2 decimal places
        totalPay: Math.round(totalPay * 100) / 100, // Round to 2 decimal places
        createdAt: completedAt,
      };

      transaction.set(completedShiftRef, completedShiftData);
    });

    console.log(`✅ Shift completed: ${shiftId} - ${totalHours.toFixed(2)} hours, $${totalPay.toFixed(2)}`);
  } catch (error) {
    console.error('Error completing shift:', error);
    throw error;
  }
};
