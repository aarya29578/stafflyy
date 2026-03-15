import React, { useState, useContext } from 'react';
import { NavigationContext } from '../../App';
import { ArrowLeft, Star, CheckCircle } from 'lucide-react';

export default function PaymentReleaseScreen() {
  const { navigate, goBack, screenData } = useContext(NavigationContext);
  const [rating, setRating] = useState(0);
  const [feedback, setFeedback] = useState('');

  const shift = screenData || {
    role: 'Server',
    worker: 'Maria Santos',
    avatar: 'MS',
    time: '5:00 PM - 11:00 PM',
    payRate: '$18/hr',
  };

  const hours = 6;
  const totalAmount = 108;

  const handleConfirm = () => {
    navigate('payment-history');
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
          Complete Shift
        </h1>
      </div>

      {/* Content */}
      <div className="flex-1 overflow-y-auto px-6 py-4">
        {/* Shift Summary */}
        <div className="bg-white rounded-2xl p-6 border border-gray-200 mb-6">
          <div className="flex items-center gap-4 mb-6 pb-6 border-b border-gray-100">
            <div className="w-16 h-16 bg-gradient-to-br from-[#BF5700] to-[#D67635] rounded-2xl flex items-center justify-center text-white">
              {shift.avatar}
            </div>
            <div>
              <h3 className="text-[#2D2D2D] mb-1">
                {shift.worker}
              </h3>
              <p className="text-gray-600">{shift.role}</p>
            </div>
          </div>

          <div className="space-y-3">
            <div className="flex justify-between">
              <span className="text-gray-600">Duration</span>
              <span className="text-[#2D2D2D]">{hours} hours</span>
            </div>
            <div className="flex justify-between">
              <span className="text-gray-600">Rate</span>
              <span className="text-[#2D2D2D]">{shift.payRate}</span>
            </div>
            <div className="flex justify-between pt-3 border-t border-gray-200">
              <span className="text-[#2D2D2D]">Total Amount</span>
              <span className="text-[#BF5700] text-xl">${totalAmount}.00</span>
            </div>
          </div>
        </div>

        {/* Rating */}
        <div className="bg-white rounded-2xl p-6 border border-gray-200 mb-6">
          <h3 className="text-[#2D2D2D] mb-4">
            Rate Worker Performance
          </h3>
          <div className="flex justify-center gap-3 mb-4">
            {[1, 2, 3, 4, 5].map((star) => (
              <button
                key={star}
                onClick={() => setRating(star)}
                className="active:scale-95 transition-transform"
              >
                <Star
                  className={`w-10 h-10 ${
                    star <= rating
                      ? 'text-yellow-500 fill-yellow-500'
                      : 'text-gray-300'
                  }`}
                />
              </button>
            ))}
          </div>
          <textarea
            value={feedback}
            onChange={(e) => setFeedback(e.target.value)}
            placeholder="Share your experience (optional)"
            rows={3}
            className="w-full bg-gray-50 border border-gray-200 rounded-xl p-4 outline-none focus:border-[#BF5700] text-[#2D2D2D] resize-none"
          />
        </div>

        {/* Success Message */}
        <div className="bg-green-50 border border-green-200 rounded-2xl p-4 flex items-start gap-3">
          <CheckCircle className="w-5 h-5 text-green-600 flex-shrink-0 mt-0.5" />
          <div>
            <p className="text-green-900 mb-1">
              Payment will be processed
            </p>
            <p className="text-sm text-green-700">
              The worker will receive payment within 24 hours
            </p>
          </div>
        </div>
      </div>

      {/* Confirm Button */}
      <div className="bg-white border-t border-gray-200 px-6 py-4">
        <button
          onClick={handleConfirm}
          disabled={rating === 0}
          className="w-full bg-[#BF5700] text-white py-4 rounded-2xl active:scale-95 transition-transform shadow-lg disabled:opacity-50 disabled:active:scale-100"
        >
          Confirm & Release Payment
        </button>
      </div>
    </div>
  );
}
