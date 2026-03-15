import { Router, Request, Response } from 'express';
import { authenticate } from '../middlewares/auth.middleware';

const router = Router();

/**
 * Get current authenticated user info
 * GET /api/me
 * Protected route - requires authentication
 */
router.get('/me', authenticate, async (req: Request, res: Response) => {
  try {
    if (!req.user) {
      res.status(401).json({
        error: 'Unauthorized',
        message: 'User not authenticated',
      });
      return;
    }

    res.status(200).json({
      uid: req.user.uid,
      email: req.user.email,
      role: req.user.role,
      status: req.user.status,
    });
  } catch (error: any) {
    console.error('Error fetching user info:', error);
    res.status(500).json({
      error: 'Internal Server Error',
      message: 'Failed to fetch user information',
    });
  }
});

export default router;
