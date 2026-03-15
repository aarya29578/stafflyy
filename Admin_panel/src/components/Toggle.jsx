import React from 'react';

const Toggle = ({ options, selected, onChange }) => {
  return (
    <div className="flex gap-2 bg-gray-100 p-1 rounded-lg w-fit">
      {options.map(option => (
        <button
          key={option.value}
          onClick={() => onChange(option.value)}
          className={`px-6 py-2.5 rounded-md font-medium transition-all duration-200 ${
            selected === option.value
              ? 'bg-white text-blue-600 shadow-md'
              : 'bg-transparent text-gray-600 hover:text-gray-900'
          }`}
        >
          {option.label}
        </button>
      ))}
    </div>
  );
};

export default Toggle;
