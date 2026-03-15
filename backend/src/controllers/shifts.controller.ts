import { Request, Response } from 'express';
import { getAvailableShifts, ShiftFilters, applyToShift, getApplicationsForShift, acceptWorkerApplication, startShift, completeShift } from '../services/shift.service';

/**
 * GET /api/shifts
 * Get available shifts for workers
 */
export const getAvailableShiftsController = async (req: Request, res: Response): Promise<void> => {
  try {
    // Extract query parameters
    const filters: ShiftFilters = {};

    if (req.query.date && typeof req.query.date === 'string') {
      filters.date = req.query.date;
    }

    if (req.query.city && typeof req.query.city === 'string') {
      filters.city = req.query.city.toLowerCase();
    }

    if (req.query.minPay) {
      const minPay = Number(req.query.minPay);
      if (!isNaN(minPay) && minPay > 0) {
        filters.minPay = minPay;
      }
    }

    if (req.query.maxPay) {
      const maxPay = Number(req.query.maxPay);
      if (!isNaN(maxPay) && maxPay > 0) {
        filters.maxPay = maxPay;
      }
    }

    // Get available shifts
    const shifts = await getAvailableShifts(filters);

    // Format response
    const formattedShifts = shifts.map((shift) => ({
      shiftId: shift.id,
      title: shift.title,
      date: shift.date,
      startTime: shift.startTime,
      endTime: shift.endTime,
      payPerHour: shift.payPerHour,
      location: shift.location,
      requiredWorkers: shift.requiredWorkers,
      filledWorkers: shift.filledWorkers,
      restaurantId: shift.restaurantId,
    }));

    res.status(200).json({
      success: true,
      count: formattedShifts.length,
      shifts: formattedShifts,
    });
  } catch (error: any) {
    console.error('Error fetching available shifts:', error);
    res.status(500).json({
      error: 'Internal Server Error',
      message: 'Failed to fetch available shifts',
    });
  }
};

/**
 * POST /api/shifts
 * Create a new shift (Restaurant only)
 */
export const createShiftController = async (req: Request, res: Response): Promise<void> => {
  // This will be moved from shift.routes.ts
  res.status(501).json({
    error: 'Not Implemented',
    message: 'Use the route handler directly',
  });
};

/**
 * POST /api/shifts/:shiftId/apply
 * Apply to a shift (Worker only)
 */
export const applyShiftController = async (req: Request, res: Response): Promise<void> => {
  try {
    const { shiftId } = req.params;
    const workerId = req.user!.uid;

    if (!shiftId) {
      res.status(400).json({
        error: 'Bad Request',
        message: 'Shift ID is required',
      });
      return;
    }

    // Apply to shift
    const application = await applyToShift(shiftId, workerId);

    res.status(201).json({
      success: true,
      message: 'Successfully applied to shift',
      application: {
        id: application.id,
        shiftId: application.shiftId,
        workerId: application.workerId,
        restaurantId: application.restaurantId,
        status: application.status,
        appliedAt: application.appliedAt,
      },
    });
  } catch (error: any) {
    console.error('Error applying to shift:', error);

    // Map service errors to HTTP responses
    if (error.name === 'SHIFT_NOT_FOUND') {
      res.status(404).json({
        error: 'Not Found',
        message: 'Shift not found',
      });
      return;
    }

    if (error.name === 'SHIFT_NOT_OPEN') {
      res.status(400).json({
        error: 'Bad Request',
        message: 'This shift is no longer open',
      });
      return;
    }

    if (error.name === 'SHIFT_FULL') {
      res.status(400).json({
        error: 'Bad Request',
        message: 'This shift is already full',
      });
      return;
    }

    if (error.name === 'ALREADY_APPLIED') {
      res.status(400).json({
        error: 'Bad Request',
        message: 'You have already applied to this shift',
      });
      return;
    }

    res.status(500).json({
      error: 'Internal Server Error',
      message: 'Failed to apply to shift',
    });
  }
};

/**
 * GET /api/shifts/:shiftId/applications
 * Get all applications for a shift (Restaurant only)
 */
export const getShiftApplicationsController = async (req: Request, res: Response): Promise<void> => {
  try {
    const { shiftId } = req.params;
    const restaurantId = req.user!.uid;

    if (!shiftId) {
      res.status(400).json({
        error: 'Bad Request',
        message: 'Shift ID is required',
      });
      return;
    }

    // Get applications for shift
    const applications = await getApplicationsForShift(shiftId, restaurantId);

    res.status(200).json({
      success: true,
      count: applications.length,
      applications: applications.map((app) => ({
        id: app.id,
        shiftId: app.shiftId,
        workerId: app.workerId,
        restaurantId: app.restaurantId,
        status: app.status,
        appliedAt: app.appliedAt,
        respondedAt: app.respondedAt,
      })),
    });
  } catch (error: any) {
    console.error('Error fetching shift applications:', error);

    // Map service errors to HTTP responses
    if (error.name === 'SHIFT_NOT_FOUND') {
      res.status(404).json({
        error: 'Not Found',
        message: 'Shift not found',
      });
      return;
    }

    if (error.name === 'UNAUTHORIZED_ACCESS') {
      res.status(403).json({
        error: 'Forbidden',
        message: 'You do not have access to this shift',
      });
      return;
    }

    res.status(500).json({
      error: 'Internal Server Error',
      message: 'Failed to fetch shift applications',
    });
  }
};

/**
 * POST /api/shifts/:shiftId/applications/:applicationId/accept
 * Accept a worker application (Restaurant only)
 */
export const acceptWorkerApplicationController = async (req: Request, res: Response): Promise<void> => {
  try {
    const { shiftId, applicationId } = req.params;
    const restaurantId = req.user!.uid;

    if (!shiftId || !applicationId) {
      res.status(400).json({
        error: 'Bad Request',
        message: 'Shift ID and Application ID are required',
      });
      return;
    }

    // Accept application
    const application = await acceptWorkerApplication(shiftId, applicationId, restaurantId);

    res.status(200).json({
      success: true,
      message: 'Worker application accepted successfully',
      application: {
        id: application.id,
        shiftId: application.shiftId,
        workerId: application.workerId,
        restaurantId: application.restaurantId,
        status: application.status,
        appliedAt: application.appliedAt,
        respondedAt: application.respondedAt,
      },
    });
  } catch (error: any) {
    console.error('Error accepting worker application:', error);

    // Map service errors to HTTP responses
    if (error.name === 'SHIFT_NOT_FOUND') {
      res.status(404).json({
        error: 'Not Found',
        message: 'Shift not found',
      });
      return;
    }

    if (error.name === 'APPLICATION_NOT_FOUND') {
      res.status(404).json({
        error: 'Not Found',
        message: 'Application not found',
      });
      return;
    }

    if (error.name === 'UNAUTHORIZED_ACCESS') {
      res.status(403).json({
        error: 'Forbidden',
        message: 'You do not have access to this shift',
      });
      return;
    }

    if (error.name === 'APPLICATION_MISMATCH') {
      res.status(400).json({
        error: 'Bad Request',
        message: 'Application does not belong to this shift',
      });
      return;
    }

    if (error.name === 'SHIFT_NOT_OPEN') {
      res.status(400).json({
        error: 'Bad Request',
        message: 'This shift is no longer open',
      });
      return;
    }

    if (error.name === 'APPLICATION_NOT_PENDING') {
      res.status(400).json({
        error: 'Bad Request',
        message: 'Application has already been processed',
      });
      return;
    }

    if (error.name === 'SHIFT_FULL') {
      res.status(400).json({
        error: 'Bad Request',
        message: 'This shift is already full',
      });
      return;
    }

    res.status(500).json({
      error: 'Internal Server Error',
      message: 'Failed to accept application',
    });
  }
};

/**
 * POST /api/shifts/:shiftId/start
 * Start a shift (Worker only)
 */
export const startShiftController = async (req: Request, res: Response): Promise<void> => {
  try {
    const { shiftId } = req.params;
    const workerId = req.user!.uid;

    if (!shiftId) {
      res.status(400).json({
        error: 'Bad Request',
        message: 'Shift ID is required',
      });
      return;
    }

    // Start shift
    const result = await startShift(shiftId, workerId);

    res.status(200).json({
      success: true,
      message: 'Shift started successfully',
      shift: {
        id: result.shift.id,
        status: result.shift.status,
        startedAt: result.shift.startedAt,
        activeWorkerId: result.shift.activeWorkerId,
      },
    });
  } catch (error: any) {
    console.error('Error starting shift:', error);

    // Map service errors to HTTP responses
    if (error.name === 'SHIFT_NOT_FOUND') {
      res.status(404).json({
        error: 'Not Found',
        message: 'Shift not found',
      });
      return;
    }

    if (error.name === 'NOT_ACCEPTED_WORKER') {
      res.status(403).json({
        error: 'Forbidden',
        message: 'You are not accepted for this shift',
      });
      return;
    }

    if (error.name === 'SHIFT_NOT_READY') {
      res.status(400).json({
        error: 'Bad Request',
        message: 'Shift is not ready to start',
      });
      return;
    }

    if (error.name === 'SHIFT_NOT_TODAY') {
      res.status(400).json({
        error: 'Bad Request',
        message: 'This shift is not scheduled for today',
      });
      return;
    }

    if (error.name === 'SHIFT_ALREADY_STARTED') {
      res.status(400).json({
        error: 'Bad Request',
        message: 'This shift has already been started',
      });
      return;
    }

    res.status(500).json({
      error: 'Internal Server Error',
      message: 'Failed to start shift',
    });
  }
};

/**
 * POST /api/shifts/:shiftId/complete
 * Complete a shift (Worker or Restaurant)
 */
export const completeShiftController = async (req: Request, res: Response): Promise<void> => {
  try {
    const { shiftId } = req.params;
    const userId = req.user!.uid;

    if (!shiftId) {
      res.status(400).json({
        error: 'Bad Request',
        message: 'Shift ID is required',
      });
      return;
    }

    // Complete shift
    await completeShift(shiftId, userId);

    res.status(200).json({
      success: true,
      message: 'Shift completed successfully',
    });
  } catch (error: any) {
    console.error('Error completing shift:', error);

    // Map service errors to HTTP responses
    if (error.name === 'SHIFT_NOT_FOUND') {
      res.status(404).json({
        error: 'Not Found',
        message: 'Shift not found',
      });
      return;
    }

    if (error.name === 'UNAUTHORIZED_COMPLETE') {
      res.status(403).json({
        error: 'Forbidden',
        message: 'You are not authorized to complete this shift',
      });
      return;
    }

    if (error.name === 'SHIFT_NOT_ACTIVE') {
      res.status(400).json({
        error: 'Bad Request',
        message: 'Shift is not active',
      });
      return;
    }

    if (error.name === 'SHIFT_NOT_STARTED') {
      res.status(400).json({
        error: 'Bad Request',
        message: 'Shift has not been started',
      });
      return;
    }

    if (error.name === 'ACTIVE_APPLICATION_NOT_FOUND') {
      res.status(400).json({
        error: 'Bad Request',
        message: 'Active application not found for this shift',
      });
      return;
    }

    res.status(500).json({
      error: 'Internal Server Error',
      message: 'Failed to complete shift',
    });
  }
};
