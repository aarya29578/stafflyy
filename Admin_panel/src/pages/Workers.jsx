import { useState, useEffect } from 'react';
import { usersService } from '../services/users.service';
import Table from '../components/Table';
import Modal from '../components/Modal';
import ConfirmDialog from '../components/ConfirmDialog';
import { formatDate, getStatusColor, capitalize } from '../utils/formatters';

const Workers = () => {
  const [workers, setWorkers] = useState([]);
  const [loading, setLoading] = useState(true);
  const [selectedWorker, setSelectedWorker] = useState(null);
  const [showModal, setShowModal] = useState(false);
  const [showConfirm, setShowConfirm] = useState(false);
  const [confirmAction, setConfirmAction] = useState(null);

  useEffect(() => {
    loadWorkers();
  }, []);

  const loadWorkers = async () => {
    try {
      setLoading(true);
      const data = await usersService.getAllWorkers();
      setWorkers(data);
    } catch (error) {
      console.error('Failed to load workers:', error);
    } finally {
      setLoading(false);
    }
  };

  const handleViewDetails = (worker) => {
    setSelectedWorker(worker);
    setShowModal(true);
  };

  const handleBlockWorker = (worker) => {
    setSelectedWorker(worker);
    setConfirmAction('block');
    setShowConfirm(true);
  };

  const confirmBlockWorker = async () => {
    if (selectedWorker) {
      try {
        const newStatus = selectedWorker.status === 'active' ? 'blocked' : 'active';
        await usersService.updateWorkerStatus(selectedWorker.id, newStatus);
        setShowConfirm(false);
        loadWorkers();
      } catch (error) {
        console.error('Failed to update worker:', error);
      }
    }
  };

  const columns = [
    {
      key: 'firstName',
      label: 'Name',
      sortable: true,
      render: (row) => <div className="font-medium">{row.firstName} {row.lastName}</div>
    },
    {
      key: 'email',
      label: 'Email',
      render: (row) => <div className="text-gray-600">{row.email}</div>
    },
    {
      key: 'phone',
      label: 'Phone',
      render: (row) => <div>{row.phone || 'N/A'}</div>
    },
    {
      key: 'status',
      label: 'Status',
      render: (row) => (
        <span className={`badge ${getStatusColor(row.status)}`}>
          {capitalize(row.status)}
        </span>
      )
    },
    {
      key: 'createdAt',
      label: 'Joined',
      render: (row) => <div className="text-gray-600">{formatDate(row.createdAt)}</div>
    }
  ];

  const actions = [
    { label: 'View', onClick: handleViewDetails, className: 'text-blue-600 hover:bg-blue-50 px-3 py-1 rounded transition' },
    { label: 'Block/Unblock', onClick: handleBlockWorker, className: 'text-red-600 hover:bg-red-50 px-3 py-1 rounded transition' }
  ];

  return (
    <div className="p-6 space-y-6">
      <div>
        <h1 className="text-3xl font-bold text-gray-900">Workers Management</h1>
        <p className="text-gray-600 mt-2">Manage all registered workers</p>
      </div>

      <Table columns={columns} data={workers} onAction={actions} loading={loading} />

      {/* Details Modal */}
      <Modal
        isOpen={showModal}
        title="Worker Details"
        onClose={() => setShowModal(false)}
        size="lg"
      >
        {selectedWorker && (
          <div className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <p className="text-sm text-gray-600 font-medium">First Name</p>
                <p className="text-lg font-semibold">{selectedWorker.firstName}</p>
              </div>
              <div>
                <p className="text-sm text-gray-600 font-medium">Last Name</p>
                <p className="text-lg font-semibold">{selectedWorker.lastName}</p>
              </div>
              <div>
                <p className="text-sm text-gray-600 font-medium">Email</p>
                <p className="text-lg">{selectedWorker.email}</p>
              </div>
              <div>
                <p className="text-sm text-gray-600 font-medium">Phone</p>
                <p className="text-lg">{selectedWorker.phone || 'N/A'}</p>
              </div>
              <div>
                <p className="text-sm text-gray-600 font-medium">Status</p>
                <span className={`badge ${getStatusColor(selectedWorker.status)}`}>
                  {capitalize(selectedWorker.status)}
                </span>
              </div>
              <div>
                <p className="text-sm text-gray-600 font-medium">City</p>
                <p className="text-lg">{selectedWorker.city || 'N/A'}</p>
              </div>
            </div>
            <div>
              <p className="text-sm text-gray-600 font-medium">Bio</p>
              <p>{selectedWorker.bio || 'No bio provided'}</p>
            </div>
            <div>
              <p className="text-sm text-gray-600 font-medium">Joined Date</p>
              <p>{formatDate(selectedWorker.createdAt)}</p>
            </div>
          </div>
        )}
      </Modal>

      {/* Confirm Dialog */}
      <ConfirmDialog
        isOpen={showConfirm}
        title="Confirm Action"
        message={`Are you sure you want to ${selectedWorker?.status === 'active' ? 'block' : 'unblock'} this worker?`}
        onConfirm={confirmBlockWorker}
        onCancel={() => setShowConfirm(false)}
        isDangerous={true}
      />
    </div>
  );
};

export default Workers;
