import { Router, Request, Response } from 'express';
import { authenticate } from '../middlewares/auth.middleware';

const router = Router();

/**
 * Protected test endpoint
 * Requires valid Firebase token
 * GET /api/protected
 */
router.get('/protected', authenticate, (req: Request, res: Response) => {
  res.status(200).json({
    message: 'Access granted! This is a protected route.',
    user: req.user,
  });
});

export default router;
