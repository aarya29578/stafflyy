import { useState, useEffect } from 'react';
import { trainingService } from '../services/training.service';
import Table from '../components/Table';
import Modal from '../components/Modal';
import { formatDate, getStatusColor, capitalize } from '../utils/formatters';

const Training = () => {
  const [trainings, setTrainings] = useState([]);
  const [loading, setLoading] = useState(true);
  const [selectedTraining, setSelectedTraining] = useState(null);
  const [showModal, setShowModal] = useState(false);
  const [showConfirm, setShowConfirm] = useState(false);
  const [confirmAction, setConfirmAction] = useState(null);
  const [rejectionReason, setRejectionReason] = useState('');

  useEffect(() => {
    loadTrainings();
  }, []);

  const loadTrainings = async () => {
    try {
      setLoading(true);
      const data = await trainingService.getPendingTraining();
      setTrainings(data);
    } catch (error) {
      console.error('Failed to load trainings:', error);
    } finally {
      setLoading(false);
    }
  };

  const handleViewDetails = (training) => {
    setSelectedTraining(training);
    setShowModal(true);
  };

  const handleApprove = (training) => {
    setSelectedTraining(training);
    setConfirmAction('approve');
    setShowConfirm(true);
  };

  const handleReject = (training) => {
    setSelectedTraining(training);
    setConfirmAction('reject');
    setRejectionReason('');
    setShowConfirm(true);
  };

  const confirmAction_exec = async () => {
    if (!selectedTraining) return;

    try {
      if (confirmAction === 'approve') {
        await trainingService.approveTraining(selectedTraining.id, selectedTraining.workerId);
      } else if (confirmAction === 'reject') {
        if (!rejectionReason.trim()) {
          alert('Please provide a rejection reason');
          return;
        }
        await trainingService.rejectTraining(selectedTraining.id, selectedTraining.workerId, rejectionReason);
      }
      setShowConfirm(false);
      setRejectionReason('');
      loadTrainings();
    } catch (error) {
      console.error('Failed to process training:', error);
    }
  };

  const columns = [
    {
      key: 'workerName',
      label: 'Worker',
      sortable: true,
      render: (row) => <div className="font-medium">{row.workerName || 'Unknown'}</div>
    },
    {
      key: 'trainingModule',
      label: 'Training Module',
      render: (row) => <div className="text-gray-600">{row.trainingModule || 'N/A'}</div>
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
      key: 'submittedAt',
      label: 'Submitted',
      render: (row) => <div className="text-gray-600">{formatDate(row.submittedAt)}</div>
    }
  ];

  const actions = [
    { label: 'View', onClick: handleViewDetails, className: 'text-blue-600 hover:bg-blue-50 px-3 py-1 rounded transition' },
    { label: 'Approve', onClick: handleApprove, className: 'text-green-600 hover:bg-green-50 px-3 py-1 rounded transition' },
    { label: 'Reject', onClick: handleReject, className: 'text-red-600 hover:bg-red-50 px-3 py-1 rounded transition' }
  ];

  return (
    <div className="p-6 space-y-6">
      <div>
        <h1 className="text-3xl font-bold text-gray-900">Training Approval</h1>
        <p className="text-gray-600 mt-2">Review and approve worker training completions</p>
      </div>

      <Table columns={columns} data={trainings} onAction={actions} loading={loading} />

      {/* Details Modal */}
      <Modal
        isOpen={showModal}
        title="Training Submission Details"
        onClose={() => setShowModal(false)}
        size="lg"
      >
        {selectedTraining && (
          <div className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <p className="text-sm text-gray-600 font-medium">Worker</p>
                <p className="text-lg font-semibold">{selectedTraining.workerName}</p>
              </div>
              <div>
                <p className="text-sm text-gray-600 font-medium">Training Module</p>
                <p className="text-lg">{selectedTraining.trainingModule}</p>
              </div>
              <div>
                <p className="text-sm text-gray-600 font-medium">Status</p>
                <span className={`badge ${getStatusColor(selectedTraining.status)}`}>
                  {capitalize(selectedTraining.status)}
                </span>
              </div>
              <div>
                <p className="text-sm text-gray-600 font-medium">Score</p>
                <p className="text-lg">{selectedTraining.score || 'N/A'}%</p>
              </div>
            </div>
            <div>
              <p className="text-sm text-gray-600 font-medium">Submitted Date</p>
              <p>{formatDate(selectedTraining.submittedAt)}</p>
            </div>
            <div className="p-4 bg-blue-50 rounded-lg">
              <p className="text-sm text-blue-900">Certificate or proof would be displayed here</p>
            </div>
          </div>
        )}
      </Modal>

      {/* Confirmation Dialog */}
      <Modal
        isOpen={showConfirm}
        title={confirmAction === 'approve' ? 'Approve Training' : 'Reject Training'}
        onClose={() => setShowConfirm(false)}
        size="md"
        actions={[
          {
            label: 'Cancel',
            onClick: () => setShowConfirm(false),
            className: 'btn-outline'
          },
          {
            label: confirmAction === 'approve' ? 'Approve' : 'Reject',
            onClick: confirmAction_exec,
            className: confirmAction === 'approve' ? 'btn-success' : 'btn-danger'
          }
        ]}
      >
        {confirmAction === 'reject' ? (
          <div className="space-y-4">
            <p className="text-gray-700">Please provide a reason for rejection:</p>
            <textarea
              value={rejectionReason}
              onChange={(e) => setRejectionReason(e.target.value)}
              placeholder="Reason for rejection..."
              className="input-field"
              rows="4"
            />
          </div>
        ) : (
          <p className="text-gray-700">Are you sure you want to approve this training completion?</p>
        )}
      </Modal>
    </div>
  );
};

export default Training;
