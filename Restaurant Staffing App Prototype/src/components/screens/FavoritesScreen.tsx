import React, { useContext } from 'react';
import { NavigationContext } from '../../App';
import { Star, MapPin, Award, MessageCircle } from 'lucide-react';
import BottomNav from '../ui/BottomNav';

export default function FavoritesScreen() {
  const { navigate } = useContext(NavigationContext);

  const favoriteWorkers = [
    {
      id: 1,
      name: 'Maria Santos',
      role: 'Server',
      rating: 4.9,
      completedShifts: 127,
      location: '2.3 mi away',
      badges: ['KYC Verified', 'Top Rated', 'Reliable'],
      avatar: 'MS',
    },
    {
      id: 2,
      name: 'James Wilson',
      role: 'Chef',
      rating: 4.8,
      completedShifts: 94,
      location: '1.8 mi away',
      badges: ['KYC Verified', 'Top Rated'],
      avatar: 'JW',
    },
    {
      id: 3,
      name: 'Sarah Johnson',
      role: 'Bartender',
      rating: 4.7,
      completedShifts: 86,
      location: '3.1 mi away',
      badges: ['KYC Verified'],
      avatar: 'SJ',
    },
    {
      id: 4,
      name: 'Michael Chen',
      role: 'Kitchen Staff',
      rating: 4.9,
      completedShifts: 152,
      location: '1.2 mi away',
      badges: ['KYC Verified', 'Top Rated', 'Certified'],
      avatar: 'MC',
    },
  ];

  return (
    <div className="h-full w-full bg-gray-50 flex flex-col">
      {/* Header */}
      <div className="bg-white px-6 pt-12 pb-6">
        <h1 className="text-[#2D2D2D] text-2xl mb-2">
          Favorite Workers
        </h1>
        <p className="text-gray-600">Your trusted team members</p>
      </div>

      {/* Workers List */}
      <div className="flex-1 overflow-y-auto px-6 py-4 pb-24 space-y-3">
        {favoriteWorkers.map((worker) => (
          <div
            key={worker.id}
            onClick={() => navigate('worker-profile', worker)}
            className="bg-white rounded-2xl p-4 border border-gray-200 active:scale-95 transition-transform cursor-pointer"
          >
            <div className="flex gap-4">
              {/* Avatar */}
              <div className="w-16 h-16 bg-gradient-to-br from-[#BF5700] to-[#D67635] rounded-2xl flex items-center justify-center text-white flex-shrink-0">
                {worker.avatar}
              </div>

              {/* Info */}
              <div className="flex-1">
                <div className="flex items-start justify-between mb-1">
                  <div>
                    <h3 className="text-[#2D2D2D] mb-1">
                      {worker.name}
                    </h3>
                    <p className="text-sm text-gray-600">{worker.role}</p>
                  </div>
                  <div className="flex items-center gap-1">
                    <Star className="w-4 h-4 text-yellow-500 fill-yellow-500" />
                    <span className="text-[#2D2D2D]">{worker.rating}</span>
                  </div>
                </div>

                {/* Stats */}
                <div className="flex items-center gap-4 text-sm text-gray-600 mb-3">
                  <span>{worker.completedShifts} shifts</span>
                  <span className="flex items-center gap-1">
                    <MapPin className="w-3 h-3" />
                    {worker.location}
                  </span>
                </div>

                {/* Badges */}
                <div className="flex flex-wrap gap-2 mb-3">
                  {worker.badges.map((badge, index) => (
                    <span
                      key={index}
                      className="text-xs bg-green-50 text-green-700 px-2 py-1 rounded-full flex items-center gap-1"
                    >
                      <Award className="w-3 h-3" />
                      {badge}
                    </span>
                  ))}
                </div>

                {/* Action Button */}
                <button
                  onClick={(e) => {
                    e.stopPropagation();
                    navigate('chat', worker);
                  }}
                  className="w-full bg-[#BF5700] text-white py-2 rounded-xl flex items-center justify-center gap-2 active:scale-95 transition-transform"
                >
                  <MessageCircle className="w-4 h-4" />
                  Message
                </button>
              </div>
            </div>
          </div>
        ))}
      </div>

      <BottomNav currentScreen="favorites" />
    </div>
  );
}
