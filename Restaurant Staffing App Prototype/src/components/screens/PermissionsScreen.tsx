import React, { useState, useContext } from 'react';
import { NavigationContext } from '../../App';
import { MapPin, Bell, Check } from 'lucide-react';

export default function PermissionsScreen() {
  const { navigate } = useContext(NavigationContext);
  const [locationGranted, setLocationGranted] = useState(false);
  const [notificationGranted, setNotificationGranted] = useState(false);

  const handleLocationPermission = () => {
    setLocationGranted(true);
  };

  const handleNotificationPermission = () => {
    setNotificationGranted(true);
  };

  const handleContinue = () => {
    navigate('login');
  };

  return (
    <div className="h-full w-full bg-white flex flex-col p-6">
      <div className="flex-1 flex flex-col justify-center">
        <h1 className="text-[#2D2D2D] text-2xl mb-2">
          Enable Permissions
        </h1>
        <p className="text-gray-600 mb-12">
          We need a few permissions to provide the best experience
        </p>

        {/* Location Permission */}
        <div className="bg-white border border-gray-200 rounded-2xl p-6 mb-4 shadow-sm">
          <div className="flex items-start gap-4">
            <div className="w-12 h-12 bg-[#FFF4ED] rounded-xl flex items-center justify-center flex-shrink-0">
              <MapPin className="w-6 h-6 text-[#BF5700]" />
            </div>
            <div className="flex-1">
              <h3 className="text-[#2D2D2D] mb-1">
                Location Access
              </h3>
              <p className="text-gray-600 text-sm mb-3">
                Find nearby workers and track shift locations
              </p>
              {locationGranted ? (
                <div className="flex items-center gap-2 text-green-600">
                  <Check className="w-5 h-5" />
                  <span className="text-sm">Granted</span>
                </div>
              ) : (
                <button
                  onClick={handleLocationPermission}
                  className="text-[#BF5700] text-sm"
                >
                  Enable
                </button>
              )}
            </div>
          </div>
        </div>

        {/* Notification Permission */}
        <div className="bg-white border border-gray-200 rounded-2xl p-6 shadow-sm">
          <div className="flex items-start gap-4">
            <div className="w-12 h-12 bg-[#FFF4ED] rounded-xl flex items-center justify-center flex-shrink-0">
              <Bell className="w-6 h-6 text-[#BF5700]" />
            </div>
            <div className="flex-1">
              <h3 className="text-[#2D2D2D] mb-1">
                Notifications
              </h3>
              <p className="text-gray-600 text-sm mb-3">
                Get alerts for shift applications and updates
              </p>
              {notificationGranted ? (
                <div className="flex items-center gap-2 text-green-600">
                  <Check className="w-5 h-5" />
                  <span className="text-sm">Granted</span>
                </div>
              ) : (
                <button
                  onClick={handleNotificationPermission}
                  className="text-[#BF5700] text-sm"
                >
                  Enable
                </button>
              )}
            </div>
          </div>
        </div>
      </div>

      {/* Continue Button */}
      <button
        onClick={handleContinue}
        className="w-full bg-[#BF5700] text-white py-4 rounded-2xl active:scale-95 transition-transform shadow-lg"
      >
        Continue
      </button>
    </div>
  );
}
