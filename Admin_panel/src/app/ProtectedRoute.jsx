import { Navigate } from 'react-router-dom';
import { useEffect, useState } from 'react';
import { authService } from '../services/auth.service';

const ProtectedRoute = ({ children }) => {
  const [isAuthenticated, setIsAuthenticated] = useState(null);

  useEffect(() => {
    // Check for demo mode first
    const demoMode = localStorage.getItem('demoMode') === 'true';
    if (demoMode) {
      console.log('✨ Demo mode active in ProtectedRoute');
      setIsAuthenticated(true);
      return;
    }

    const unsubscribe = authService.onAuthStateChange((user) => {
      console.log('👤 ProtectedRoute auth check:', user ? 'User authenticated' : 'No user');
      setIsAuthenticated(!!user);
    });

    return () => unsubscribe();
  }, []);

  if (isAuthenticated === null) {
    return <div className="flex items-center justify-center min-h-screen">Loading...</div>;
  }

  return isAuthenticated ? children : <Navigate to="/login" />;
};

export default ProtectedRoute;
