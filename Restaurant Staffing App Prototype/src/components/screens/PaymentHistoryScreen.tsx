import React, { useContext } from 'react';
import { NavigationContext } from '../../App';
import { ArrowLeft, CheckCircle, Clock } from 'lucide-react';

export default function PaymentHistoryScreen() {
  const { goBack } = useContext(NavigationContext);

  const payments = [
    {
      id: 1,
      worker: 'Maria Santos',
      avatar: 'MS',
      role: 'Server',
      date: 'Dec 24, 2024',
      amount: 108,
      status: 'Paid',
      hours: 6,
    },
    {
      id: 2,
      worker: 'James Wilson',
      avatar: 'JW',
      role: 'Chef',
      date: 'Dec 23, 2024',
      amount: 160,
      status: 'Paid',
      hours: 8,
    },
    {
      id: 3,
      worker: 'Sarah Johnson',
      avatar: 'SJ',
      role: 'Bartender',
      date: 'Dec 22, 2024',
      amount: 144,
      status: 'Paid',
      hours: 8,
    },
    {
      id: 4,
      worker: 'Michael Chen',
      avatar: 'MC',
      role: 'Kitchen Staff',
      date: 'Dec 21, 2024',
      amount: 120,
      status: 'Processing',
      hours: 8,
    },
    {
      id: 5,
      worker: 'Emily Brown',
      avatar: 'EB',
      role: 'Server',
      date: 'Dec 20, 2024',
      amount: 90,
      status: 'Paid',
      hours: 5,
    },
  ];

  const totalPaid = payments
    .filter(p => p.status === 'Paid')
    .reduce((sum, p) => sum + p.amount, 0);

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
            Payment History
          </h1>
        </div>

        {/* Total Summary */}
        <div className="bg-gradient-to-br from-[#BF5700] to-[#D67635] rounded-2xl p-6 text-white">
          <p className="text-white/80 mb-2">Total Paid This Month</p>
          <p className="text-4xl mb-1">${totalPaid.toLocaleString()}</p>
          <p className="text-white/80 text-sm">{payments.length} transactions</p>
        </div>
      </div>

      {/* Payments List */}
      <div className="flex-1 overflow-y-auto px-6 py-4 space-y-3">
        {payments.map((payment) => (
          <div
            key={payment.id}
            className="bg-white rounded-2xl p-4 border border-gray-200"
          >
            <div className="flex gap-4">
              <div className="w-12 h-12 bg-gradient-to-br from-[#BF5700] to-[#D67635] rounded-xl flex items-center justify-center text-white text-sm flex-shrink-0">
                {payment.avatar}
              </div>
              <div className="flex-1">
                <div className="flex items-start justify-between mb-2">
                  <div>
                    <h3 className="text-[#2D2D2D] mb-1">
                      {payment.worker}
                    </h3>
                    <p className="text-sm text-gray-600">{payment.role} • {payment.hours}h</p>
                  </div>
                  <div className="text-right">
                    <p className="text-[#2D2D2D] mb-1">
                      ${payment.amount}
                    </p>
                    {payment.status === 'Paid' ? (
                      <span className="inline-flex items-center gap-1 text-xs text-green-700 bg-green-50 px-2 py-1 rounded-full">
                        <CheckCircle className="w-3 h-3" />
                        Paid
                      </span>
                    ) : (
                      <span className="inline-flex items-center gap-1 text-xs text-[#BF5700] bg-[#FFF4ED] px-2 py-1 rounded-full">
                        <Clock className="w-3 h-3" />
                        Processing
                      </span>
                    )}
                  </div>
                </div>
                <p className="text-xs text-gray-500">{payment.date}</p>
              </div>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
