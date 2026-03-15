import React, { useState, useContext } from 'react';
import { NavigationContext } from '../../App';
import { ArrowLeft, Clock, MapPin, DollarSign, Users, FileText } from 'lucide-react';

export default function PostShiftScreen() {
  const { navigate, goBack } = useContext(NavigationContext);
  const [formData, setFormData] = useState({
    role: '',
    date: '',
    startTime: '',
    endTime: '',
    location: '',
    payRate: '',
    positions: '1',
    requirements: '',
  });

  const handleSubmit = () => {
    navigate('applications');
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
          Post New Shift
        </h1>
      </div>

      {/* Form */}
      <div className="flex-1 overflow-y-auto px-6 py-4 pb-24">
        {/* Role */}
        <div className="mb-4">
          <label className="text-[#2D2D2D] text-sm mb-2 block">Role</label>
          <select
            value={formData.role}
            onChange={(e) => setFormData({ ...formData, role: e.target.value })}
            className="w-full bg-white border border-gray-200 rounded-2xl p-4 text-[#2D2D2D] outline-none focus:border-[#BF5700]"
          >
            <option value="">Select role</option>
            <option value="server">Server</option>
            <option value="chef">Chef</option>
            <option value="bartender">Bartender</option>
            <option value="kitchen-staff">Kitchen Staff</option>
            <option value="host">Host/Hostess</option>
          </select>
        </div>

        {/* Date */}
        <div className="mb-4">
          <label className="text-[#2D2D2D] text-sm mb-2 block">Date</label>
          <input
            type="date"
            value={formData.date}
            onChange={(e) => setFormData({ ...formData, date: e.target.value })}
            className="w-full bg-white border border-gray-200 rounded-2xl p-4 text-[#2D2D2D] outline-none focus:border-[#BF5700]"
          />
        </div>

        {/* Time */}
        <div className="grid grid-cols-2 gap-3 mb-4">
          <div>
            <label className="text-[#2D2D2D] text-sm mb-2 block">Start Time</label>
            <input
              type="time"
              value={formData.startTime}
              onChange={(e) => setFormData({ ...formData, startTime: e.target.value })}
              className="w-full bg-white border border-gray-200 rounded-2xl p-4 text-[#2D2D2D] outline-none focus:border-[#BF5700]"
            />
          </div>
          <div>
            <label className="text-[#2D2D2D] text-sm mb-2 block">End Time</label>
            <input
              type="time"
              value={formData.endTime}
              onChange={(e) => setFormData({ ...formData, endTime: e.target.value })}
              className="w-full bg-white border border-gray-200 rounded-2xl p-4 text-[#2D2D2D] outline-none focus:border-[#BF5700]"
            />
          </div>
        </div>

        {/* Location */}
        <div className="mb-4">
          <label className="text-[#2D2D2D] text-sm mb-2 block">Location</label>
          <div className="flex items-center gap-3 bg-white border border-gray-200 rounded-2xl p-4">
            <MapPin className="w-5 h-5 text-gray-400" />
            <input
              type="text"
              value={formData.location}
              onChange={(e) => setFormData({ ...formData, location: e.target.value })}
              placeholder="Restaurant address"
              className="flex-1 bg-transparent outline-none text-[#2D2D2D]"
            />
          </div>
        </div>

        {/* Pay Rate */}
        <div className="mb-4">
          <label className="text-[#2D2D2D] text-sm mb-2 block">Pay Rate</label>
          <div className="flex items-center gap-3 bg-white border border-gray-200 rounded-2xl p-4">
            <DollarSign className="w-5 h-5 text-gray-400" />
            <input
              type="text"
              value={formData.payRate}
              onChange={(e) => setFormData({ ...formData, payRate: e.target.value })}
              placeholder="Per hour"
              className="flex-1 bg-transparent outline-none text-[#2D2D2D]"
            />
          </div>
        </div>

        {/* Number of Positions */}
        <div className="mb-4">
          <label className="text-[#2D2D2D] text-sm mb-2 block">Number of Positions</label>
          <div className="flex items-center gap-3 bg-white border border-gray-200 rounded-2xl p-4">
            <Users className="w-5 h-5 text-gray-400" />
            <input
              type="number"
              value={formData.positions}
              onChange={(e) => setFormData({ ...formData, positions: e.target.value })}
              min="1"
              className="flex-1 bg-transparent outline-none text-[#2D2D2D]"
            />
          </div>
        </div>

        {/* Requirements */}
        <div className="mb-4">
          <label className="text-[#2D2D2D] text-sm mb-2 block">Requirements & Notes</label>
          <div className="flex items-start gap-3 bg-white border border-gray-200 rounded-2xl p-4">
            <FileText className="w-5 h-5 text-gray-400 mt-1" />
            <textarea
              value={formData.requirements}
              onChange={(e) => setFormData({ ...formData, requirements: e.target.value })}
              placeholder="Experience level, special skills, dress code..."
              rows={4}
              className="flex-1 bg-transparent outline-none text-[#2D2D2D] resize-none"
            />
          </div>
        </div>
      </div>

      {/* Post Button */}
      <div className="bg-white border-t border-gray-200 px-6 py-4">
        <button
          onClick={handleSubmit}
          className="w-full bg-[#BF5700] text-white py-4 rounded-2xl active:scale-95 transition-transform shadow-lg"
        >
          Post Shift
        </button>
      </div>
    </div>
  );
}
