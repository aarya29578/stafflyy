import React, { useContext } from 'react';
import { NavigationContext } from '../../App';
import { ArrowLeft, Star, MapPin, Award, MessageCircle, Heart, Phone } from 'lucide-react';

export default function WorkerProfileScreen() {
  const { navigate, goBack, screenData } = useContext(NavigationContext);

  const worker = screenData || {
    name: 'Maria Santos',
    role: 'Server',
    rating: 4.9,
    completedShifts: 127,
    location: '2.3 mi away',
    avatar: 'MS',
  };

  const badges = [
    { name: 'KYC Verified', color: 'bg-green-50 text-green-700' },
    { name: 'Top Rated', color: 'bg-blue-50 text-blue-700' },
    { name: 'Reliable', color: 'bg-purple-50 text-purple-700' },
    { name: 'Food Safety Certified', color: 'bg-[#FFF4ED] text-[#BF5700]' },
  ];

  const skills = [
    'Table Service',
    'POS Systems',
    'Wine Knowledge',
    'Multi-tasking',
    'Customer Service',
    'Conflict Resolution',
  ];

  const reviews = [
    {
      id: 1,
      restaurant: "Joe's Italian Kitchen",
      rating: 5,
      date: 'Dec 20, 2024',
      comment: 'Outstanding service! Very professional and friendly with customers.',
    },
    {
      id: 2,
      restaurant: 'The Garden Bistro',
      rating: 5,
      date: 'Dec 15, 2024',
      comment: 'Arrived on time and handled busy evening shift perfectly.',
    },
    {
      id: 3,
      restaurant: 'Sunset Grill',
      rating: 4,
      date: 'Dec 10, 2024',
      comment: 'Great worker, would hire again!',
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
            Worker Profile
          </h1>
        </div>

        {/* Profile Header */}
        <div className="flex gap-4 mb-6">
          <div className="w-20 h-20 bg-gradient-to-br from-[#BF5700] to-[#D67635] rounded-2xl flex items-center justify-center text-white text-2xl flex-shrink-0">
            {worker.avatar}
          </div>
          <div className="flex-1">
            <h2 className="text-[#2D2D2D] text-xl mb-1">
              {worker.name}
            </h2>
            <p className="text-gray-600 mb-2">{worker.role}</p>
            <div className="flex items-center gap-4 text-sm">
              <span className="flex items-center gap-1">
                <Star className="w-4 h-4 text-yellow-500 fill-yellow-500" />
                <span className="text-[#2D2D2D]">{worker.rating}</span>
                <span className="text-gray-500">(89 reviews)</span>
              </span>
            </div>
          </div>
        </div>

        {/* Stats */}
        <div className="grid grid-cols-3 gap-3 mb-6">
          <div className="bg-gray-50 rounded-xl p-3 text-center">
            <p className="text-2xl text-[#2D2D2D] mb-1">{worker.completedShifts}</p>
            <p className="text-xs text-gray-600">Shifts</p>
          </div>
          <div className="bg-gray-50 rounded-xl p-3 text-center">
            <p className="text-2xl text-[#2D2D2D] mb-1">98%</p>
            <p className="text-xs text-gray-600">On Time</p>
          </div>
          <div className="bg-gray-50 rounded-xl p-3 text-center">
            <p className="text-2xl text-[#2D2D2D] mb-1">2.3mi</p>
            <p className="text-xs text-gray-600">Away</p>
          </div>
        </div>

        {/* Action Buttons */}
        <div className="grid grid-cols-3 gap-3">
          <button
            onClick={() => navigate('chat', worker)}
            className="bg-[#BF5700] text-white py-3 rounded-xl flex flex-col items-center justify-center gap-1 active:scale-95 transition-transform"
          >
            <MessageCircle className="w-5 h-5" />
            <span className="text-xs">Chat</span>
          </button>
          <button className="bg-gray-100 text-[#2D2D2D] py-3 rounded-xl flex flex-col items-center justify-center gap-1 active:scale-95 transition-transform">
            <Phone className="w-5 h-5" />
            <span className="text-xs">Call</span>
          </button>
          <button className="bg-gray-100 text-[#2D2D2D] py-3 rounded-xl flex flex-col items-center justify-center gap-1 active:scale-95 transition-transform">
            <Heart className="w-5 h-5" />
            <span className="text-xs">Save</span>
          </button>
        </div>
      </div>

      {/* Content */}
      <div className="flex-1 overflow-y-auto px-6 py-4 space-y-6">
        {/* Badges */}
        <div>
          <h3 className="text-[#2D2D2D] mb-3">
            Certifications & Badges
          </h3>
          <div className="flex flex-wrap gap-2">
            {badges.map((badge, index) => (
              <span
                key={index}
                className={`text-sm ${badge.color} px-3 py-2 rounded-xl flex items-center gap-1`}
              >
                <Award className="w-4 h-4" />
                {badge.name}
              </span>
            ))}
          </div>
        </div>

        {/* Skills */}
        <div>
          <h3 className="text-[#2D2D2D] mb-3">
            Skills
          </h3>
          <div className="flex flex-wrap gap-2">
            {skills.map((skill, index) => (
              <span
                key={index}
                className="text-sm bg-white border border-gray-200 text-[#2D2D2D] px-3 py-2 rounded-xl"
              >
                {skill}
              </span>
            ))}
          </div>
        </div>

        {/* Reviews */}
        <div>
          <h3 className="text-[#2D2D2D] mb-3">
            Recent Reviews
          </h3>
          <div className="space-y-3">
            {reviews.map((review) => (
              <div key={review.id} className="bg-white rounded-2xl p-4 border border-gray-200">
                <div className="flex items-center justify-between mb-2">
                  <p className="text-[#2D2D2D]">
                    {review.restaurant}
                  </p>
                  <div className="flex items-center gap-1">
                    {[...Array(review.rating)].map((_, i) => (
                      <Star key={i} className="w-3 h-3 text-yellow-500 fill-yellow-500" />
                    ))}
                  </div>
                </div>
                <p className="text-sm text-gray-600 mb-2">{review.comment}</p>
                <p className="text-xs text-gray-400">{review.date}</p>
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
}
