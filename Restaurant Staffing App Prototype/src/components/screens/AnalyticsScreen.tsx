import React, { useContext } from 'react';
import { NavigationContext } from '../../App';
import { ArrowLeft, TrendingUp, Users, Clock, DollarSign, Star } from 'lucide-react';

export default function AnalyticsScreen() {
  const { goBack } = useContext(NavigationContext);

  const stats = [
    { label: 'Total Hires', value: '127', icon: Users, color: 'from-blue-500 to-blue-600' },
    { label: 'Active Shifts', value: '6', icon: Clock, color: 'from-green-500 to-green-600' },
    { label: 'Total Spent', value: '$12.4K', icon: DollarSign, color: 'from-purple-500 to-purple-600' },
    { label: 'Avg Rating', value: '4.8', icon: Star, color: 'from-yellow-500 to-yellow-600' },
  ];

  const topWorkers = [
    { name: 'Maria Santos', shifts: 24, rating: 4.9, avatar: 'MS' },
    { name: 'James Wilson', shifts: 18, rating: 4.8, avatar: 'JW' },
    { name: 'Sarah Johnson', shifts: 16, rating: 4.7, avatar: 'SJ' },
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
          Analytics
        </h1>
      </div>

      {/* Content */}
      <div className="flex-1 overflow-y-auto px-6 py-4 space-y-6">
        {/* Stats Grid */}
        <div className="grid grid-cols-2 gap-3">
          {stats.map((stat, index) => (
            <div
              key={index}
              className={`bg-gradient-to-br ${stat.color} rounded-2xl p-5 text-white`}
            >
              <stat.icon className="w-6 h-6 mb-3 opacity-80" />
              <p className="text-3xl mb-1">{stat.value}</p>
              <p className="text-sm opacity-80">{stat.label}</p>
            </div>
          ))}
        </div>

        {/* Chart Placeholder */}
        <div className="bg-white rounded-2xl p-6 border border-gray-200">
          <h3 className="text-[#2D2D2D] mb-4">
            Hiring Trends
          </h3>
          <div className="h-48 flex items-end justify-around gap-2">
            {[65, 45, 80, 55, 70, 90, 75].map((height, index) => (
              <div key={index} className="flex-1 flex flex-col items-center">
                <div
                  className="w-full bg-gradient-to-t from-[#BF5700] to-[#D67635] rounded-t-lg transition-all duration-500"
                  style={{ height: `${height}%` }}
                />
                <span className="text-xs text-gray-500 mt-2">
                  {['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][index]}
                </span>
              </div>
            ))}
          </div>
        </div>

        {/* Top Workers */}
        <div className="bg-white rounded-2xl p-6 border border-gray-200">
          <h3 className="text-[#2D2D2D] mb-4">
            Top Workers This Month
          </h3>
          <div className="space-y-3">
            {topWorkers.map((worker, index) => (
              <div key={index} className="flex items-center gap-4">
                <div className="w-10 h-10 bg-gradient-to-br from-[#BF5700] to-[#D67635] rounded-xl flex items-center justify-center text-white text-sm flex-shrink-0">
                  {worker.avatar}
                </div>
                <div className="flex-1">
                  <p className="text-[#2D2D2D]">{worker.name}</p>
                  <p className="text-sm text-gray-600">{worker.shifts} shifts completed</p>
                </div>
                <div className="flex items-center gap-1">
                  <Star className="w-4 h-4 text-yellow-500 fill-yellow-500" />
                  <span className="text-[#2D2D2D]">{worker.rating}</span>
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Performance Metrics */}
        <div className="bg-white rounded-2xl p-6 border border-gray-200">
          <h3 className="text-[#2D2D2D] mb-4">
            Performance Metrics
          </h3>
          <div className="space-y-4">
            <div>
              <div className="flex justify-between mb-2">
                <span className="text-sm text-gray-600">Shift Fill Rate</span>
                <span className="text-sm text-[#2D2D2D]">94%</span>
              </div>
              <div className="h-2 bg-gray-100 rounded-full overflow-hidden">
                <div className="h-full bg-gradient-to-r from-green-500 to-green-600 rounded-full" style={{ width: '94%' }} />
              </div>
            </div>
            <div>
              <div className="flex justify-between mb-2">
                <span className="text-sm text-gray-600">Worker Retention</span>
                <span className="text-sm text-[#2D2D2D]">87%</span>
              </div>
              <div className="h-2 bg-gray-100 rounded-full overflow-hidden">
                <div className="h-full bg-gradient-to-r from-blue-500 to-blue-600 rounded-full" style={{ width: '87%' }} />
              </div>
            </div>
            <div>
              <div className="flex justify-between mb-2">
                <span className="text-sm text-gray-600">On-Time Rate</span>
                <span className="text-sm text-[#2D2D2D]">96%</span>
              </div>
              <div className="h-2 bg-gray-100 rounded-full overflow-hidden">
                <div className="h-full bg-gradient-to-r from-[#BF5700] to-[#D67635] rounded-full" style={{ width: '96%' }} />
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
