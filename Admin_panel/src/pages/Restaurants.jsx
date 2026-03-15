import { useState, useEffect, useMemo } from 'react';
import { useNavigate } from 'react-router-dom';
import { collection, query, where, onSnapshot, doc, updateDoc, serverTimestamp } from 'firebase/firestore';
import { db } from '../services/firebase';
import { usersService } from '../services/users.service';
import Toggle from '../components/Toggle';
import Modal from '../components/Modal';
import ConfirmDialog from '../components/ConfirmDialog';
import { CheckCircle, XCircle } from 'lucide-react';
import { formatDate, capitalize } from '../utils/formatters';

const Restaurants = () => {
  const navigate = useNavigate();
  const [pendingRestaurants, setPendingRestaurants] = useState([]);
  const [pendingBranches, setPendingBranches] = useState([]);
  const [approvedRestaurants, setApprovedRestaurants] = useState([]);
  const [rejectedRestaurants, setRejectedRestaurants] = useState([]);
  const [activeTab, setActiveTab] = useState('approved');
  const [currentRestaurants, setCurrentRestaurants] = useState([]);
  const [loading, setLoading] = useState(true);

  const [selectedItem, setSelectedItem] = useState(null);
  const [showViewModal, setShowViewModal] = useState(false);
  const [showRejectModal, setShowRejectModal] = useState(false);
  const [rejectionReason, setRejectionReason] = useState('');
  const [showConfirm, setShowConfirm] = useState(false);
  const [confirmAction, setConfirmAction] = useState(null);

  // Merge restaurant + branch pending into one sorted list
  const allPending = useMemo(() => {
    const restaurants = pendingRestaurants.map(r => ({
      ...r, _type: 'restaurant', _displayName: r.restaurantName || r.name || 'N/A',
    }));
    const branches = pendingBranches.map(b => ({
      ...b, _type: 'branch', _displayName: b.name || 'N/A',
    }));
    return [...restaurants, ...branches].sort((a, b) => {
      const ta = a.createdAt instanceof Date ? a.createdAt : a.createdAt?.toDate?.() || new Date(0);
      const tb = b.createdAt instanceof Date ? b.createdAt : b.createdAt?.toDate?.() || new Date(0);
      return tb - ta;
    });
  }, [pendingRestaurants, pendingBranches]);

  let unsubscribeApproved = null;
  let unsubscribeRejected = null;
  let unsubscribePending = null;
  let unsubscribeBranches = null;

  useEffect(() => {
    setupRealtimeListeners();
    return () => {
      if (unsubscribeApproved) unsubscribeApproved();
      if (unsubscribeRejected) unsubscribeRejected();
      if (unsubscribePending) unsubscribePending();
      if (unsubscribeBranches) unsubscribeBranches();
    };
  }, []);

  useEffect(() => {
    setCurrentRestaurants(activeTab === 'approved' ? approvedRestaurants : rejectedRestaurants);
  }, [activeTab, approvedRestaurants, rejectedRestaurants]);

  const setupRealtimeListeners = () => {
    setLoading(true);

    // Pending restaurant registrations (real-time)
    unsubscribePending = usersService.subscribeToPendingRestaurantRequests(
      (data) => { setPendingRestaurants(data); setLoading(false); },
      (error) => { console.error('Pending restaurants error:', error); setLoading(false); }
    );

    // Pending branch requests (real-time)
    try {
      const branchQ = query(collection(db, 'branches'), where('approvalStatus', '==', 'pending'));
      unsubscribeBranches = onSnapshot(
        branchQ,
        (snapshot) => { setPendingBranches(snapshot.docs.map(d => ({ id: d.id, ...d.data() }))); },
        (error) => { console.error('Branch listener error:', error); }
      );
    } catch (e) {
      console.error('Branch subscription setup error:', e);
    }

    // Approved restaurants
    unsubscribeApproved = usersService.subscribeToRestaurantsByStatus(
      true,
      (data) => {
        setApprovedRestaurants(data);
        if (activeTab === 'approved') setCurrentRestaurants(data);
        setLoading(false);
      },
      (error) => { console.error('Approved error:', error); setLoading(false); }
    );

    // Rejected restaurants
    unsubscribeRejected = usersService.subscribeToRestaurantsByStatus(
      false,
      (data) => {
        const rejected = data.filter(r => r.rejectionReason);
        setRejectedRestaurants(rejected);
        if (activeTab === 'rejected') setCurrentRestaurants(rejected);
        setLoading(false);
      },
      (error) => { console.error('Rejected error:', error); setLoading(false); }
    );
  };

  const handleApprove = (item) => {
    setSelectedItem(item);
    setConfirmAction('approve');
    setShowConfirm(true);
  };

  const handleReject = (item) => {
    setSelectedItem(item);
    setRejectionReason('');
    setShowRejectModal(true);
  };

  const submitReject = () => {
    if (!rejectionReason.trim()) { alert('Please provide a rejection reason'); return; }
    setConfirmAction('reject');
    setShowRejectModal(false);
    setShowConfirm(true);
  };

  const confirmActionHandler = async () => {
    if (!selectedItem) return;
    setShowConfirm(false);
    try {
      if (selectedItem._type === 'branch') {
        if (confirmAction === 'approve') {
          await updateDoc(doc(db, 'branches', selectedItem.id), {
            approvalStatus: 'approved', status: 'active',
            approvedAt: serverTimestamp(), approvedBy: 'admin',
          });
        } else {
          await updateDoc(doc(db, 'branches', selectedItem.id), {
            approvalStatus: 'rejected', status: 'inactive',
            rejectionReason: rejectionReason.trim(),
            rejectedAt: serverTimestamp(), rejectedBy: 'admin',
          });
        }
      } else {
        if (confirmAction === 'approve') {
          await usersService.approveRestaurantRequest(selectedItem.id);
        } else {
          await usersService.rejectRestaurantRequest(selectedItem.id, rejectionReason.trim());
        }
      }
      setRejectionReason('');
      setSelectedItem(null);
    } catch (error) {
      console.error('Action error:', error);
      alert('Error: ' + error.message);
    }
  };

  const handleMoveToPending = (restaurant) => {
    setSelectedItem({ ...restaurant, _type: 'restaurant', _displayName: restaurant.name });
    setConfirmAction('moveToPending');
    setShowConfirm(true);
  };

  const handleDelete = (restaurant) => {
    setSelectedItem({ ...restaurant, _type: 'restaurant', _displayName: restaurant.name });
    setConfirmAction('delete');
    setShowConfirm(true);
  };

  const confirmOtherActions = async () => {
    setShowConfirm(false);
    try {
      if (confirmAction === 'moveToPending') await usersService.moveRestaurantToPending(selectedItem.id);
      else if (confirmAction === 'delete') await usersService.deleteRestaurant(selectedItem.id);
      setSelectedItem(null);
    } catch (error) {
      console.error('Action error:', error);
      alert('Error: ' + error.message);
    }
  };

  const getStatusBadge = (r) => {
    if (r.approved === true) return <span className="inline-flex items-center px-3 py-1 rounded-full text-xs font-medium bg-green-100 text-green-800">✅ Approved</span>;
    if (r.rejectionReason) return <span className="inline-flex items-center px-3 py-1 rounded-full text-xs font-medium bg-red-100 text-red-800">❌ Rejected</span>;
    return <span className="inline-flex items-center px-3 py-1 rounded-full text-xs font-medium bg-yellow-100 text-yellow-800">⏳ Pending</span>;
  };

  const toggleOptions = [
    { value: 'approved', label: '✅ Approved Restaurants' },
    { value: 'rejected', label: '❌ Rejected Restaurants' },
  ];

  const isApproveReject = confirmAction === 'approve' || confirmAction === 'reject';

  return (
    <div className="p-6 space-y-8">

      {/* Header stats */}
      <div className="bg-gradient-to-r from-blue-50 to-blue-100 border-2 border-blue-300 rounded-lg p-6">
        <h1 className="text-3xl font-bold text-blue-900">🏪 Restaurant Management</h1>
        <p className="text-blue-700 mt-2">Step 1: Review Requests → Step 2: Approve/Reject</p>
        <div className="mt-4 flex gap-4 flex-wrap">
          <div className="bg-white px-4 py-2 rounded-lg">
            <span className="text-sm font-semibold text-gray-600">📋 Pending:</span>
            <span className="text-2xl font-bold text-yellow-600 ml-2">{allPending.length}</span>
          </div>
          <div className="bg-white px-4 py-2 rounded-lg">
            <span className="text-sm font-semibold text-gray-600">✅ Approved:</span>
            <span className="text-2xl font-bold text-green-600 ml-2">{approvedRestaurants.length}</span>
          </div>
          <div className="bg-white px-4 py-2 rounded-lg">
            <span className="text-sm font-semibold text-gray-600">❌ Rejected:</span>
            <span className="text-2xl font-bold text-red-600 ml-2">{rejectedRestaurants.length}</span>
          </div>
        </div>
      </div>

      {/* STEP 1: Unified pending requests */}
      <div className="bg-white rounded-lg border-4 border-yellow-400 shadow-lg">
        <div className="bg-yellow-50 px-6 py-4 border-b-2 border-yellow-400">
          <h2 className="text-2xl font-bold text-yellow-900">📋 STEP 1: Pending Requests</h2>
          <p className="text-yellow-800 mt-1">⏳ Restaurant sign-ups &amp; branch requests awaiting approval</p>
        </div>

        {allPending.length === 0 ? (
          <div className="p-8 text-center bg-yellow-50">
            <p className="text-gray-500 text-lg">✅ No pending requests</p>
            <p className="text-gray-400 text-sm mt-1">All requests have been reviewed</p>
          </div>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full">
              <thead className="bg-gray-50 border-b border-gray-200">
                <tr>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-700 uppercase">Type</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-700 uppercase">Name</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-700 uppercase">Restaurant / Email</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-700 uppercase">Phone</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-700 uppercase">City</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-700 uppercase">Requested</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-700 uppercase">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-200">
                {allPending.map(item => (
                  <tr key={`${item._type}-${item.id}`} className="hover:bg-gray-50 transition">
                    <td className="px-6 py-4">
                      {item._type === 'branch'
                        ? <span className="inline-flex items-center px-2 py-1 rounded-full text-xs font-semibold bg-orange-100 text-orange-700">🏪 Branch</span>
                        : <span className="inline-flex items-center px-2 py-1 rounded-full text-xs font-semibold bg-blue-100 text-blue-700">🏢 Restaurant</span>
                      }
                    </td>
                    <td className="px-6 py-4 font-medium text-gray-900">{item._displayName}</td>
                    <td className="px-6 py-4 text-gray-600">
                      {item._type === 'branch' ? (item.restaurantName || 'N/A') : (item.email || 'N/A')}
                    </td>
                    <td className="px-6 py-4 text-gray-600">{item.phone || 'N/A'}</td>
                    <td className="px-6 py-4 text-gray-600">{item.city || 'N/A'}</td>
                    <td className="px-6 py-4 text-gray-600 text-sm">
                      {item.createdAt
                        ? formatDate(item.createdAt instanceof Date ? item.createdAt : item.createdAt?.toDate?.())
                        : 'N/A'}
                    </td>
                    <td className="px-6 py-4">
                      <div className="flex gap-2">
                        <button onClick={() => { setSelectedItem(item); setShowViewModal(true); }}
                          className="text-blue-600 hover:bg-blue-50 px-3 py-2 rounded transition text-sm font-medium">👁️ View</button>
                        <button onClick={() => handleApprove(item)}
                          className="inline-flex items-center gap-1 text-green-600 hover:bg-green-50 px-3 py-2 rounded transition text-sm font-medium">
                          <CheckCircle size={16} />Approve</button>
                        <button onClick={() => handleReject(item)}
                          className="inline-flex items-center gap-1 text-red-600 hover:bg-red-50 px-3 py-2 rounded transition text-sm font-medium">
                          <XCircle size={16} />Reject</button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>

      {/* STEP 2: Approved / Rejected restaurants */}
      <div className="bg-white rounded-lg border-4 border-purple-400 shadow-lg">
        <div className="px-6 py-4 border-b-2 border-purple-400">
          <div className="flex items-center justify-between">
            <div>
              <h2 className="text-2xl font-bold text-purple-900">🔄 STEP 2: Restaurant Review</h2>
              <p className="text-purple-800 mt-1">Manage approved and rejected restaurants</p>
            </div>
            <Toggle options={toggleOptions} selected={activeTab} onChange={setActiveTab} />
          </div>
        </div>

        {loading ? (
          <div className="p-8 text-center">
            <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-purple-600 mx-auto"></div>
            <p className="text-gray-600 mt-4">Loading...</p>
          </div>
        ) : currentRestaurants.length === 0 ? (
          <div className="p-8 text-center bg-purple-50">
            <p className="text-gray-500 text-lg">
              {activeTab === 'approved' ? 'No Approved Restaurants' : 'No Rejected Restaurants'}
            </p>
            <p className="text-gray-400 text-sm mt-1">
              {activeTab === 'approved' ? 'Approve pending requests to see them here' : 'No restaurants have been rejected'}
            </p>
          </div>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full">
              <thead className="bg-gray-50 border-b border-gray-200">
                <tr>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-700 uppercase">Restaurant Name</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-700 uppercase">Email</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-700 uppercase">City</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-700 uppercase">Status</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-700 uppercase">Joined</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-700 uppercase">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-200">
                {currentRestaurants.map(restaurant => (
                  <tr key={restaurant.id} className="hover:bg-gray-50 transition">
                    <td className="px-6 py-4 font-medium text-gray-900">{restaurant.name || 'N/A'}</td>
                    <td className="px-6 py-4 text-gray-600">{restaurant.email || 'N/A'}</td>
                    <td className="px-6 py-4 text-gray-600">{restaurant.city || 'N/A'}</td>
                    <td className="px-6 py-4">{getStatusBadge(restaurant)}</td>
                    <td className="px-6 py-4 text-gray-600 text-sm">{formatDate(restaurant.createdAt)}</td>
                    <td className="px-6 py-4">
                      <div className="flex gap-2">
                        <button onClick={() => navigate(`/restaurants/${restaurant.id}`)}
                          className="text-orange-600 hover:bg-orange-50 px-3 py-2 rounded transition text-sm font-medium">View Details</button>
                        <button onClick={() => { setSelectedItem({ ...restaurant, _type: 'restaurant', _displayName: restaurant.name }); setShowViewModal(true); }}
                          className="text-blue-600 hover:bg-blue-50 px-3 py-2 rounded transition text-sm font-medium">Quick View</button>
                        {activeTab === 'approved' && (<>
                          <button onClick={() => handleMoveToPending(restaurant)} className="text-amber-600 hover:bg-amber-50 px-3 py-2 rounded transition text-sm font-medium">📋 Re-review</button>
                          <button onClick={() => handleDelete(restaurant)} className="text-red-600 hover:bg-red-50 px-3 py-2 rounded transition text-sm font-medium">🗑️ Delete</button>
                        </>)}
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>

      {/* View Details Modal */}
      <Modal isOpen={showViewModal} onClose={() => setShowViewModal(false)}
        title={selectedItem?._type === 'branch' ? 'Branch Details' : 'Restaurant Details'}>
        {selectedItem && (
          <div className="space-y-3">
            {selectedItem._type === 'branch' ? (<>
              <div><label className="text-xs font-medium text-gray-500 uppercase">Branch Name</label><p className="mt-1 font-semibold">{selectedItem.name}</p></div>
              <div><label className="text-xs font-medium text-gray-500 uppercase">Restaurant</label><p className="mt-1">{selectedItem.restaurantName || 'N/A'}</p></div>
              <div><label className="text-xs font-medium text-gray-500 uppercase">Address</label><p className="mt-1">{[selectedItem.address, selectedItem.city, selectedItem.state, selectedItem.pincode].filter(Boolean).join(', ') || 'N/A'}</p></div>
              <div><label className="text-xs font-medium text-gray-500 uppercase">Phone</label><p className="mt-1">{selectedItem.phone || 'N/A'}</p></div>
              <div><label className="text-xs font-medium text-gray-500 uppercase">Hours</label><p className="mt-1">{selectedItem.openingTime} – {selectedItem.closingTime}</p></div>
            </>) : (<>
              <div><label className="text-xs font-medium text-gray-500 uppercase">Restaurant Name</label><p className="mt-1 font-semibold">{selectedItem.restaurantName || selectedItem.name}</p></div>
              <div><label className="text-xs font-medium text-gray-500 uppercase">Owner</label><p className="mt-1">{selectedItem.ownerName || 'N/A'}</p></div>
              <div><label className="text-xs font-medium text-gray-500 uppercase">Email</label><p className="mt-1">{selectedItem.email || 'N/A'}</p></div>
              <div><label className="text-xs font-medium text-gray-500 uppercase">Phone</label><p className="mt-1">{selectedItem.phone || 'N/A'}</p></div>
              <div><label className="text-xs font-medium text-gray-500 uppercase">Address</label><p className="mt-1">{[selectedItem.address, selectedItem.city, selectedItem.state, selectedItem.pincode].filter(Boolean).join(', ') || 'N/A'}</p></div>
              <div><label className="text-xs font-medium text-gray-500 uppercase">FSSAI</label><p className="mt-1">{selectedItem.fssai || 'N/A'}</p></div>
              <div><label className="text-xs font-medium text-gray-500 uppercase">Hours</label><p className="mt-1">{selectedItem.openingTime} – {selectedItem.closingTime}</p></div>
            </>)}
            {selectedItem.rejectionReason && (
              <div className="bg-red-50 p-3 rounded border border-red-200">
                <label className="text-xs font-medium text-red-700 uppercase">Rejection Reason</label>
                <p className="mt-1 text-red-800">{selectedItem.rejectionReason}</p>
              </div>
            )}
          </div>
        )}
      </Modal>

      {/* Reject Modal */}
      <Modal isOpen={showRejectModal} onClose={() => setShowRejectModal(false)} title="Reject Request">
        <div className="space-y-4">
          <p className="text-gray-700">Rejecting: <strong>{selectedItem?._displayName}</strong></p>
          <textarea value={rejectionReason} onChange={(e) => setRejectionReason(e.target.value)}
            placeholder="Enter rejection reason..."
            className="w-full p-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-red-500 outline-none" rows="4" />
          <div className="flex gap-3 justify-end">
            <button onClick={() => setShowRejectModal(false)} className="px-4 py-2 text-gray-700 bg-gray-100 rounded-lg hover:bg-gray-200 transition font-medium">Cancel</button>
            <button onClick={submitReject} className="px-4 py-2 text-white bg-red-600 rounded-lg hover:bg-red-700 transition font-medium">Reject</button>
          </div>
        </div>
      </Modal>

      {/* Confirm Dialog */}
      <ConfirmDialog
        isOpen={showConfirm}
        title={
          confirmAction === 'delete' ? '🗑️ Delete Restaurant'
          : confirmAction === 'moveToPending' ? '📋 Move to Pending'
          : confirmAction === 'approve' ? '✅ Approve Request'
          : '❌ Reject Request'
        }
        message={
          confirmAction === 'reject' ? `Reject "${selectedItem?._displayName}" with reason:\n"${rejectionReason}"`
          : confirmAction === 'delete' ? `Delete "${selectedItem?._displayName}"? This cannot be undone.`
          : confirmAction === 'moveToPending' ? `Move "${selectedItem?._displayName}" back to pending?`
          : `Approve "${selectedItem?._displayName}"?`
        }
        onConfirm={isApproveReject ? confirmActionHandler : confirmOtherActions}
        onCancel={() => { setShowConfirm(false); setSelectedItem(null); }}
        isDangerous={confirmAction === 'delete'}
      />
    </div>
  );
};

export default Restaurants;
