import React, { useContext } from 'react';
import { NavigationContext } from '../../App';
import { Home, Calendar, Heart, User } from 'lucide-react';

interface BottomNavProps {
  currentScreen: 'home' | 'active-shifts' | 'favorites' | 'profile';
}

export default function BottomNav({ currentScreen }: BottomNavProps) {
  const { navigate } = useContext(NavigationContext);

  const navItems = [
    { id: 'home', icon: Home, label: 'Home', screen: 'home' as const },
    { id: 'active-shifts', icon: Calendar, label: 'Shifts', screen: 'active-shifts' as const },
    { id: 'favorites', icon: Heart, label: 'Favorites', screen: 'favorites' as const },
    { id: 'profile', icon: User, label: 'Profile', screen: 'profile' as const },
  ];

  return (
    <div className="absolute bottom-0 left-0 right-0 bg-white border-t border-gray-200 px-6 py-4 safe-area-bottom">
      <div className="flex items-center justify-around">
        {navItems.map((item) => {
          const isActive = currentScreen === item.id;
          return (
            <button
              key={item.id}
              onClick={() => navigate(item.screen)}
              className="flex flex-col items-center gap-1 active:scale-95 transition-transform"
            >
              <item.icon
                className={`w-6 h-6 ${
                  isActive ? 'text-[#BF5700]' : 'text-gray-400'
                }`}
              />
              <span
                className={`text-xs ${
                  isActive ? 'text-[#BF5700]' : 'text-gray-400'
                }`}
              >
                {item.label}
              </span>
            </button>
          );
        })}
      </div>
    </div>
  );
}
