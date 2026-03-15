import { useState, useEffect } from 'react';
import { collection, query, where, onSnapshot, doc, updateDoc, serverTimestamp } from 'firebase/firestore';
import { db } from '../services/firebase';
import { formatDate } from '../utils/formatters';
import Modal from '../components/Modal';
import ConfirmDialog from '../components/ConfirmDialog';
import { CheckCircle, XCircle, MapPin, Phone, Clock, Store } from 'lucide-react';

const Branches = () => {
  const [pendingBranches, setPendingBranches] = useState([]);
  const [approvedBranches, setApprovedBranches] = useState([]);
  const [rejectedBranches, setRejectedBranches] = useState([]);
  const [activeTab, setActiveTab] = useState('pending');
  const [loading, setLoading] = useState(true);
  const [selectedBranch, setSelectedBranch] = useState(null);
  const [showViewModal, setShowViewModal] = useState(false);
  const [showConfirm, setShowConfirm] = useState(false);
  const [showRejectModal, setShowRejectModal] = useState(false);
  const [confirmAction, setConfirmAction] = useState(null);
  const [rejectionReason, setRejectionReason] = useState('');

  useEffect(() => {
    const unsubscribePending = setupListener('pending', setPendingBranches);
    const unsubscribeApproved = setupListener('approved', setApprovedBranches);
    const unsubscribeRejected = setupListener('rejected', setRejectedBranches);

    return () => {
      unsubscribePending();
      unsubscribeApproved();
      unsubscribeRejected();
    };
  }, []);

  const setupListener = (status, setter) => {
    const q = query(
      collection(db, 'branches'),
      where('approvalStatus', '==', status)
    );

    return onSnapshot(
      q,
      (snapshot) => {
        const branches = snapshot.docs.map((doc) => ({
          id: doc.id,
          ...doc.data(),
        }));
        setter(branches);
        setLoading(false);
      },
      (error) => {
        console.error(`Error loading ${status} branches:`, error);
        setLoading(false);
      }
    );
  };

  const handleViewDetails = (branch) => {
    setSelectedBranch(branch);
    setShowViewModal(true);
  };

  const handleApprove = (branch) => {
    setSelectedBranch(branch);
    setConfirmAction('approve');
    setShowConfirm(true);
  };

  const handleReject = (branch) => {
    setSelectedBranch(branch);
    setRejectionReason('');
    setShowRejectModal(true);
  };

  const confirmApprove = async () => {
    try {
      const branchRef = doc(db, 'branches', selectedBranch.id);
      await updateDoc(branchRef, {
        approvalStatus: 'approved',
        status: 'active',
        approvedAt: serverTimestamp(),
        approvedBy: 'admin', // In production, use actual admin UID
      });
      setShowConfirm(false);
      setSelectedBranch(null);
    } catch (error) {
      console.error('Error approving branch:', error);
      alert('Failed to approve branch: ' + error.message);
    }
  };

  const confirmReject = async () => {
    if (!rejectionReason.trim()) {
      alert('Please provide a rejection reason');
      return;
    }

    try {
      const branchRef = doc(db, 'branches', selectedBranch.id);
      await updateDoc(branchRef, {
        approvalStatus: 'rejected',
        status: 'inactive',
        rejectionReason: rejectionReason.trim(),
        rejectedAt: serverTimestamp(),
        rejectedBy: 'admin', // In production, use actual admin UID
      });
      setShowRejectModal(false);
      setSelectedBranch(null);
      setRejectionReason('');
    } catch (error) {
      console.error('Error rejecting branch:', error);
      alert('Failed to reject branch: ' + error.message);
    }
  };

  const getCurrentBranches = () => {
    switch (activeTab) {
      case 'pending':
        return pendingBranches;
      case 'approved':
        return approvedBranches;
      case 'rejected':
        return rejectedBranches;
      default:
        return [];
    }
  };

  const renderBranchCard = (branch) => {
    const isPending = branch.approvalStatus === 'pending';
    const isApproved = branch.approvalStatus === 'approved';
    const isRejected = branch.approvalStatus === 'rejected';

    return (
      <div
        key={branch.id}
        className="bg-white border border-gray-200 rounded-lg p-4 hover:shadow-md transition-shadow"
      >
        <div className="flex justify-between items-start mb-3">
          <div className="flex-1">
            <h3 className="font-semibold text-gray-900 text-lg mb-1">
              {branch.name}
            </h3>
            <p className="text-sm text-gray-600">{branch.restaurantName}</p>
          </div>
          <span
            className={`px-3 py-1 rounded-full text-xs font-semibold ${
              isApproved
                ? 'bg-green-100 text-green-700'
                : isRejected
                ? 'bg-red-100 text-red-700'
                : 'bg-yellow-100 text-yellow-700'
            }`}
          >
            {branch.approvalStatus?.charAt(0).toUpperCase() +
              branch.approvalStatus?.slice(1)}
          </span>
        </div>

        <div className="space-y-2 mb-4">
          <div className="flex items-start text-sm text-gray-600">
            <MapPin className="w-4 h-4 mr-2 mt-0.5 flex-shrink-0" />
            <span>
              {branch.address}
              {branch.city && branch.state && (
                <>, {branch.city}, {branch.state} - {branch.pincode}</>
              )}
            </span>
          </div>
          <div className="flex items-center text-sm text-gray-600">
            <Phone className="w-4 h-4 mr-2 flex-shrink-0" />
            <span>{branch.phone}</span>
          </div>
          {branch.openingTime && branch.closingTime && (
            <div className="flex items-center text-sm text-gray-600">
              <Clock className="w-4 h-4 mr-2 flex-shrink-0" />
              <span>{branch.openingTime} - {branch.closingTime}</span>
            </div>
          )}
          <div className="flex items-center text-sm text-gray-600">
            <Clock className="w-4 h-4 mr-2 flex-shrink-0" />
            <span>
              Submitted {branch.createdAt ? formatDate(branch.createdAt) : 'N/A'}
            </span>
          </div>
          {isApproved && (
            <div className="flex items-center text-sm text-green-600">
              <CheckCircle className="w-4 h-4 mr-2 flex-shrink-0" />
              <span>
                Approved {branch.approvedAt ? formatDate(branch.approvedAt) : 'N/A'}
              </span>
            </div>
          )}
          {isRejected && branch.rejectionReason && (
            <div className="mt-2 p-2 bg-red-50 border border-red-200 rounded text-sm text-red-700">
              <strong>Reason:</strong> {branch.rejectionReason}
            </div>
          )}
        </div>

        <div className="flex gap-2">
          <button
            onClick={() => handleViewDetails(branch)}
            className="flex-1 px-3 py-2 bg-gray-100 text-gray-700 rounded hover:bg-gray-200 transition-colors text-sm font-medium"
          >
            View Details
          </button>
          {isPending && (
            <>
              <button
                onClick={() => handleApprove(branch)}
                className="flex-1 px-3 py-2 bg-green-600 text-white rounded hover:bg-green-700 transition-colors text-sm font-medium flex items-center justify-center"
              >
                <CheckCircle className="w-4 h-4 mr-1" />
                Approve
              </button>
              <button
                onClick={() => handleReject(branch)}
                className="flex-1 px-3 py-2 bg-red-600 text-white rounded hover:bg-red-700 transition-colors text-sm font-medium flex items-center justify-center"
              >
                <XCircle className="w-4 h-4 mr-1" />
                Reject
              </button>
            </>
          )}
        </div>
      </div>
    );
  };

  return (
    <div className="p-6">
      <div className="mb-6">
        <h1 className="text-2xl font-bold text-gray-900 mb-2">
          Branch Approval Management
        </h1>
        <p className="text-gray-600">
          Review and approve new branch registration requests from restaurants
        </p>
      </div>

      {/* Tabs */}
      <div className="flex gap-2 mb-6 border-b border-gray-200">
        <button
          onClick={() => setActiveTab('pending')}
          className={`px-4 py-2 font-medium transition-colors ${
            activeTab === 'pending'
              ? 'text-blue-600 border-b-2 border-blue-600'
              : 'text-gray-600 hover:text-gray-900'
          }`}
        >
          Pending ({pendingBranches.length})
        </button>
        <button
          onClick={() => setActiveTab('approved')}
          className={`px-4 py-2 font-medium transition-colors ${
            activeTab === 'approved'
              ? 'text-blue-600 border-b-2 border-blue-600'
              : 'text-gray-600 hover:text-gray-900'
          }`}
        >
          Approved ({approvedBranches.length})
        </button>
        <button
          onClick={() => setActiveTab('rejected')}
          className={`px-4 py-2 font-medium transition-colors ${
            activeTab === 'rejected'
              ? 'text-blue-600 border-b-2 border-blue-600'
              : 'text-gray-600 hover:text-gray-900'
          }`}
        >
          Rejected ({rejectedBranches.length})
        </button>
      </div>

      {/* Content */}
      {loading ? (
        <div className="flex justify-center items-center h-64">
          <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-blue-600"></div>
        </div>
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
          {getCurrentBranches().length === 0 ? (
            <div className="col-span-full text-center py-12 text-gray-500">
              <Store className="w-16 h-16 mx-auto mb-4 text-gray-300" />
              <p>No {activeTab} branches found</p>
            </div>
          ) : (
            getCurrentBranches().map(renderBranchCard)
          )}
        </div>
      )}

      {/* View Details Modal */}
      <Modal
        isOpen={showViewModal}
        onClose={() => setShowViewModal(false)}
        title="Branch Details"
      >
        {selectedBranch && (
          <div className="space-y-4">
            <div>
              <label className="text-sm font-medium text-gray-700">Branch Name</label>
              <p className="mt-1 text-gray-900">{selectedBranch.name}</p>
            </div>
            <div>
              <label className="text-sm font-medium text-gray-700">Restaurant</label>
              <p className="mt-1 text-gray-900">{selectedBranch.restaurantName}</p>
            </div>
            <div>
              <label className="text-sm font-medium text-gray-700">Address</label>
              <p className="mt-1 text-gray-900">{selectedBranch.address}</p>
            </div>
            <div className="grid grid-cols-3 gap-4">
              <div>
                <label className="text-sm font-medium text-gray-700">City</label>
                <p className="mt-1 text-gray-900">{selectedBranch.city || 'N/A'}</p>
              </div>
              <div>
                <label className="text-sm font-medium text-gray-700">State</label>
                <p className="mt-1 text-gray-900">{selectedBranch.state || 'N/A'}</p>
              </div>
              <div>
                <label className="text-sm font-medium text-gray-700">Pincode</label>
                <p className="mt-1 text-gray-900">{selectedBranch.pincode || 'N/A'}</p>
              </div>
            </div>
            <div>
              <label className="text-sm font-medium text-gray-700">Phone</label>
              <p className="mt-1 text-gray-900">{selectedBranch.phone}</p>
            </div>
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="text-sm font-medium text-gray-700">Opening Time</label>
                <p className="mt-1 text-gray-900">{selectedBranch.openingTime || 'N/A'}</p>
              </div>
              <div>
                <label className="text-sm font-medium text-gray-700">Closing Time</label>
                <p className="mt-1 text-gray-900">{selectedBranch.closingTime || 'N/A'}</p>
              </div>
            </div>
            <div>
              <label className="text-sm font-medium text-gray-700">Status</label>
              <p className="mt-1">
                <span
                  className={`px-3 py-1 rounded-full text-xs font-semibold ${
                    selectedBranch.approvalStatus === 'approved'
                      ? 'bg-green-100 text-green-700'
                      : selectedBranch.approvalStatus === 'rejected'
                      ? 'bg-red-100 text-red-700'
                      : 'bg-yellow-100 text-yellow-700'
                  }`}
                >
                  {selectedBranch.approvalStatus}
                </span>
              </p>
            </div>
            <div>
              <label className="text-sm font-medium text-gray-700">Submitted</label>
              <p className="mt-1 text-gray-900">
                {selectedBranch.createdAt ? formatDate(selectedBranch.createdAt) : 'N/A'}
              </p>
            </div>
          </div>
        )}
      </Modal>

      {/* Confirm Approve */}
      <ConfirmDialog
        isOpen={showConfirm && confirmAction === 'approve'}
        onClose={() => setShowConfirm(false)}
        onConfirm={confirmApprove}
        title="Approve Branch"
        message={`Are you sure you want to approve "${selectedBranch?.name}"? The restaurant will be able to use this branch.`}
        confirmText="Approve"
        confirmButtonClass="bg-green-600 hover:bg-green-700"
      />

      {/* Reject Modal */}
      <Modal
        isOpen={showRejectModal}
        onClose={() => setShowRejectModal(false)}
        title="Reject Branch"
      >
        <div className="space-y-4">
          <p className="text-sm text-gray-700">
            Please provide a reason for rejecting this branch registration:
          </p>
          <textarea
            value={rejectionReason}
            onChange={(e) => setRejectionReason(e.target.value)}
            className="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-red-500 focus:border-transparent"
            rows="4"
            placeholder="Enter rejection reason..."
          />
          <div className="flex gap-2">
            <button
              onClick={() => setShowRejectModal(false)}
              className="flex-1 px-4 py-2 bg-gray-100 text-gray-700 rounded hover:bg-gray-200 transition-colors"
            >
              Cancel
            </button>
            <button
              onClick={confirmReject}
              className="flex-1 px-4 py-2 bg-red-600 text-white rounded hover:bg-red-700 transition-colors"
            >
              Reject Branch
            </button>
          </div>
        </div>
      </Modal>
    </div>
  );
};

export default Branches;
