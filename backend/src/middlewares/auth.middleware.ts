import { Request, Response, NextFunction } from 'express';
import { auth } from '../config/firebase';
import { getOrCreateUser, UserDocument } from '../services/user.service';
import { UserRole } from './role.middleware';

// Extend Express Request type to include user
declare global {
  namespace Express {
    interface Request {
      user?: {
        uid: string;
        email?: string;
        role?: UserRole;
        status?: 'active' | 'blocked';
      };
    }
  }
}

/**
 * Authentication Middleware
 * Verifies Firebase ID token and attaches user info to request
 */
export const authenticate = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    // Extract token from Authorization header
    const authHeader = req.headers.authorization;

    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      res.status(401).json({
        error: 'Unauthorized',
        message: 'No token provided. Authorization header must be: Bearer <token>',
      });
      return;
    }

    const token = authHeader.split('Bearer ')[1];

    if (!token) {
      res.status(401).json({
        error: 'Unauthorized',
        message: 'Invalid token format',
      });
      return;
    }

    // Verify the Firebase ID token
    const decodedToken = await auth.verifyIdToken(token);

    // Get or create user document in Firestore
    // Role is determined by x-client-type header (worker | restaurant)
    const clientType = req.headers['x-client-type'] as UserRole | undefined;
    const userDoc = await getOrCreateUser(
      decodedToken.uid,
      decodedToken.email || '',
      clientType
    );

    // Check if user is blocked
    if (userDoc.status === 'blocked') {
      res.status(403).json({
        error: 'Forbidden',
        message: 'Your account has been blocked. Please contact support.',
      });
      return;
    }

    // Attach user info to request
    req.user = {
      uid: userDoc.uid,
      email: userDoc.email,
      role: userDoc.role,
      status: userDoc.status,
    };

    // Proceed to next middleware/route handler
    next();
  } catch (error: any) {
    console.error('Authentication error:', error.message);

    // Handle specific Firebase errors
    if (error.code === 'auth/id-token-expired') {
      res.status(401).json({
        error: 'Unauthorized',
        message: 'Token expired. Please login again.',
      });
      return;
    }

    if (error.code === 'auth/argument-error') {
      res.status(401).json({
        error: 'Unauthorized',
        message: 'Invalid token format',
      });
      return;
    }

    res.status(401).json({
      error: 'Unauthorized',
      message: 'Failed to verify token',
    });
  }
};
