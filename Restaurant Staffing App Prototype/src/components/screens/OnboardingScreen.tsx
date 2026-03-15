import React, { useState, useContext } from 'react';
import { motion, AnimatePresence } from 'motion/react';
import { NavigationContext } from '../../App';
import { Users, Clock, TrendingUp } from 'lucide-react';

const slides = [
  {
    icon: Users,
    title: 'Find Quality Staff',
    description: 'Access verified hospitality workers ready to fill your shifts instantly',
  },
  {
    icon: Clock,
    title: 'Post Shifts in Seconds',
    description: 'Create and publish shift requirements with just a few taps',
  },
  {
    icon: TrendingUp,
    title: 'Track & Manage',
    description: 'Monitor performance, manage payments, and build your dream team',
  },
];

export default function OnboardingScreen() {
  const { navigate } = useContext(NavigationContext);
  const [currentSlide, setCurrentSlide] = useState(0);

  const handleNext = () => {
    if (currentSlide < slides.length - 1) {
      setCurrentSlide(currentSlide + 1);
    } else {
      navigate('permissions');
    }
  };

  const handleSkip = () => {
    navigate('permissions');
  };

  return (
    <div className="h-full w-full bg-white flex flex-col">
      {/* Skip Button */}
      <div className="flex justify-end p-6">
        <button
          onClick={handleSkip}
          className="text-gray-500 px-4 py-2"
        >
          Skip
        </button>
      </div>

      {/* Slides */}
      <div className="flex-1 flex flex-col items-center justify-center px-8">
        <AnimatePresence mode="wait">
          <motion.div
            key={currentSlide}
            initial={{ opacity: 0, x: 100 }}
            animate={{ opacity: 1, x: 0 }}
            exit={{ opacity: 0, x: -100 }}
            transition={{ duration: 0.3 }}
            className="flex flex-col items-center text-center"
          >
            <div className="w-32 h-32 bg-gradient-to-br from-[#BF5700] to-[#D67635] rounded-full flex items-center justify-center mb-12 shadow-lg">
              {React.createElement(slides[currentSlide].icon, {
                className: 'w-16 h-16 text-white',
              })}
            </div>
            <h2 className="text-[#2D2D2D] text-2xl mb-4">
              {slides[currentSlide].title}
            </h2>
            <p className="text-gray-600 leading-relaxed">
              {slides[currentSlide].description}
            </p>
          </motion.div>
        </AnimatePresence>
      </div>

      {/* Progress Indicators */}
      <div className="flex justify-center gap-2 mb-8">
        {slides.map((_, index) => (
          <div
            key={index}
            className={`h-2 rounded-full transition-all duration-300 ${
              index === currentSlide
                ? 'w-8 bg-[#BF5700]'
                : 'w-2 bg-gray-300'
            }`}
          />
        ))}
      </div>

      {/* Continue Button */}
      <div className="px-6 pb-8">
        <button
          onClick={handleNext}
          className="w-full bg-[#BF5700] text-white py-4 rounded-2xl active:scale-95 transition-transform shadow-lg"
        >
          {currentSlide === slides.length - 1 ? 'Get Started' : 'Continue'}
        </button>
      </div>
    </div>
  );
}
