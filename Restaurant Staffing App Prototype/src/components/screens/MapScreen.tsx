import React, { useContext } from 'react';
import { NavigationContext } from '../../App';
import { ArrowLeft, MapPin, Navigation } from 'lucide-react';

export default function MapScreen() {
  const { goBack, navigate } = useContext(NavigationContext);

  const nearbyWorkers = [
    { id: 1, name: 'Maria S.', role: 'Server', distance: '1.2 mi', rating: 4.9, available: true },
    { id: 2, name: 'James W.', role: 'Chef', distance: '1.8 mi', rating: 4.8, available: true },
    { id: 3, name: 'Sarah J.', role: 'Bartender', distance: '2.3 mi', rating: 4.7, available: false },
  ];

  return (
    <div className="h-full w-full bg-gray-50 flex flex-col">
      {/* Header */}
      <div className="absolute top-0 left-0 right-0 z-10 bg-white/95 backdrop-blur px-6 pt-12 pb-4">
        <div className="flex items-center gap-4">
          <button
            onClick={goBack}
            className="w-10 h-10 flex items-center justify-center bg-white rounded-xl shadow-md active:scale-95 transition-transform"
          >
            <ArrowLeft className="w-6 h-6 text-[#2D2D2D]" />
          </button>
          <h1 className="text-[#2D2D2D] text-2xl">
            Find Nearby Workers
          </h1>
        </div>
      </div>

      {/* Map Placeholder */}
      <div className="flex-1 bg-gradient-to-br from-gray-100 to-gray-200 relative">
        {/* Map grid pattern */}
        <div className="absolute inset-0 opacity-10">
          <div className="grid grid-cols-8 h-full">
            {[...Array(64)].map((_, i) => (
              <div key={i} className="border border-gray-400" />
            ))}
          </div>
        </div>

        {/* Location marker (restaurant) */}
        <div className="absolute top-1/2 left-1/2 transform -translate-x-1/2 -translate-y-1/2">
          <div className="relative">
            <div className="w-16 h-16 bg-[#BF5700] rounded-full flex items-center justify-center shadow-lg animate-pulse">
              <MapPin className="w-8 h-8 text-white" />
            </div>
            <div className="absolute -bottom-8 left-1/2 transform -translate-x-1/2 whitespace-nowrap">
              <span className="bg-white px-3 py-1 rounded-full text-xs text-[#2D2D2D] shadow-md">
                Your Location
              </span>
            </div>
          </div>
        </div>

        {/* Worker markers */}
        <div className="absolute top-1/4 left-1/4 w-4 h-4 bg-green-500 rounded-full shadow-lg border-2 border-white" />
        <div className="absolute top-1/3 right-1/4 w-4 h-4 bg-green-500 rounded-full shadow-lg border-2 border-white" />
        <div className="absolute bottom-1/3 left-1/3 w-4 h-4 bg-gray-400 rounded-full shadow-lg border-2 border-white" />

        {/* Navigation Button */}
        <button className="absolute top-24 right-6 w-12 h-12 bg-white rounded-xl shadow-lg flex items-center justify-center active:scale-95 transition-transform">
          <Navigation className="w-5 h-5 text-[#BF5700]" />
        </button>
      </div>

      {/* Bottom Sheet */}
      <div className="bg-white rounded-t-3xl p-6 max-h-[40%] overflow-y-auto shadow-2xl">
        <div className="w-12 h-1 bg-gray-300 rounded-full mx-auto mb-6" />
        <h2 className="text-[#2D2D2D] mb-4">
          Available Nearby ({nearbyWorkers.filter(w => w.available).length})
        </h2>
        <div className="space-y-3">
          {nearbyWorkers.map((worker) => (
            <div
              key={worker.id}
              onClick={() => navigate('worker-profile', { name: worker.name, role: worker.role, avatar: worker.name.split(' ').map(n => n[0]).join('') })}
              className="flex items-center justify-between p-4 bg-gray-50 rounded-2xl active:scale-95 transition-transform cursor-pointer"
            >
              <div className="flex items-center gap-3">
                <div className="w-12 h-12 bg-gradient-to-br from-[#BF5700] to-[#D67635] rounded-xl flex items-center justify-center text-white text-sm">
                  {worker.name.split(' ').map(n => n[0]).join('')}
                </div>
                <div>
                  <p className="text-[#2D2D2D]">{worker.name}</p>
                  <p className="text-sm text-gray-600">{worker.role}</p>
                </div>
              </div>
              <div className="text-right">
                <p className="text-sm text-[#2D2D2D] mb-1">⭐ {worker.rating}</p>
                <p className="text-xs text-gray-600">{worker.distance}</p>
                {worker.available ? (
                  <span className="text-xs text-green-600">Available</span>
                ) : (
                  <span className="text-xs text-gray-400">Busy</span>
                )}
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
