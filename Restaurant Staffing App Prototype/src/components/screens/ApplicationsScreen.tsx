import React, { useContext } from 'react';
import { NavigationContext } from '../../App';
import { ArrowLeft, Star, MapPin, Check, X } from 'lucide-react';

export default function ApplicationsScreen() {
  const { navigate, goBack } = useContext(NavigationContext);

  const applications = [
    {
      id: 1,
      worker: 'Sarah Johnson',
      role: 'Server - Weekend Shift',
      rating: 4.8,
      completedShifts: 86,
      location: '3.1 mi away',
      avatar: 'SJ',
      appliedTime: '2 hours ago',
    },
    {
      id: 2,
      worker: 'David Martinez',
      role: 'Server - Weekend Shift',
      rating: 4.6,
      completedShifts: 54,
      location: '4.5 mi away',
      avatar: 'DM',
      appliedTime: '3 hours ago',
    },
    {
      id: 3,
      worker: 'Emily Brown',
      role: 'Server - Weekend Shift',
      rating: 4.9,
      completedShifts: 112,
      location: '2.8 mi away',
      avatar: 'EB',
      appliedTime: '5 hours ago',
    },
    {
      id: 4,
      worker: 'Robert Lee',
      role: 'Kitchen Staff Position',
      rating: 4.7,
      completedShifts: 78,
      location: '1.9 mi away',
      avatar: 'RL',
      appliedTime: '1 day ago',
    },
  ];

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
        <div className="flex-1">
          <h1 className="text-[#2D2D2D] text-2xl">
            Applications
          </h1>
          <p className="text-gray-600 text-sm">{applications.length} pending</p>
        </div>
      </div>

      {/* Applications List */}
      <div className="flex-1 overflow-y-auto px-6 py-4 space-y-3">
        {applications.map((application) => (
          <div
            key={application.id}
            className="bg-white rounded-2xl p-4 border border-gray-200"
          >
            <div className="flex gap-4 mb-4">
              {/* Avatar */}
              <div
                onClick={() => navigate('worker-profile', application)}
                className="w-16 h-16 bg-gradient-to-br from-[#BF5700] to-[#D67635] rounded-2xl flex items-center justify-center text-white flex-shrink-0 cursor-pointer active:scale-95 transition-transform"
              >
                {application.avatar}
              </div>

              {/* Info */}
              <div className="flex-1">
                <h3
                  onClick={() => navigate('worker-profile', application)}
                  className="text-[#2D2D2D] mb-1 cursor-pointer"
                >
                  {application.worker}
                </h3>
                <p className="text-sm text-gray-600 mb-2">{application.role}</p>
                <div className="flex items-center gap-4 text-sm text-gray-600">
                  <span className="flex items-center gap-1">
                    <Star className="w-3 h-3 text-yellow-500 fill-yellow-500" />
                    {application.rating}
                  </span>
                  <span>{application.completedShifts} shifts</span>
                  <span className="flex items-center gap-1">
                    <MapPin className="w-3 h-3" />
                    {application.location}
                  </span>
                </div>
              </div>
            </div>

            <div className="flex items-center justify-between mb-3">
              <span className="text-xs text-gray-500">Applied {application.appliedTime}</span>
            </div>

            {/* Actions */}
            <div className="grid grid-cols-2 gap-3">
              <button className="bg-gray-100 text-[#2D2D2D] py-3 rounded-xl flex items-center justify-center gap-2 active:scale-95 transition-transform">
                <X className="w-4 h-4" />
                Reject
              </button>
              <button className="bg-[#BF5700] text-white py-3 rounded-xl flex items-center justify-center gap-2 active:scale-95 transition-transform">
                <Check className="w-4 h-4" />
                Accept
              </button>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
