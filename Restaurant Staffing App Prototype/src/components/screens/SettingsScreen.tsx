import React, { useState, useContext } from 'react';
import { NavigationContext } from '../../App';
import { ArrowLeft, Bell, Lock, Globe, Moon, Shield } from 'lucide-react';

export default function SettingsScreen() {
  const { goBack } = useContext(NavigationContext);
  const [notifications, setNotifications] = useState({
    applications: true,
    shiftReminders: true,
    payments: true,
    marketing: false,
  });

  const toggleNotification = (key: keyof typeof notifications) => {
    setNotifications({ ...notifications, [key]: !notifications[key] });
  };

  return (
    <div className="h-full w-full bg-gray-50 flex flex-col">
      {/* Header */}
      <div className="bg-white px-6 pt-12 pb-6 flex items-center gap-4">
        <button
          onClick={goBack}
          className="w-10 h-10 flex items-center justify-center active:scale-95 transition-transform"
        >
          <ArrowLeft className="w-6 h-6 text-[#2D2D2D]" />
        </button>
        <h1 className="text-[#2D2D2D] text-2xl">
          Settings
        </h1>
      </div>

      {/* Content */}
      <div className="flex-1 overflow-y-auto px-6 py-4 space-y-6">
        {/* Notifications */}
        <div>
          <h3 className="text-[#2D2D2D] mb-4">
            Notifications
          </h3>
          <div className="bg-white rounded-2xl border border-gray-200 overflow-hidden">
            <div className="flex items-center justify-between p-4 border-b border-gray-100">
              <div className="flex items-center gap-3">
                <Bell className="w-5 h-5 text-gray-600" />
                <span className="text-[#2D2D2D]">New Applications</span>
              </div>
              <button
                onClick={() => toggleNotification('applications')}
                className={`w-12 h-7 rounded-full transition-colors ${
                  notifications.applications ? 'bg-[#BF5700]' : 'bg-gray-300'
                }`}
              >
                <div
                  className={`w-5 h-5 bg-white rounded-full transition-transform ${
                    notifications.applications ? 'translate-x-6' : 'translate-x-1'
                  }`}
                />
              </button>
            </div>
            <div className="flex items-center justify-between p-4 border-b border-gray-100">
              <div className="flex items-center gap-3">
                <Bell className="w-5 h-5 text-gray-600" />
                <span className="text-[#2D2D2D]">Shift Reminders</span>
              </div>
              <button
                onClick={() => toggleNotification('shiftReminders')}
                className={`w-12 h-7 rounded-full transition-colors ${
                  notifications.shiftReminders ? 'bg-[#BF5700]' : 'bg-gray-300'
                }`}
              >
                <div
                  className={`w-5 h-5 bg-white rounded-full transition-transform ${
                    notifications.shiftReminders ? 'translate-x-6' : 'translate-x-1'
                  }`}
                />
              </button>
            </div>
            <div className="flex items-center justify-between p-4 border-b border-gray-100">
              <div className="flex items-center gap-3">
                <Bell className="w-5 h-5 text-gray-600" />
                <span className="text-[#2D2D2D]">Payment Updates</span>
              </div>
              <button
                onClick={() => toggleNotification('payments')}
                className={`w-12 h-7 rounded-full transition-colors ${
                  notifications.payments ? 'bg-[#BF5700]' : 'bg-gray-300'
                }`}
              >
                <div
                  className={`w-5 h-5 bg-white rounded-full transition-transform ${
                    notifications.payments ? 'translate-x-6' : 'translate-x-1'
                  }`}
                />
              </button>
            </div>
            <div className="flex items-center justify-between p-4">
              <div className="flex items-center gap-3">
                <Bell className="w-5 h-5 text-gray-600" />
                <span className="text-[#2D2D2D]">Marketing</span>
              </div>
              <button
                onClick={() => toggleNotification('marketing')}
                className={`w-12 h-7 rounded-full transition-colors ${
                  notifications.marketing ? 'bg-[#BF5700]' : 'bg-gray-300'
                }`}
              >
                <div
                  className={`w-5 h-5 bg-white rounded-full transition-transform ${
                    notifications.marketing ? 'translate-x-6' : 'translate-x-1'
                  }`}
                />
              </button>
            </div>
          </div>
        </div>

        {/* Preferences */}
        <div>
          <h3 className="text-[#2D2D2D] mb-4">
            Preferences
          </h3>
          <div className="bg-white rounded-2xl border border-gray-200 overflow-hidden">
            <button className="w-full flex items-center justify-between p-4 border-b border-gray-100 active:bg-gray-50 transition-colors">
              <div className="flex items-center gap-3">
                <Globe className="w-5 h-5 text-gray-600" />
                <span className="text-[#2D2D2D]">Language</span>
              </div>
              <div className="flex items-center gap-2">
                <span className="text-gray-600">English</span>
                <div className="w-2 h-2 border-t-2 border-r-2 border-gray-400 transform rotate-45" />
              </div>
            </button>
            <button className="w-full flex items-center justify-between p-4 active:bg-gray-50 transition-colors">
              <div className="flex items-center gap-3">
                <Moon className="w-5 h-5 text-gray-600" />
                <span className="text-[#2D2D2D]">Dark Mode</span>
              </div>
              <span className="text-gray-600">Off</span>
            </button>
          </div>
        </div>

        {/* Security & Privacy */}
        <div>
          <h3 className="text-[#2D2D2D] mb-4">
            Security & Privacy
          </h3>
          <div className="bg-white rounded-2xl border border-gray-200 overflow-hidden">
            <button className="w-full flex items-center justify-between p-4 border-b border-gray-100 active:bg-gray-50 transition-colors">
              <div className="flex items-center gap-3">
                <Lock className="w-5 h-5 text-gray-600" />
                <span className="text-[#2D2D2D]">Change Password</span>
              </div>
              <div className="w-2 h-2 border-t-2 border-r-2 border-gray-400 transform rotate-45" />
            </button>
            <button className="w-full flex items-center justify-between p-4 active:bg-gray-50 transition-colors">
              <div className="flex items-center gap-3">
                <Shield className="w-5 h-5 text-gray-600" />
                <span className="text-[#2D2D2D]">Privacy Policy</span>
              </div>
              <div className="w-2 h-2 border-t-2 border-r-2 border-gray-400 transform rotate-45" />
            </button>
          </div>
        </div>

        {/* App Info */}
        <div className="text-center text-gray-500 text-sm py-6">
          <p>StaffNow v1.0.0</p>
          <p className="mt-1">© 2024 StaffNow. All rights reserved.</p>
        </div>
      </div>
    </div>
  );
}
