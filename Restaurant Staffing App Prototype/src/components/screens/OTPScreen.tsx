import React, { useState, useRef, useContext } from 'react';
import { NavigationContext } from '../../App';

export default function OTPScreen() {
  const { navigate } = useContext(NavigationContext);
  const [otp, setOtp] = useState(['', '', '', '', '', '']);
  const inputRefs = useRef<(HTMLInputElement | null)[]>([]);

  const handleChange = (index: number, value: string) => {
    if (value.length > 1) return;
    
    const newOtp = [...otp];
    newOtp[index] = value;
    setOtp(newOtp);

    // Auto-focus next input
    if (value && index < 5) {
      inputRefs.current[index + 1]?.focus();
    }
  };

  const handleKeyDown = (index: number, e: React.KeyboardEvent) => {
    if (e.key === 'Backspace' && !otp[index] && index > 0) {
      inputRefs.current[index - 1]?.focus();
    }
  };

  const handleVerify = () => {
    if (otp.every(digit => digit !== '')) {
      navigate('home');
    }
  };

  return (
    <div className="h-full w-full bg-white flex flex-col p-6">
      <div className="flex-1 flex flex-col justify-center">
        <div className="mb-12">
          <h1 className="text-[#2D2D2D] text-3xl mb-2">
            Enter Code
          </h1>
          <p className="text-gray-600">
            We've sent a 6-digit code to your phone
          </p>
        </div>

        {/* OTP Input */}
        <div className="flex justify-between gap-3 mb-8">
          {otp.map((digit, index) => (
            <input
              key={index}
              ref={(el) => (inputRefs.current[index] = el)}
              type="text"
              inputMode="numeric"
              maxLength={1}
              value={digit}
              onChange={(e) => handleChange(index, e.target.value)}
              onKeyDown={(e) => handleKeyDown(index, e)}
              className="w-12 h-14 bg-gray-50 border border-gray-200 rounded-xl text-center text-2xl text-[#2D2D2D] outline-none focus:border-[#BF5700] focus:bg-white transition-all"
            />
          ))}
        </div>

        <div className="text-center">
          <p className="text-gray-600 text-sm mb-2">
            Didn't receive the code?
          </p>
          <button className="text-[#BF5700]">
            Resend Code
          </button>
        </div>
      </div>

      {/* Verify Button */}
      <button
        onClick={handleVerify}
        disabled={otp.some(digit => digit === '')}
        className="w-full bg-[#BF5700] text-white py-4 rounded-2xl active:scale-95 transition-transform shadow-lg disabled:opacity-50 disabled:active:scale-100"
      >
        Verify & Continue
      </button>
    </div>
  );
}
