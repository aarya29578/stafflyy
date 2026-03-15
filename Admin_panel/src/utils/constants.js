export const APP_NAME = 'Staffly';
export const APP_VERSION = '1.0.0';

export const ROUTES = {
  LOGIN: '/login',
  DASHBOARD: '/dashboard',
  RESTAURANTS: '/restaurants',
  RESTAURANT_DETAILS: '/restaurants/:restaurantId',
  BRANCHES: '/branches',
  WORKERS: '/workers',
  KYC: '/kyc',
  TRAINING: '/training',
  JOBS: '/jobs',
  DISPUTES: '/disputes',
  PAYMENTS: '/payments',
  NOTIFICATIONS: '/notifications',
  ANALYTICS: '/analytics'
};

export const USER_STATUS = {
  ACTIVE: 'active',
  BLOCKED: 'blocked'
};

export const JOB_STATUS = {
  ACTIVE: 'active',
  COMPLETED: 'completed',
  CANCELLED: 'cancelled'
};

export const KYC_STATUS = {
  PENDING: 'pending',
  APPROVED: 'approved',
  REJECTED: 'rejected'
};

export const DISPUTE_STATUS = {
  OPEN: 'open',
  RESOLVED: 'resolved'
};

export const PAYOUT_STATUS = {
  PENDING: 'pending',
  COMPLETED: 'completed'
};

export const NOTIFICATION_TARGETS = {
  ALL: 'all',
  WORKERS: 'workers',
  RESTAURANTS: 'restaurants'
};

export const COLORS = {
  primary: '#BF5700',
  secondary: '#111111',
  success: '#10B981',
  error: '#EF4444',
  warning: '#F59E0B',
  info: '#3B82F6',
  subtle: '#F5F5F5',
  border: '#EFEFEF',
  white: '#FFFFFF',
  black: '#000000'
};
