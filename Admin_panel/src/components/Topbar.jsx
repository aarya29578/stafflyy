import { useState, useEffect } from 'react';
import { Menu, X, LogOut } from 'lucide-react';
import { authService } from '../services/auth.service';
import { useNavigate } from 'react-router-dom';

const Topbar = ({ toggleSidebar }) => {
  const [user, setUser] = useState(null);
  const navigate = useNavigate();

  useEffect(() => {
    const currentUser = authService.getCurrentUser();
    if (currentUser) {
      setUser(currentUser);
    } else {
      // Check for demo mode - show demo user info
      const demoMode = localStorage.getItem('demoMode') === 'true';
      if (demoMode) {
        setUser({ email: 'Demo Admin (Demo Mode)', displayName: 'Demo' });
      }
    }
  }, []);

  const handleLogout = async () => {
    try {
      // Clear demo mode flag
      localStorage.removeItem('demoMode');
      await authService.logout();
      navigate('/login');
    } catch (error) {
      console.error('Logout failed:', error);
      // Even if logout fails, clear demo mode and navigate
      localStorage.removeItem('demoMode');
      navigate('/login');
    }
  };

  return (
    <div className="bg-white border-b border-border px-6 py-4 flex justify-between items-center sticky top-0 z-50">
      <div className="flex items-center gap-4">
        <button
          onClick={toggleSidebar}
          className="lg:hidden p-2 hover:bg-subtle rounded-lg transition"
        >
          <Menu size={24} />
        </button>
        <h1 className="text-2xl font-bold text-primary">Staffly Admin</h1>
      </div>

      <div className="flex items-center gap-4">
        {user && (
          <>
            <div className="text-right">
              <p className="text-sm font-medium text-gray-900">{user.email}</p>
              <p className="text-xs text-gray-500">Administrator</p>
            </div>
            <button
              onClick={handleLogout}
              className="p-2 hover:bg-red-50 rounded-lg transition text-red-600"
              title="Logout"
            >
              <LogOut size={20} />
            </button>
          </>
        )}
      </div>
    </div>
  );
};

export default Topbar;
