import { Request, Response, NextFunction } from 'express';

export type UserRole = 'worker' | 'restaurant' | 'admin';

/**
 * Role-based authorization middleware
 * Use after authenticate middleware
 */
export const requireRole = (...allowedRoles: UserRole[]) => {
  return (req: Request, res: Response, next: NextFunction): void => {
    if (!req.user) {
      res.status(401).json({
        error: 'Unauthorized',
        message: 'Authentication required',
      });
      return;
    }

    if (!req.user.role) {
      res.status(403).json({
        error: 'Forbidden',
        message: 'User role not found',
      });
      return;
    }

    if (!allowedRoles.includes(req.user.role as UserRole)) {
      res.status(403).json({
        error: 'Forbidden',
        message: `Access denied. Required role: ${allowedRoles.join(' or ')}`,
      });
      return;
    }

    next();
  };
};
