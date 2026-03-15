import React, { useContext } from 'react';
import { NavigationContext } from '../../App';
import { Clock, MapPin, User, DollarSign } from 'lucide-react';
import BottomNav from '../ui/BottomNav';

export default function ActiveShiftsScreen() {
  const { navigate } = useContext(NavigationContext);

  const activeShifts = [
    {
      id: 1,
      role: 'Server',
      worker: 'Maria Santos',
      avatar: 'MS',
      date: 'Today',
      time: '5:00 PM - 11:00 PM',
      location: 'Luigi\'s Pizza - Downtown',
      status: 'In Progress',
      statusColor: 'bg-green-50 text-green-700',
      payRate: '$18/hr',
    },
    {
      id: 2,
      role: 'Kitchen Staff',
      worker: 'James Wilson',
      avatar: 'JW',
      date: 'Today',
      time: '6:00 PM - 10:00 PM',
      location: 'Luigi\'s Pizza - Downtown',
      status: 'In Progress',
      statusColor: 'bg-green-50 text-green-700',
      payRate: '$16/hr',
    },
    {
      id: 3,
      role: 'Bartender',
      worker: 'Sarah Johnson',
      avatar: 'SJ',
      date: 'Tomorrow',
      time: '4:00 PM - 12:00 AM',
      location: 'Luigi\'s Pizza - Downtown',
      status: 'Scheduled',
      statusColor: 'bg-blue-50 text-blue-700',
      payRate: '$20/hr',
    },
    {
      id: 4,
      role: 'Host',
      worker: 'Michael Chen',
      avatar: 'MC',
      date: 'Tomorrow',
      time: '11:00 AM - 3:00 PM',
      location: 'Luigi\'s Pizza - Marina',
      status: 'Scheduled',
      statusColor: 'bg-blue-50 text-blue-700',
      payRate: '$15/hr',
    },
  ];

  return (
    <div className="h-full w-full bg-gray-50 flex flex-col">
      {/* Header */}
      <div className="bg-white px-6 pt-12 pb-6">
        <h1 className="text-[#2D2D2D] text-2xl mb-2">
          Active Shifts
        </h1>
        <p className="text-gray-600">Currently ongoing and scheduled shifts</p>
      </div>

      {/* Shifts List */}
      <div className="flex-1 overflow-y-auto px-6 py-4 pb-24 space-y-3">
        {activeShifts.map((shift) => (
          <div
            key={shift.id}
            className="bg-white rounded-2xl p-4 border border-gray-200 active:scale-95 transition-transform cursor-pointer"
            onClick={() => {
              if (shift.status === 'In Progress') {
                navigate('payment-release', shift);
              }
            }}
          >
            {/* Header */}
            <div className="flex items-center justify-between mb-3">
              <h3 className="text-[#2D2D2D]">
                {shift.role}
              </h3>
              <span className={`text-xs px-3 py-1 rounded-full ${shift.statusColor}`}>
                {shift.status}
              </span>
            </div>

            {/* Worker Info */}
            <div className="flex items-center gap-3 mb-4 pb-4 border-b border-gray-100">
              <div className="w-10 h-10 bg-gradient-to-br from-[#BF5700] to-[#D67635] rounded-xl flex items-center justify-center text-white text-sm">
                {shift.avatar}
              </div>
              <div className="flex-1">
                <p className="text-[#2D2D2D] text-sm">{shift.worker}</p>
                <button
                  onClick={(e) => {
                    e.stopPropagation();
                    navigate('chat', { name: shift.worker, avatar: shift.avatar });
                  }}
                  className="text-xs text-[#BF5700]"
                >
                  Message
                </button>
              </div>
            </div>

            {/* Details */}
            <div className="space-y-2">
              <div className="flex items-center gap-2 text-sm text-gray-600">
                <Clock className="w-4 h-4" />
                <span>{shift.date} • {shift.time}</span>
              </div>
              <div className="flex items-center gap-2 text-sm text-gray-600">
                <MapPin className="w-4 h-4" />
                <span>{shift.location}</span>
              </div>
              <div className="flex items-center gap-2 text-sm text-gray-600">
                <DollarSign className="w-4 h-4" />
                <span>{shift.payRate}</span>
              </div>
            </div>

            {/* Action Button for In Progress */}
            {shift.status === 'In Progress' && (
              <button
                onClick={(e) => {
                  e.stopPropagation();
                  navigate('payment-release', shift);
                }}
                className="w-full mt-4 bg-[#BF5700] text-white py-2 rounded-xl active:scale-95 transition-transform"
              >
                Complete & Release Payment
              </button>
            )}
          </div>
        ))}
      </div>

      <BottomNav currentScreen="active-shifts" />
    </div>
  );
}
