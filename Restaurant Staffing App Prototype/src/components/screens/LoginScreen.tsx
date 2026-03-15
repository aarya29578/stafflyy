import React, { useState, useContext } from 'react';
import { NavigationContext } from '../../App';
import { Phone } from 'lucide-react';

export default function LoginScreen() {
  const { navigate } = useContext(NavigationContext);
  const [phoneNumber, setPhoneNumber] = useState('');

  const handleContinue = () => {
    if (phoneNumber.length >= 10) {
      navigate('otp');
    }
  };

  return (
    <div className="h-full w-full bg-white flex flex-col p-6">
      <div className="flex-1 flex flex-col justify-center">
        <div className="mb-12">
          <h1 className="text-[#2D2D2D] text-3xl mb-2">
            Welcome Back
          </h1>
          <p className="text-gray-600">
            Enter your mobile number to continue
          </p>
        </div>

        {/* Phone Input */}
        <div className="mb-6">
          <label className="text-[#2D2D2D] text-sm mb-2 block">
            Mobile Number
          </label>
          <div className="flex items-center gap-3 bg-gray-50 border border-gray-200 rounded-2xl p-4">
            <Phone className="w-5 h-5 text-gray-400" />
            <span className="text-[#2D2D2D]">+1</span>
            <input
              type="tel"
              value={phoneNumber}
              onChange={(e) => setPhoneNumber(e.target.value.replace(/\D/g, '').slice(0, 10))}
              placeholder="(555) 123-4567"
              className="flex-1 bg-transparent outline-none text-[#2D2D2D]"
            />
          </div>
        </div>

        <p className="text-gray-500 text-sm">
          We'll send you a verification code to confirm your number
        </p>
      </div>

      {/* Continue Button */}
      <button
        onClick={handleContinue}
        disabled={phoneNumber.length < 10}
        className="w-full bg-[#BF5700] text-white py-4 rounded-2xl active:scale-95 transition-transform shadow-lg disabled:opacity-50 disabled:active:scale-100"
      >
        Continue
      </button>
    </div>
  );
}
