import React, { useContext } from 'react';
import { NavigationContext } from '../../App';
import { MapPin, Phone, Mail, Award, Settings, LogOut, FileText, BarChart3, Building2 } from 'lucide-react';
import BottomNav from '../ui/BottomNav';

export default function ProfileScreen() {
  const { navigate } = useContext(NavigationContext);

  const menuItems = [
    { icon: Building2, label: 'Branch Management', screen: 'branch-management' as const },
    { icon: BarChart3, label: 'Analytics Dashboard', screen: 'analytics' as const },
    { icon: FileText, label: 'Payment History', screen: 'payment-history' as const },
    { icon: Award, label: 'KYC Verification', screen: 'kyc' as const },
    { icon: Settings, label: 'Settings', screen: 'settings' as const },
  ];

  return (
    <div className="h-full w-full bg-gray-50 flex flex-col">
      {/* Header */}
      <div className="bg-white px-6 pt-12 pb-6">
        <h1 className="text-[#2D2D2D] text-2xl mb-6">
          Profile
        </h1>

        {/* Restaurant Info */}
        <div className="flex gap-4 mb-6">
          <div className="w-20 h-20 bg-gradient-to-br from-[#BF5700] to-[#D67635] rounded-2xl flex items-center justify-center text-white text-2xl flex-shrink-0">
            LP
          </div>
          <div className="flex-1">
            <h2 className="text-[#2D2D2D] text-xl mb-1">
              Luigi's Pizza
            </h2>
            <p className="text-gray-600 mb-2">Italian Restaurant</p>
            <div className="flex items-center gap-1">
              <Award className="w-4 h-4 text-green-600" />
              <span className="text-sm text-green-700">Verified Restaurant</span>
            </div>
          </div>
        </div>

        {/* Contact Info */}
        <div className="space-y-3">
          <div className="flex items-center gap-3 text-gray-600">
            <MapPin className="w-5 h-5" />
            <span className="text-sm">123 Main Street, Downtown</span>
          </div>
          <div className="flex items-center gap-3 text-gray-600">
            <Phone className="w-5 h-5" />
            <span className="text-sm">(555) 123-4567</span>
          </div>
          <div className="flex items-center gap-3 text-gray-600">
            <Mail className="w-5 h-5" />
            <span className="text-sm">contact@luigispizza.com</span>
          </div>
        </div>
      </div>

      {/* Menu Items */}
      <div className="flex-1 overflow-y-auto px-6 py-4 pb-24 space-y-3">
        {menuItems.map((item, index) => (
          <button
            key={index}
            onClick={() => navigate(item.screen)}
            className="w-full bg-white rounded-2xl p-4 border border-gray-200 flex items-center gap-4 active:scale-95 transition-transform"
          >
            <div className="w-12 h-12 bg-gray-50 rounded-xl flex items-center justify-center">
              <item.icon className="w-5 h-5 text-[#2D2D2D]" />
            </div>
            <span className="flex-1 text-left text-[#2D2D2D]">
              {item.label}
            </span>
            <div className="w-6 h-6 flex items-center justify-center">
              <div className="w-2 h-2 border-t-2 border-r-2 border-gray-400 transform rotate-45" />
            </div>
          </button>
        ))}

        {/* Logout Button */}
        <button
          onClick={() => navigate('logout')}
          className="w-full bg-white rounded-2xl p-4 border border-red-200 flex items-center gap-4 active:scale-95 transition-transform"
        >
          <div className="w-12 h-12 bg-red-50 rounded-xl flex items-center justify-center">
            <LogOut className="w-5 h-5 text-red-600" />
          </div>
          <span className="flex-1 text-left text-red-600">
            Logout
          </span>
        </button>
      </div>

      <BottomNav currentScreen="profile" />
    </div>
  );
}
