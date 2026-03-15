import { useState, useEffect } from 'react';
import { paymentsService } from '../services/payments.service';
import Table from '../components/Table';
import Modal from '../components/Modal';
import { formatDate, formatCurrency, capitalize } from '../utils/formatters';

const Payments = () => {
  const [activeTab, setActiveTab] = useState('pending');
  const [payoutsData, setPayoutsData] = useState({
    pending: [],
    completed: []
  });
  const [stats, setStats] = useState(null);
  const [loading, setLoading] = useState(true);
  const [selectedPayout, setSelectedPayout] = useState(null);
  const [showModal, setShowModal] = useState(false);

  useEffect(() => {
    loadPayments();
  }, []);

  const loadPayments = async () => {
    try {
      setLoading(true);
      const [pending, completed, paymentStats] = await Promise.all([
        paymentsService.getPendingPayouts(),
        paymentsService.getCompletedPayouts(),
        paymentsService.getPaymentStats()
      ]);
      setPayoutsData({ pending, completed });
      setStats(paymentStats);
    } catch (error) {
      console.error('Failed to load payments:', error);
    } finally {
      setLoading(false);
    }
  };

  const handleViewDetails = (payout) => {
    setSelectedPayout(payout);
    setShowModal(true);
  };

  const columns = [
    {
      key: 'workerId',
      label: 'Worker',
      sortable: true,
      render: (row) => <div className="font-medium">{row.workerName || row.workerId}</div>
    },
    {
      key: 'amount',
      label: 'Amount',
      render: (row) => <div className="font-bold text-primary">{formatCurrency(row.amount)}</div>
    },
    {
      key: 'accountNumber',
      label: 'Account',
      render: (row) => <div className="text-gray-600">****{row.accountNumber?.slice(-4) || 'N/A'}</div>
    },
    {
      key: 'status',
      label: 'Status',
      render: (row) => (
        <span className={`badge ${row.status === 'completed' ? 'bg-green-100 text-green-800' : 'bg-yellow-100 text-yellow-800'}`}>
          {capitalize(row.status)}
        </span>
      )
    },
    {
      key: 'createdAt',
      label: 'Date',
      render: (row) => <div className="text-gray-600">{formatDate(row.createdAt)}</div>
    }
  ];

  const actions = [
    { label: 'View', onClick: handleViewDetails, className: 'text-blue-600 hover:bg-blue-50 px-3 py-1 rounded transition' }
  ];

  const renderTabContent = (payouts) => (
    <Table columns={columns} data={payouts} onAction={actions} loading={loading} />
  );

  return (
    <div className="p-6 space-y-6">
      <div>
        <h1 className="text-3xl font-bold text-gray-900">Payments & Payouts</h1>
        <p className="text-gray-600 mt-2">Manage worker earnings and payouts</p>
      </div>

      {/* Stats Cards */}
      {stats && (
        <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
          <div className="stat-card">
            <p className="text-gray-600 text-sm font-medium">Pending Payouts</p>
            <p className="text-3xl font-bold text-primary mt-2">{stats.pendingPayouts}</p>
          </div>
          <div className="stat-card">
            <p className="text-gray-600 text-sm font-medium">Completed Payouts</p>
            <p className="text-3xl font-bold text-green-600 mt-2">{stats.completedPayouts}</p>
          </div>
          <div className="stat-card">
            <p className="text-gray-600 text-sm font-medium">Total Paid Out</p>
            <p className="text-3xl font-bold text-blue-600 mt-2">{formatCurrency(stats.totalPaidOut)}</p>
          </div>
        </div>
      )}

      {/* Tabs */}
      <div className="space-y-4">
        <div className="flex gap-4 border-b border-border">
          {['pending', 'completed'].map((tab) => (
            <button
              key={tab}
              onClick={() => setActiveTab(tab)}
              className={`px-4 py-3 font-medium transition ${
                activeTab === tab
                  ? 'border-b-2 border-primary text-primary'
                  : 'text-gray-600 hover:text-gray-900'
              }`}
            >
              {capitalize(tab)} ({payoutsData[tab].length})
            </button>
          ))}
        </div>

        {activeTab === 'pending' && renderTabContent(payoutsData.pending)}
        {activeTab === 'completed' && renderTabContent(payoutsData.completed)}
      </div>

      {/* Details Modal */}
      <Modal
        isOpen={showModal}
        title="Payout Details"
        onClose={() => setShowModal(false)}
        size="lg"
      >
        {selectedPayout && (
          <div className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <p className="text-sm text-gray-600 font-medium">Worker</p>
                <p className="text-lg font-semibold">{selectedPayout.workerName}</p>
              </div>
              <div>
                <p className="text-sm text-gray-600 font-medium">Amount</p>
                <p className="text-lg font-bold text-primary">{formatCurrency(selectedPayout.amount)}</p>
              </div>
              <div>
                <p className="text-sm text-gray-600 font-medium">Status</p>
                <p className="text-lg">{capitalize(selectedPayout.status)}</p>
              </div>
              <div>
                <p className="text-sm text-gray-600 font-medium">Method</p>
                <p className="text-lg">{selectedPayout.paymentMethod || 'Bank Transfer'}</p>
              </div>
            </div>
            <div className="grid grid-cols-2 gap-4">
              <div>
                <p className="text-sm text-gray-600 font-medium">Account Holder</p>
                <p className="text-lg">{selectedPayout.accountHolderName || 'N/A'}</p>
              </div>
              <div>
                <p className="text-sm text-gray-600 font-medium">Account Number</p>
                <p className="text-lg">****{selectedPayout.accountNumber?.slice(-4)}</p>
              </div>
            </div>
            <div className="grid grid-cols-2 gap-4">
              <div>
                <p className="text-sm text-gray-600 font-medium">Requested Date</p>
                <p>{formatDate(selectedPayout.createdAt)}</p>
              </div>
              {selectedPayout.completedAt && (
                <div>
                  <p className="text-sm text-gray-600 font-medium">Completed Date</p>
                  <p>{formatDate(selectedPayout.completedAt)}</p>
                </div>
              )}
            </div>
          </div>
        )}
      </Modal>
    </div>
  );
};

export default Payments;
