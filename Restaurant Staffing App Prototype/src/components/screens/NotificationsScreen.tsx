import React, { useContext } from 'react';
import { NavigationContext } from '../../App';
import { ArrowLeft, CheckCircle, XCircle, Clock, Users } from 'lucide-react';

export default function NotificationsScreen() {
  const { navigate, goBack } = useContext(NavigationContext);

  const notifications = [
    {
      id: 1,
      type: 'application',
      title: 'New Application Received',
      description: 'Sarah Johnson applied for Server - Weekend shift',
      time: '5 min ago',
      icon: Users,
      color: 'bg-blue-50',
      iconColor: 'text-blue-600',
      unread: true,
    },
    {
      id: 2,
      type: 'accepted',
      title: 'Application Accepted',
      description: 'Maria Santos accepted your shift offer',
      time: '1 hour ago',
      icon: CheckCircle,
      color: 'bg-green-50',
      iconColor: 'text-green-600',
      unread: true,
    },
    {
      id: 3,
      type: 'reminder',
      title: 'Shift Starting Soon',
      description: 'Kitchen Staff shift starts in 30 minutes',
      time: '2 hours ago',
      icon: Clock,
      color: 'bg-[#FFF4ED]',
      iconColor: 'text-[#BF5700]',
      unread: false,
    },
    {
      id: 4,
      type: 'rejected',
      title: 'Application Withdrawn',
      description: 'John Doe withdrew from Bartender position',
      time: '3 hours ago',
      icon: XCircle,
      color: 'bg-red-50',
      iconColor: 'text-red-600',
      unread: false,
    },
    {
      id: 5,
      type: 'application',
      title: 'Multiple Applications',
      description: '3 new applications for Chef position',
      time: '5 hours ago',
      icon: Users,
      color: 'bg-blue-50',
      iconColor: 'text-blue-600',
      unread: false,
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
        <h1 className="text-[#2D2D2D] text-2xl">
          Notifications
        </h1>
      </div>

      {/* Notifications List */}
      <div className="flex-1 overflow-y-auto px-6 py-4 space-y-3">
        {notifications.map((notification) => (
          <div
            key={notification.id}
            className={`bg-white rounded-2xl p-4 border ${
              notification.unread ? 'border-[#BF5700]' : 'border-gray-200'
            } active:scale-95 transition-transform cursor-pointer`}
            onClick={() => {
              if (notification.type === 'application') {
                navigate('applications');
              }
            }}
          >
            <div className="flex gap-3">
              <div className={`w-12 h-12 ${notification.color} rounded-xl flex items-center justify-center flex-shrink-0`}>
                <notification.icon className={`w-6 h-6 ${notification.iconColor}`} />
              </div>
              <div className="flex-1">
                <div className="flex items-start justify-between mb-1">
                  <h3 className="text-[#2D2D2D]">
                    {notification.title}
                  </h3>
                  {notification.unread && (
                    <div className="w-2 h-2 bg-[#BF5700] rounded-full mt-1" />
                  )}
                </div>
                <p className="text-sm text-gray-600 mb-1">
                  {notification.description}
                </p>
                <p className="text-xs text-gray-400">
                  {notification.time}
                </p>
              </div>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
