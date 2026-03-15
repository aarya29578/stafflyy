import React, { useContext } from 'react';
import { NavigationContext } from '../../App';
import { Plus, Users, Clock, DollarSign, TrendingUp, Bell, Heart, Settings } from 'lucide-react';
import BottomNav from '../ui/BottomNav';

export default function HomeScreen() {
  const { navigate } = useContext(NavigationContext);

  return (
    <div className="h-full w-full bg-gray-50 flex flex-col">
      {/* Header */}
      <div className="bg-white px-6 pt-12 pb-6">
        <div className="flex items-center justify-between mb-6">
          <div>
            <p className="text-gray-600 text-sm">Welcome back,</p>
            <h1 className="text-[#2D2D2D] text-2xl">
              Luigi's Pizza
            </h1>
          </div>
          <button
            onClick={() => navigate('notifications')}
            className="w-12 h-12 bg-gray-50 rounded-xl flex items-center justify-center relative active:scale-95 transition-transform"
          >
            <Bell className="w-5 h-5 text-[#2D2D2D]" />
            <div className="absolute top-2 right-2 w-2 h-2 bg-[#BF5700] rounded-full" />
          </button>
        </div>

        {/* Quick Stats */}
        <div className="grid grid-cols-3 gap-3">
          <div className="bg-gradient-to-br from-[#BF5700] to-[#D67635] rounded-2xl p-4 text-white">
            <Users className="w-5 h-5 mb-2 opacity-80" />
            <p className="text-2xl mb-1">24</p>
            <p className="text-xs opacity-80">Active Staff</p>
          </div>
          <div className="bg-white border border-gray-200 rounded-2xl p-4">
            <Clock className="w-5 h-5 mb-2 text-[#BF5700]" />
            <p className="text-2xl text-[#2D2D2D] mb-1">8</p>
            <p className="text-xs text-gray-600">Open Shifts</p>
          </div>
          <div className="bg-white border border-gray-200 rounded-2xl p-4">
            <TrendingUp className="w-5 h-5 mb-2 text-green-600" />
            <p className="text-2xl text-[#2D2D2D] mb-1">94%</p>
            <p className="text-xs text-gray-600">Fill Rate</p>
          </div>
        </div>
      </div>

      {/* Quick Actions */}
      <div className="px-6 py-6">
        <h2 className="text-[#2D2D2D] mb-4">Quick Actions</h2>
        <div className="grid grid-cols-2 gap-3">
          <button
            onClick={() => navigate('post-shift')}
            className="bg-[#BF5700] text-white rounded-2xl p-5 flex flex-col items-start active:scale-95 transition-transform shadow-md"
          >
            <div className="w-10 h-10 bg-white/20 rounded-xl flex items-center justify-center mb-3">
              <Plus className="w-5 h-5" />
            </div>
            <span>Post New Shift</span>
          </button>
          <button
            onClick={() => navigate('applications')}
            className="bg-white border border-gray-200 rounded-2xl p-5 flex flex-col items-start active:scale-95 transition-transform"
          >
            <div className="w-10 h-10 bg-[#FFF4ED] rounded-xl flex items-center justify-center mb-3">
              <Users className="w-5 h-5 text-[#BF5700]" />
            </div>
            <span className="text-[#2D2D2D]">Applications</span>
            <span className="text-xs text-gray-600 mt-1">12 pending</span>
          </button>
          <button
            onClick={() => navigate('active-shifts')}
            className="bg-white border border-gray-200 rounded-2xl p-5 flex flex-col items-start active:scale-95 transition-transform"
          >
            <div className="w-10 h-10 bg-green-50 rounded-xl flex items-center justify-center mb-3">
              <Clock className="w-5 h-5 text-green-600" />
            </div>
            <span className="text-[#2D2D2D]">Active Shifts</span>
            <span className="text-xs text-gray-600 mt-1">6 ongoing</span>
          </button>
          <button
            onClick={() => navigate('map')}
            className="bg-white border border-gray-200 rounded-2xl p-5 flex flex-col items-start active:scale-95 transition-transform"
          >
            <div className="w-10 h-10 bg-blue-50 rounded-xl flex items-center justify-center mb-3">
              <Users className="w-5 h-5 text-blue-600" />
            </div>
            <span className="text-[#2D2D2D]">Find Workers</span>
          </button>
        </div>
      </div>

      {/* Recent Activity */}
      <div className="px-6 pb-24">
        <h2 className="text-[#2D2D2D] mb-4">Recent Activity</h2>
        <div className="space-y-3">
          <div className="bg-white border border-gray-200 rounded-2xl p-4">
            <div className="flex items-center justify-between mb-2">
              <p className="text-[#2D2D2D]">Evening Server Shift</p>
              <span className="text-xs text-green-600 bg-green-50 px-3 py-1 rounded-full">Filled</span>
            </div>
            <p className="text-sm text-gray-600">4 applications • Hired Maria S.</p>
          </div>
          <div className="bg-white border border-gray-200 rounded-2xl p-4">
            <div className="flex items-center justify-between mb-2">
              <p className="text-[#2D2D2D]">Kitchen Staff - Weekend</p>
              <span className="text-xs text-[#BF5700] bg-[#FFF4ED] px-3 py-1 rounded-full">Active</span>
            </div>
            <p className="text-sm text-gray-600">7 applications pending</p>
          </div>
        </div>
      </div>

      <BottomNav currentScreen="home" />
    </div>
  );
}
