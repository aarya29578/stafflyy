import { Routes, Route, Navigate } from 'react-router-dom';
import ProtectedRoute from './ProtectedRoute';
import { ROUTES } from '../utils/constants';

// Pages
import Login from '../pages/Login';
import Dashboard from '../pages/Dashboard';
import Restaurants from '../pages/Restaurants';
import RestaurantDetails from '../pages/RestaurantDetails';
import Branches from '../pages/Branches';
import Workers from '../pages/Workers';
import KYC from '../pages/KYC';
import Training from '../pages/Training';
import Jobs from '../pages/Jobs';
import Disputes from '../pages/Disputes';
import Payments from '../pages/Payments';
import Notifications from '../pages/Notifications';
import Analytics from '../pages/Analytics';

const AppRoutes = () => {
  return (
    <Routes>
      {/* Auth Routes */}
      <Route path={ROUTES.LOGIN} element={<Login />} />
      
      {/* Protected Routes */}
      <Route
        path={ROUTES.DASHBOARD}
        element={
          <ProtectedRoute>
            <Dashboard />
          </ProtectedRoute>
        }
      />
      
      <Route
        path={ROUTES.RESTAURANTS}
        element={
          <ProtectedRoute>
            <Restaurants />
          </ProtectedRoute>
        }
      />

      <Route
        path={ROUTES.RESTAURANT_DETAILS}
        element={
          <ProtectedRoute>
            <RestaurantDetails />
          </ProtectedRoute>
        }
      />
      
      <Route
        path={ROUTES.BRANCHES}
        element={
          <ProtectedRoute>
            <Branches />
          </ProtectedRoute>
        }
      />
      
      <Route
        path={ROUTES.WORKERS}
        element={
          <ProtectedRoute>
            <Workers />
          </ProtectedRoute>
        }
      />
      
      <Route
        path={ROUTES.KYC}
        element={
          <ProtectedRoute>
            <KYC />
          </ProtectedRoute>
        }
      />
      
      <Route
        path={ROUTES.TRAINING}
        element={
          <ProtectedRoute>
            <Training />
          </ProtectedRoute>
        }
      />
      
      <Route
        path={ROUTES.JOBS}
        element={
          <ProtectedRoute>
            <Jobs />
          </ProtectedRoute>
        }
      />
      
      <Route
        path={ROUTES.DISPUTES}
        element={
          <ProtectedRoute>
            <Disputes />
          </ProtectedRoute>
        }
      />
      
      <Route
        path={ROUTES.PAYMENTS}
        element={
          <ProtectedRoute>
            <Payments />
          </ProtectedRoute>
        }
      />
      
      <Route
        path={ROUTES.NOTIFICATIONS}
        element={
          <ProtectedRoute>
            <Notifications />
          </ProtectedRoute>
        }
      />
      
      <Route
        path={ROUTES.ANALYTICS}
        element={
          <ProtectedRoute>
            <Analytics />
          </ProtectedRoute>
        }
      />
      
      {/* Catch-all redirect - must be last */}
      <Route path="/" element={<Navigate to={ROUTES.LOGIN} replace />} />
      <Route path="*" element={<Navigate to={ROUTES.LOGIN} replace />} />
    </Routes>
  );
};

export default AppRoutes;
