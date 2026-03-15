import React, { useState, useContext } from 'react';
import { NavigationContext } from '../../App';
import { ArrowLeft, Send } from 'lucide-react';

export default function ChatScreen() {
  const { goBack, screenData } = useContext(NavigationContext);
  const [message, setMessage] = useState('');

  const worker = screenData || { name: 'Maria Santos', avatar: 'MS' };

  const messages = [
    { id: 1, text: 'Hi! I saw your shift posting for this weekend.', sender: 'them', time: '10:23 AM' },
    { id: 2, text: 'Hello Maria! Yes, we need a server for Saturday evening.', sender: 'me', time: '10:25 AM' },
    { id: 3, text: 'Perfect! I have experience with busy weekend shifts. What time?', sender: 'them', time: '10:26 AM' },
    { id: 4, text: 'Shift is 5 PM to 11 PM. Does that work for you?', sender: 'me', time: '10:28 AM' },
    { id: 5, text: 'Yes, that works great! Looking forward to it.', sender: 'them', time: '10:30 AM' },
  ];

  const handleSend = () => {
    if (message.trim()) {
      setMessage('');
    }
  };

  return (
    <div className="h-full w-full bg-gray-50 flex flex-col">
      {/* Header */}
      <div className="bg-white px-6 pt-12 pb-4 border-b border-gray-200">
        <div className="flex items-center gap-4">
          <button
            onClick={goBack}
            className="w-10 h-10 flex items-center justify-center active:scale-95 transition-transform"
          >
            <ArrowLeft className="w-6 h-6 text-[#2D2D2D]" />
          </button>
          <div className="w-10 h-10 bg-gradient-to-br from-[#BF5700] to-[#D67635] rounded-full flex items-center justify-center text-white text-sm flex-shrink-0">
            {worker.avatar}
          </div>
          <div>
            <h2 className="text-[#2D2D2D]">
              {worker.name}
            </h2>
            <p className="text-xs text-green-600">Online</p>
          </div>
        </div>
      </div>

      {/* Messages */}
      <div className="flex-1 overflow-y-auto px-6 py-4 space-y-4">
        {messages.map((msg) => (
          <div
            key={msg.id}
            className={`flex ${msg.sender === 'me' ? 'justify-end' : 'justify-start'}`}
          >
            <div
              className={`max-w-[75%] rounded-2xl px-4 py-3 ${
                msg.sender === 'me'
                  ? 'bg-[#BF5700] text-white rounded-br-sm'
                  : 'bg-white border border-gray-200 text-[#2D2D2D] rounded-bl-sm'
              }`}
            >
              <p className="text-sm mb-1">{msg.text}</p>
              <p
                className={`text-xs ${
                  msg.sender === 'me' ? 'text-white/70' : 'text-gray-400'
                }`}
              >
                {msg.time}
              </p>
            </div>
          </div>
        ))}
      </div>

      {/* Input */}
      <div className="bg-white border-t border-gray-200 px-6 py-4">
        <div className="flex items-center gap-3">
          <input
            type="text"
            value={message}
            onChange={(e) => setMessage(e.target.value)}
            onKeyPress={(e) => e.key === 'Enter' && handleSend()}
            placeholder="Type a message..."
            className="flex-1 bg-gray-50 border border-gray-200 rounded-full px-4 py-3 outline-none focus:border-[#BF5700]"
          />
          <button
            onClick={handleSend}
            className="w-12 h-12 bg-[#BF5700] text-white rounded-full flex items-center justify-center active:scale-95 transition-transform"
          >
            <Send className="w-5 h-5" />
          </button>
        </div>
      </div>
    </div>
  );
}
