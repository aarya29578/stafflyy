import { useState, useEffect } from 'react';
import { useLocation } from 'react-router-dom';
import { signInAnonymously } from 'firebase/auth';
import { authService } from '../services/auth.service';
import { auth } from '../services/firebase';
import Sidebar from '../components/Sidebar';
import Topbar from '../components/Topbar';
import AppRoutes from './routes';
import { ROUTES } from '../utils/constants';

const App = () => {
  const [sidebarOpen, setSidebarOpen] = useState(false);
  const [isAuthenticated, setIsAuthenticated] = useState(false);
  const [loading, setLoading] = useState(true);
  const [authError, setAuthError] = useState(null);
  const location = useLocation();

  useEffect(() => {
    console.log('🔄 App.jsx: Initializing auth state check');
    
    // Check for demo mode
    const demoMode = localStorage.getItem('demoMode') === 'true';
    if (demoMode) {
      console.log('✨ Demo mode enabled - skipping Firebase auth');
      // Ensure anonymous auth token exists so Firestore rules pass
      if (!auth.currentUser) {
        signInAnonymously(auth).catch(e => console.warn('Anonymous sign-in failed:', e));
      }
      setIsAuthenticated(true);
      setLoading(false);
      return;
    }

    let unsubscribe;
    
    // Set a timeout to ensure loading stops after 3 seconds
    const timeoutId = setTimeout(() => {
      console.warn('⚠️ Auth check timeout - proceeding without authentication');
      setLoading(false);
    }, 3000);

    try {
      unsubscribe = authService.onAuthStateChange((user) => {
        console.log('👤 Auth state changed:', user ? 'User logged in' : 'No user');
        setIsAuthenticated(!!user);
        setLoading(false);
        clearTimeout(timeoutId);
      });
    } catch (error) {
      console.error('❌ Auth initialization error:', error);
      setAuthError(error.message);
      setLoading(false);
      clearTimeout(timeoutId);
    }

    return () => {
      clearTimeout(timeoutId);
      if (unsubscribe) unsubscribe();
    };
  }, []);

  const isLoginPage = location.pathname === ROUTES.LOGIN;

  // Close sidebar when route changes on mobile
  useEffect(() => {
    setSidebarOpen(false);
  }, [location]);

  // Show error state if auth failed
  if (authError && !isLoginPage) {
    return (
      <div className="flex items-center justify-center min-h-screen bg-red-50">
        <div className="text-center p-8 bg-white rounded-lg shadow-lg max-w-md">
          <h1 className="text-2xl font-bold text-red-600 mb-4">⚠️ Configuration Error</h1>
          <p className="text-gray-600 mb-4">Firebase initialization failed:</p>
          <p className="text-red-500 font-mono text-sm bg-red-50 p-3 rounded">{authError}</p>
          <p className="text-gray-600 text-sm mt-4">Please check your Firebase configuration.</p>
        </div>
      </div>
    );
  }

  // Show loading state while checking authentication - but also show login if on login page
  if (loading && !isLoginPage) {
    return (
      <div className="flex items-center justify-center min-h-screen bg-subtle">
        <div className="text-center">
          <h1 className="text-2xl font-bold text-primary mb-4">Loading...</h1>
          <p className="text-gray-600">Initializing Admin Panel...</p>
        </div>
      </div>
    );
  }

  // If on login page or not authenticated, just render routes
  if (isLoginPage || !isAuthenticated) {
    console.log('📄 Rendering routes (login or not authenticated)');
    return <AppRoutes />;
  }

  // If authenticated and not on login page, show full layout
  console.log('✅ Rendering authenticated layout');
  return (
    <div className="flex h-screen bg-subtle overflow-hidden">
      {/* Sidebar */}
      <Sidebar isOpen={sidebarOpen} closeSidebar={() => setSidebarOpen(false)} />

      {/* Main Content */}
      <div className="flex-1 flex flex-col min-w-0">
        {/* Topbar */}
        <Topbar toggleSidebar={() => setSidebarOpen(!sidebarOpen)} />

        {/* Page Content */}
        <main className="flex-1 overflow-y-auto">
          <AppRoutes />
        </main>
      </div>
    </div>
  );
};

export default App;
