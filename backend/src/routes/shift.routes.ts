import { Router, Request, Response } from 'express';
import { authenticate } from '../middlewares/auth.middleware';
import { requireRole } from '../middlewares/role.middleware';
import { createShift, CreateShiftData } from '../services/shift.service';
import { getAvailableShiftsController, applyShiftController, getShiftApplicationsController, acceptWorkerApplicationController, startShiftController, completeShiftController } from '../controllers/shifts.controller';

const router = Router();

/**
 * GET /api/shifts
 * Get available shifts (Worker only)
 */
router.get('/', authenticate, requireRole('worker'), getAvailableShiftsController);

/**
 * Validate shift data
 */
const validateShiftData = (data: any): { valid: boolean; errors: string[] } => {
  const errors: string[] = [];

  // Required fields
  if (!data.title || typeof data.title !== 'string' || data.title.trim() === '') {
    errors.push('Title is required');
  }

  if (!data.date || typeof data.date !== 'string') {
    errors.push('Date is required');
  } else {
    // Check if date is in the past
    const shiftDate = new Date(data.date);
    const today = new Date();
    today.setHours(0, 0, 0, 0);

    if (shiftDate < today) {
      errors.push('Shift date cannot be in the past');
    }

    if (isNaN(shiftDate.getTime())) {
      errors.push('Invalid date format');
    }
  }

  if (!data.startTime || typeof data.startTime !== 'string') {
    errors.push('Start time is required');
  }

  if (!data.endTime || typeof data.endTime !== 'string') {
    errors.push('End time is required');
  }

  // Validate startTime < endTime
  if (data.startTime && data.endTime) {
    const [startHour, startMin] = data.startTime.split(':').map(Number);
    const [endHour, endMin] = data.endTime.split(':').map(Number);
    const startMinutes = startHour * 60 + startMin;
    const endMinutes = endHour * 60 + endMin;

    if (startMinutes >= endMinutes) {
      errors.push('Start time must be before end time');
    }
  }

  // Pay validation
  if (typeof data.payPerHour !== 'number' || data.payPerHour <= 0) {
    errors.push('Pay per hour must be greater than 0');
  }

  // Required workers validation
  if (typeof data.requiredWorkers !== 'number' || data.requiredWorkers <= 0) {
    errors.push('Required workers must be greater than 0');
  }

  // Location validation
  if (!data.location || typeof data.location !== 'object') {
    errors.push('Location is required');
  } else {
    if (!data.location.address || typeof data.location.address !== 'string') {
      errors.push('Location address is required');
    }
    if (typeof data.location.lat !== 'number' || data.location.lat < -90 || data.location.lat > 90) {
      errors.push('Valid location latitude is required (-90 to 90)');
    }
    if (typeof data.location.lng !== 'number' || data.location.lng < -180 || data.location.lng > 180) {
      errors.push('Valid location longitude is required (-180 to 180)');
    }
  }

  return {
    valid: errors.length === 0,
    errors,
  };
};

/**
 * POST /api/shifts
 * Create a new shift (Restaurant only)
 */
router.post('/', authenticate, requireRole('restaurant'), async (req: Request, res: Response) => {
  try {
    // Validate request body
    const validation = validateShiftData(req.body);

    if (!validation.valid) {
      res.status(400).json({
        error: 'Validation Error',
        message: 'Invalid shift data',
        errors: validation.errors,
      });
      return;
    }

    // Check if user is blocked
    if (req.user?.status === 'blocked') {
      res.status(403).json({
        error: 'Forbidden',
        message: 'Blocked restaurants cannot post shifts',
      });
      return;
    }

    // Extract shift data
    const shiftData: CreateShiftData = {
      title: req.body.title.trim(),
      date: req.body.date,
      startTime: req.body.startTime,
      endTime: req.body.endTime,
      payPerHour: req.body.payPerHour,
      requiredWorkers: req.body.requiredWorkers,
      location: {
        address: req.body.location.address,
        lat: req.body.location.lat,
        lng: req.body.location.lng,
      },
    };

    // Create shift
    const shift = await createShift(req.user!.uid, shiftData);

    res.status(201).json({
      message: 'Shift created successfully',
      shift: {
        id: shift.id,
        ...shiftData,
        restaurantId: shift.restaurantId,
        status: shift.status,
        filledWorkers: shift.filledWorkers,
        createdAt: shift.createdAt,
      },
    });
  } catch (error: any) {
    console.error('Error creating shift:', error);
    res.status(500).json({
      error: 'Internal Server Error',
      message: 'Failed to create shift',
    });
  }
});

/**
 * POST /api/shifts/:shiftId/apply
 * Apply to a shift (Worker only)
 */
router.post('/:shiftId/apply', authenticate, requireRole('worker'), applyShiftController);

/**
 * GET /api/shifts/:shiftId/applications
 * Get all applications for a shift (Restaurant only)
 */
router.get('/:shiftId/applications', authenticate, requireRole('restaurant'), getShiftApplicationsController);

/**
 * POST /api/shifts/:shiftId/applications/:applicationId/accept
 * Accept a worker application (Restaurant only)
 */
router.post('/:shiftId/applications/:applicationId/accept', authenticate, requireRole('restaurant'), acceptWorkerApplicationController);

/**
 * POST /api/shifts/:shiftId/start
 * Start a shift (Worker only)
 */
router.post('/:shiftId/start', authenticate, requireRole('worker'), startShiftController);

/**
 * POST /api/shifts/:shiftId/complete
 * Complete a shift (Worker or Restaurant)
 */
router.post('/:shiftId/complete', authenticate, completeShiftController);

export default router;
