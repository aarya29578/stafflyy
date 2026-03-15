import React, { useContext } from 'react';
import { NavigationContext } from '../../App';
import { ArrowLeft, MapPin, Plus, Check } from 'lucide-react';

export default function BranchManagementScreen() {
  const { goBack } = useContext(NavigationContext);

  const branches = [
    {
      id: 1,
      name: 'Luigi\'s Pizza - Downtown',
      address: '123 Main Street, Downtown',
      active: true,
      activeShifts: 6,
      workers: 24,
    },
    {
      id: 2,
      name: 'Luigi\'s Pizza - Marina',
      address: '456 Ocean Drive, Marina',
      active: false,
      activeShifts: 3,
      workers: 18,
    },
    {
      id: 3,
      name: 'Luigi\'s Pizza - Uptown',
      address: '789 Park Avenue, Uptown',
      active: false,
      activeShifts: 4,
      workers: 20,
    },
  ];

  return (
    <div className="h-full w-full bg-gray-50 flex flex-col">
      {/* Header */}
      <div className="bg-white px-6 pt-12 pb-6">
        <div className="flex items-center gap-4 mb-6">
          <button
            onClick={goBack}
            className="w-10 h-10 flex items-center justify-center active:scale-95 transition-transform"
          >
            <ArrowLeft className="w-6 h-6 text-[#2D2D2D]" />
          </button>
          <h1 className="text-[#2D2D2D] text-2xl">
            Branch Management
          </h1>
        </div>

        <p className="text-gray-600 mb-4">Manage multiple restaurant locations</p>

        {/* Add Branch Button */}
        <button className="w-full bg-[#BF5700] text-white py-4 rounded-2xl flex items-center justify-center gap-2 active:scale-95 transition-transform">
          <Plus className="w-5 h-5" />
          Add New Branch
        </button>
      </div>

      {/* Branches List */}
      <div className="flex-1 overflow-y-auto px-6 py-4 space-y-3">
        {branches.map((branch) => (
          <div
            key={branch.id}
            className={`bg-white rounded-2xl p-4 border-2 ${
              branch.active ? 'border-[#BF5700]' : 'border-gray-200'
            } active:scale-95 transition-transform cursor-pointer`}
          >
            <div className="flex items-start justify-between mb-3">
              <div className="flex-1">
                <div className="flex items-center gap-2 mb-1">
                  <h3 className="text-[#2D2D2D]">
                    {branch.name}
                  </h3>
                  {branch.active && (
                    <div className="flex items-center gap-1 text-xs bg-green-50 text-green-700 px-2 py-1 rounded-full">
                      <Check className="w-3 h-3" />
                      Active
                    </div>
                  )}
                </div>
                <div className="flex items-center gap-2 text-sm text-gray-600 mb-3">
                  <MapPin className="w-4 h-4" />
                  <span>{branch.address}</span>
                </div>
              </div>
            </div>

            {/* Stats */}
            <div className="grid grid-cols-2 gap-3 mb-3">
              <div className="bg-gray-50 rounded-xl p-3">
                <p className="text-sm text-gray-600 mb-1">Active Shifts</p>
                <p className="text-2xl text-[#2D2D2D]">{branch.activeShifts}</p>
              </div>
              <div className="bg-gray-50 rounded-xl p-3">
                <p className="text-sm text-gray-600 mb-1">Workers</p>
                <p className="text-2xl text-[#2D2D2D]">{branch.workers}</p>
              </div>
            </div>

            {/* Switch Button */}
            {!branch.active && (
              <button className="w-full bg-[#BF5700] text-white py-2 rounded-xl active:scale-95 transition-transform">
                Switch to this Branch
              </button>
            )}
          </div>
        ))}
      </div>
    </div>
  );
}
