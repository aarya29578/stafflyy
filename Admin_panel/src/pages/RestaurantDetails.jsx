import { useState, useEffect } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import { doc, getDoc } from 'firebase/firestore';
import { db } from '../services/firebase';
import { formatDate } from '../utils/formatters';
import { ROUTES } from '../utils/constants';

const DetailRow = ({ label, value }) => {
  if (!value) return null;
  return (
    <div className="py-3 border-b border-gray-100 last:border-0">
      <p className="text-xs font-semibold text-gray-400 uppercase tracking-wide">{label}</p>
      <p className="mt-1 text-sm text-gray-800 font-medium">{value}</p>
    </div>
  );
};

const KycBadge = ({ status }) => {
  if (!status) return null;
  const styles = {
    approved: 'bg-green-100 text-green-700',
    rejected: 'bg-red-100 text-red-700',
    pending:  'bg-yellow-100 text-yellow-700',
  };
  const cls = styles[status] || 'bg-gray-100 text-gray-700';
  return (
    <span className={`inline-block px-3 py-1 rounded-full text-xs font-semibold capitalize ${cls}`}>
      {status}
    </span>
  );
};

const RestaurantDetails = () => {
  const { restaurantId } = useParams();
  const navigate = useNavigate();

  const [restaurant, setRestaurant] = useState(null);
  const [loading, setLoading]       = useState(true);
  const [error, setError]           = useState(null);

  useEffect(() => {
    if (!restaurantId) {
      setError('No restaurant ID provided.');
      setLoading(false);
      return;
    }

    const fetchRestaurant = async () => {
      try {
        const snap = await getDoc(doc(db, 'restaurants', restaurantId));
        if (!snap.exists()) {
          setError('not_found');
        } else {
          setRestaurant({ id: snap.id, ...snap.data() });
        }
      } catch (e) {
        console.error('RestaurantDetails fetch error:', e);
        setError(e.message || 'Failed to load restaurant.');
      } finally {
        setLoading(false);
      }
    };

    fetchRestaurant();
  }, [restaurantId]);

  const goBack = () => navigate(ROUTES.RESTAURANTS);

  // ── Loading ──────────────────────────────────────────────────────────────
  if (loading) {
    return (
      <div className="p-6 flex flex-col items-center justify-center min-h-[40vh] gap-4">
        <div className="animate-spin rounded-full h-10 w-10 border-b-2 border-orange-600" />
        <p className="text-gray-500 text-sm">Loading restaurant details...</p>
      </div>
    );
  }

  // ── Not found ────────────────────────────────────────────────────────────
  if (error === 'not_found') {
    return (
      <div className="p-6 flex flex-col items-center justify-center min-h-[40vh] gap-4">
        <p className="text-2xl font-bold text-gray-700">Restaurant not found</p>
        <p className="text-gray-400 text-sm">The restaurant with ID "{restaurantId}" does not exist.</p>
        <button onClick={goBack} className="mt-2 px-5 py-2 bg-orange-600 text-white rounded-lg text-sm font-semibold hover:bg-orange-700 transition">
          Back to Restaurants
        </button>
      </div>
    );
  }

  // ── Error ────────────────────────────────────────────────────────────────
  if (error) {
    return (
      <div className="p-6 flex flex-col items-center justify-center min-h-[40vh] gap-4">
        <p className="text-xl font-bold text-red-600">Error loading restaurant</p>
        <p className="text-gray-500 text-sm">{error}</p>
        <button onClick={goBack} className="mt-2 px-5 py-2 bg-orange-600 text-white rounded-lg text-sm font-semibold hover:bg-orange-700 transition">
          Back to Restaurants
        </button>
      </div>
    );
  }

  const name = restaurant.restaurantName || restaurant.name || 'Unnamed Restaurant';
  const address = [restaurant.address, restaurant.city, restaurant.state, restaurant.pincode]
    .filter(Boolean)
    .join(', ');

  const createdAt = restaurant.createdAt
    ? formatDate(restaurant.createdAt?.toDate ? restaurant.createdAt.toDate() : restaurant.createdAt)
    : null;

  // ── Main render ──────────────────────────────────────────────────────────
  return (
    <div className="p-6 max-w-4xl mx-auto space-y-6">

      {/* Back button */}
      <button
        onClick={goBack}
        className="flex items-center gap-2 text-sm font-medium text-gray-500 hover:text-orange-600 transition"
      >
        <svg className="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" strokeWidth={2}>
          <path strokeLinecap="round" strokeLinejoin="round" d="M15 19l-7-7 7-7" />
        </svg>
        Back to Restaurants
      </button>

      {/* Cover image + name banner */}
      <div className="relative w-full h-48 rounded-2xl overflow-hidden bg-gray-200">
        {restaurant.imageUrl ? (
          <img
            src={restaurant.imageUrl}
            alt={name}
            className="w-full h-full object-cover"
          />
        ) : (
          <div className="w-full h-full bg-gradient-to-br from-orange-500 to-orange-700 flex items-center justify-center">
            <span className="text-white text-4xl font-extrabold tracking-tight opacity-30 select-none">
              {name.charAt(0).toUpperCase()}
            </span>
          </div>
        )}
        {/* Overlay label */}
        <div className="absolute inset-0 bg-gradient-to-t from-black/60 to-transparent flex items-end p-6">
          <h1 className="text-2xl font-bold text-white leading-tight">{name}</h1>
        </div>
      </div>

      {/* Details card */}
      <div className="bg-white border border-gray-200 rounded-2xl shadow-sm p-6 space-y-1">
        <h2 className="text-base font-bold text-gray-700 mb-4 border-b border-gray-100 pb-3">
          Restaurant Information
        </h2>

        <DetailRow label="Restaurant Name"         value={restaurant.restaurantName || restaurant.name} />
        <DetailRow label="Owner Name"              value={restaurant.ownerName} />
        <DetailRow label="Email"                   value={restaurant.email} />
        <DetailRow label="Phone"                   value={restaurant.phone} />
        <DetailRow label="Address"                 value={address || undefined} />
        <DetailRow label="City"                    value={restaurant.city} />
        <DetailRow label="State"                   value={restaurant.state} />
        <DetailRow label="Pincode"                 value={restaurant.pincode} />
        <DetailRow label="GST Number"              value={restaurant.gstNumber || restaurant.gst} />
        <DetailRow label="Business Registration"   value={restaurant.businessRegistrationNumber || restaurant.registrationNumber} />
        <DetailRow label="FSSAI"                   value={restaurant.fssai} />
        <DetailRow label="Opening Hours"           value={
          restaurant.openingTime && restaurant.closingTime
            ? `${restaurant.openingTime} – ${restaurant.closingTime}`
            : (restaurant.openingTime || restaurant.closingTime)
        } />
        <DetailRow label="Joined"                  value={createdAt} />

        {/* KYC status — rendered separately so we can use a badge */}
        {restaurant.kycStatus && (
          <div className="py-3 border-b border-gray-100 last:border-0">
            <p className="text-xs font-semibold text-gray-400 uppercase tracking-wide">KYC Status</p>
            <div className="mt-2">
              <KycBadge status={restaurant.kycStatus} />
            </div>
          </div>
        )}

        {/* Approval status */}
        {restaurant.approvalStatus && (
          <div className="py-3 border-b border-gray-100 last:border-0">
            <p className="text-xs font-semibold text-gray-400 uppercase tracking-wide">Approval Status</p>
            <div className="mt-2">
              <KycBadge status={restaurant.approvalStatus} />
            </div>
          </div>
        )}

        {/* Rejection reason — only show if present */}
        {restaurant.rejectionReason && (
          <div className="py-3 mt-2">
            <div className="bg-red-50 border border-red-200 rounded-xl p-4">
              <p className="text-xs font-semibold text-red-600 uppercase tracking-wide">Rejection Reason</p>
              <p className="mt-1 text-sm text-red-800">{restaurant.rejectionReason}</p>
            </div>
          </div>
        )}
      </div>
    </div>
  );
};

export default RestaurantDetails;
