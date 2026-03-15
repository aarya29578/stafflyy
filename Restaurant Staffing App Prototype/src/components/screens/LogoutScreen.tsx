import React, { useContext } from 'react';
import { NavigationContext } from '../../App';
import { AlertCircle } from 'lucide-react';

export default function LogoutScreen() {
  const { navigate, goBack } = useContext(NavigationContext);

  const handleLogout = () => {
    // In a real app, this would clear auth tokens, etc.
    navigate('splash');
  };

  return (
    <div className="h-full w-full bg-black/50 flex items-center justify-center p-6">
      <div className="bg-white rounded-3xl p-6 w-full max-w-sm animate-in fade-in zoom-in duration-200">
        <div className="flex flex-col items-center text-center mb-6">
          <div className="w-16 h-16 bg-red-50 rounded-full flex items-center justify-center mb-4">
            <AlertCircle className="w-8 h-8 text-red-600" />
          </div>
          <h2 className="text-[#2D2D2D] text-xl mb-2">
            Logout
          </h2>
          <p className="text-gray-600">
            Are you sure you want to logout from your account?
          </p>
        </div>

        <div className="space-y-3">
          <button
            onClick={handleLogout}
            className="w-full bg-red-600 text-white py-4 rounded-2xl active:scale-95 transition-transform"
          >
            Yes, Logout
          </button>
          <button
            onClick={goBack}
            className="w-full bg-gray-100 text-[#2D2D2D] py-4 rounded-2xl active:scale-95 transition-transform"
          >
            Cancel
          </button>
        </div>
      </div>
    </div>
  );
}
