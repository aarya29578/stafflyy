import { useState, useEffect } from 'react';
import { disputeService } from '../services/dispute.service';
import Table from '../components/Table';
import Modal from '../components/Modal';
import { formatDate, capitalize } from '../utils/formatters';

const Disputes = () => {
  const [disputes, setDisputes] = useState([]);
  const [loading, setLoading] = useState(true);
  const [selectedDispute, setSelectedDispute] = useState(null);
  const [showModal, setShowModal] = useState(false);
  const [showResolve, setShowResolve] = useState(false);
  const [resolution, setResolution] = useState('');
  const [winner, setWinner] = useState('');

  useEffect(() => {
    loadDisputes();
  }, []);

  const loadDisputes = async () => {
    try {
      setLoading(true);
      const data = await disputeService.getAllDisputes();
      setDisputes(data);
    } catch (error) {
      console.error('Failed to load disputes:', error);
    } finally {
      setLoading(false);
    }
  };

  const handleViewDetails = (dispute) => {
    setSelectedDispute(dispute);
    setShowModal(true);
  };

  const handleResolve = (dispute) => {
    setSelectedDispute(dispute);
    setResolution('');
    setWinner('');
    setShowResolve(true);
  };

  const confirmResolve = async () => {
    if (!selectedDispute || !resolution.trim() || !winner) {
      alert('Please fill all fields');
      return;
    }

    try {
      await disputeService.resolveDispute(selectedDispute.id, resolution, winner);
      setShowResolve(false);
      loadDisputes();
    } catch (error) {
      console.error('Failed to resolve dispute:', error);
    }
  };

  const columns = [
    {
      key: 'workerId',
      label: 'Worker',
      sortable: true,
      render: (row) => <div className="font-medium">{row.workerName || row.workerId}</div>
    },
    {
      key: 'restaurantId',
      label: 'Restaurant',
      render: (row) => <div className="text-gray-600">{row.restaurantName || row.restaurantId}</div>
    },
    {
      key: 'reason',
      label: 'Reason',
      render: (row) => <div className="text-gray-600">{row.reason || 'N/A'}</div>
    },
    {
      key: 'createdAt',
      label: 'Reported',
      render: (row) => <div className="text-gray-600">{formatDate(row.createdAt)}</div>
    }
  ];

  const actions = [
    { label: 'View', onClick: handleViewDetails, className: 'text-blue-600 hover:bg-blue-50 px-3 py-1 rounded transition' },
    { label: 'Resolve', onClick: handleResolve, className: 'text-orange-600 hover:bg-orange-50 px-3 py-1 rounded transition' }
  ];

  return (
    <div className="p-6 space-y-6">
      <div>
        <h1 className="text-3xl font-bold text-gray-900">Disputes Management</h1>
        <p className="text-gray-600 mt-2">Review and resolve worker vs restaurant disputes</p>
      </div>

      <Table columns={columns} data={disputes} onAction={actions} loading={loading} />

      {/* Details Modal */}
      <Modal
        isOpen={showModal}
        title="Dispute Details"
        onClose={() => setShowModal(false)}
        size="lg"
      >
        {selectedDispute && (
          <div className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <p className="text-sm text-gray-600 font-medium">Worker</p>
                <p className="text-lg font-semibold">{selectedDispute.workerName}</p>
              </div>
              <div>
                <p className="text-sm text-gray-600 font-medium">Restaurant</p>
                <p className="text-lg font-semibold">{selectedDispute.restaurantName}</p>
              </div>
              <div>
                <p className="text-sm text-gray-600 font-medium">Status</p>
                <p className="text-lg">{capitalize(selectedDispute.status)}</p>
              </div>
              <div>
                <p className="text-sm text-gray-600 font-medium">Reported Date</p>
                <p className="text-lg">{formatDate(selectedDispute.createdAt)}</p>
              </div>
            </div>
            <div>
              <p className="text-sm text-gray-600 font-medium">Reason</p>
              <p className="text-gray-700">{selectedDispute.reason}</p>
            </div>
            <div>
              <p className="text-sm text-gray-600 font-medium">Description</p>
              <p className="text-gray-700">{selectedDispute.description || 'No additional details'}</p>
            </div>
          </div>
        )}
      </Modal>

      {/* Resolve Modal */}
      <Modal
        isOpen={showResolve}
        title="Resolve Dispute"
        onClose={() => setShowResolve(false)}
        size="lg"
        actions={[
          {
            label: 'Cancel',
            onClick: () => setShowResolve(false),
            className: 'btn-outline'
          },
          {
            label: 'Resolve',
            onClick: confirmResolve,
            className: 'btn-primary'
          }
        ]}
      >
        <div className="space-y-4">
          <div>
            <label className="block text-sm font-medium text-gray-700 mb-2">
              Winner
            </label>
            <select
              value={winner}
              onChange={(e) => setWinner(e.target.value)}
              className="input-field"
            >
              <option value="">Select winner...</option>
              <option value="worker">Worker</option>
              <option value="restaurant">Restaurant</option>
              <option value="mutual">Mutual Settlement</option>
            </select>
          </div>

          <div>
            <label className="block text-sm font-medium text-gray-700 mb-2">
              Resolution
            </label>
            <textarea
              value={resolution}
              onChange={(e) => setResolution(e.target.value)}
              placeholder="Describe the resolution..."
              className="input-field"
              rows="4"
            />
          </div>
        </div>
      </Modal>
    </div>
  );
};

export default Disputes;
