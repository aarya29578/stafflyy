import { useState, useEffect } from 'react';
import { jobsService } from '../services/jobs.service';
import { formatDate } from '../utils/formatters';

const Jobs = () => {
  const [activeTab, setActiveTab] = useState('active');
  const [shifts, setShifts] = useState({
    active: [],
    completed: [],
    cancelled: []
  });
  const [loading, setLoading] = useState({
    active: true,
    completed: true,
    cancelled: true
  });
  const [errors, setErrors] = useState({
    active: null,
    completed: null,
    cancelled: null
  });

  useEffect(() => {
    console.log('📋 Jobs: Setting up real-time subscriptions...');
    let unsubActive, unsubCompleted, unsubCancelled;

    try {
      // ACTIVE SHIFTS
      unsubActive = jobsService.subscribeToActiveShifts(
        (data) => {
          setShifts((prev) => ({ ...prev, active: data }));
          setLoading((prev) => ({ ...prev, active: false }));
          setErrors((prev) => ({ ...prev, active: null }));
        },
        (error) => {
          console.error('Active tab error:', error);
          setLoading((prev) => ({ ...prev, active: false }));
          setErrors((prev) => ({ ...prev, active: error }));
        }
      );

      // COMPLETED SHIFTS
      unsubCompleted = jobsService.subscribeToCompletedShifts(
        (data) => {
          setShifts((prev) => ({ ...prev, completed: data }));
          setLoading((prev) => ({ ...prev, completed: false }));
          setErrors((prev) => ({ ...prev, completed: null }));
        },
        (error) => {
          console.error('Completed tab error:', error);
          setLoading((prev) => ({ ...prev, completed: false }));
          setErrors((prev) => ({ ...prev, completed: error }));
        }
      );

      // CANCELLED SHIFTS
      unsubCancelled = jobsService.subscribeToCancelledShifts(
        (data) => {
          setShifts((prev) => ({ ...prev, cancelled: data }));
          setLoading((prev) => ({ ...prev, cancelled: false }));
          setErrors((prev) => ({ ...prev, cancelled: null }));
        },
        (error) => {
          console.error('Cancelled tab error:', error);
          setLoading((prev) => ({ ...prev, cancelled: false }));
          setErrors((prev) => ({ ...prev, cancelled: error }));
        }
      );
    } catch (error) {
      console.error('Setup error:', error);
    }

    // Cleanup
    return () => {
      console.log('🧹 Cleaning up subscriptions...');
      if (typeof unsubActive === 'function') unsubActive();
      if (typeof unsubCompleted === 'function') unsubCompleted();
      if (typeof unsubCancelled === 'function') unsubCancelled();
    };
  }, []);

  /**
   * Render error state with Firebase setup link
   */
  const renderError = (error) => {
    if (!error) return null;

    return (
      <div className="bg-red-50 border-l-4 border-red-600 p-6 rounded-lg">
        <div className="flex gap-4">
          <div className="text-red-600 text-2xl">⚠️</div>
          <div className="flex-1">
            <h3 className="text-red-800 font-bold text-lg mb-2">Firestore Index Required</h3>
            <p className="text-red-700 mb-4">{error.userMessage}</p>
            
            {error.isIndexError && (
              <div className="space-y-4">
                {/* Quick Setup */}
                <div className="bg-red-100 p-4 rounded border border-red-300">
                  <p className="font-bold text-red-900 mb-3">🚀 Quick Fix (30 seconds):</p>
                  <ol className="list-decimal list-inside space-y-2 text-red-900 text-sm mb-3">
                    <li>Click the button below</li>
                    <li>Firebase Console will open with correct settings</li>
                    <li>Click "Create" button</li>
                    <li>Wait 5 minutes for index creation</li>
                    <li>Refresh this page - shifts will load!</li>
                  </ol>
                  <a
                    href="https://console.firebase.google.com/v1/r/project/staf-e55a4/firestore/indexes?create_composite=Cklwcm9qZWN0cy9zdGFmLWU1NWE0L2RhdGFiYXNlcy8oZGVmYXVsdCkvY29sbGVjdGlvbkdyb3Vwcy9zaGlmdHMvaW5kZXhlcy9fEAEaCgoGc3RhdHVzEAEaEgoOc2hpZnRTdGFydFRpbWUQAhoMCghfX25hbWVfXxAC"
                    target="_blank"
                    rel="noopener noreferrer"
                    className="inline-block bg-red-600 hover:bg-red-700 text-white font-bold py-2 px-4 rounded transition"
                  >
                    ⚡ Open Firebase Console → Create Index
                  </a>
                </div>

                {/* Manual Setup */}
                <div className="bg-white p-4 rounded border border-red-300">
                  <p className="font-bold text-gray-900 mb-3">📋 Manual Setup:</p>
                  <ol className="list-decimal list-inside space-y-1 text-gray-700 text-sm mb-3">
                    <li>Go to: <a href="https://console.firebase.google.com" target="_blank" rel="noopener noreferrer" className="text-blue-600 hover:underline">console.firebase.google.com</a></li>
                    <li>Select project: <strong>staf-e55a4</strong></li>
                    <li>Go to: <strong>Firestore Database → Indexes</strong></li>
                    <li>Click: <strong>Create Index</strong></li>
                    <li>Configure:
                      <div className="ml-6 mt-2 bg-gray-100 p-2 rounded text-xs font-mono">
                        Collection: <strong>shifts</strong><br/>
                        Field 1: <strong>status</strong> (Ascending)<br/>
                        Field 2: <strong>shiftStartTime</strong> (Descending)
                      </div>
                    </li>
                    <li>Click: <strong>Create</strong></li>
                    <li>Status: <em>Creating... (5-10 min)</em> → Then <strong>Enabled ✅</strong></li>
                    <li>Refresh browser once enabled</li>
                  </ol>
                </div>
              </div>
            )}
          </div>
        </div>
      </div>
    );
  };

  /**
   * Render loading skeleton
   */
  const renderLoadingSkeleton = () => (
    <div className="space-y-3">
      {[1, 2, 3].map((i) => (
        <div key={i} className="h-14 bg-gray-200 rounded animate-pulse"></div>
      ))}
    </div>
  );

  /**
   * Render empty state
   */
  const renderEmpty = () => (
    <div className="text-center py-12 bg-gray-50 rounded-lg border border-gray-200">
      <div className="text-4xl mb-3">📭</div>
      <p className="text-gray-600 font-medium">No shifts found</p>
      <p className="text-gray-500 text-sm mt-1">No {activeTab} shifts available at this time.</p>
    </div>
  );

  /**
   * Render shifts table
   */
  const renderTable = (tabShifts) => (
    <div className="overflow-x-auto border border-gray-200 rounded-lg">
      <table className="w-full">
        <thead className="bg-gray-100 border-b border-gray-200">
          <tr>
            <th className="px-6 py-3 text-left text-sm font-semibold text-gray-700">Job Title</th>
            <th className="px-6 py-3 text-left text-sm font-semibold text-gray-700">Restaurant</th>
            <th className="px-6 py-3 text-left text-sm font-semibold text-gray-700">Pay</th>
            <th className="px-6 py-3 text-left text-sm font-semibold text-gray-700">Date</th>
            <th className="px-6 py-3 text-left text-sm font-semibold text-gray-700">Status</th>
            <th className="px-6 py-3 text-left text-sm font-semibold text-gray-700">Applications</th>
          </tr>
        </thead>
        <tbody>
          {tabShifts.map((shift, idx) => (
            <tr key={shift.id || idx} className="border-b border-gray-200 hover:bg-gray-50 transition">
              <td className="px-6 py-4">
                <span className="font-semibold text-gray-900">{shift.role}</span>
              </td>
              <td className="px-6 py-4 text-gray-700">{shift.restaurantName}</td>
              <td className="px-6 py-4">
                <span className="text-green-600 font-bold">${Number(shift.payRate).toFixed(2)}/hr</span>
              </td>
              <td className="px-6 py-4 text-gray-700 text-sm">{formatDate(shift.shiftStartTime)}</td>
              <td className="px-6 py-4">
                <span
                  className={`inline-block px-3 py-1 rounded-full text-xs font-semibold ${
                    shift.status === 'open'
                      ? 'bg-green-100 text-green-800'
                      : shift.status === 'completed'
                      ? 'bg-blue-100 text-blue-800'
                      : 'bg-red-100 text-red-800'
                  }`}
                >
                  {shift.status.charAt(0).toUpperCase() + shift.status.slice(1)}
                </span>
              </td>
              <td className="px-6 py-4 text-center">
                <span className="inline-flex items-center justify-center w-8 h-8 rounded-full bg-blue-100 text-blue-700 font-bold text-sm">
                  {shift.totalApplications}
                </span>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );

  /**
   * Render tab content
   */
  const renderTabContent = (tabKey) => {
    const tabLoading = loading[tabKey];
    const tabError = errors[tabKey];
    const tabShifts = shifts[tabKey];

    if (tabError) {
      return renderError(tabError);
    }

    if (tabLoading) {
      return renderLoadingSkeleton();
    }

    if (tabShifts.length === 0) {
      return renderEmpty();
    }

    return renderTable(tabShifts);
  };

  return (
    <div className="min-h-screen bg-gray-50 p-6">
      <div className="max-w-7xl mx-auto space-y-6">
        {/* Header */}
        <div className="bg-white rounded-lg shadow-sm p-6">
          <h1 className="text-4xl font-bold text-gray-900">Jobs Monitoring</h1>
          <p className="text-gray-600 mt-2">Real-time monitoring of all shift statuses from Firestore</p>
        </div>

        {/* Tabs */}
        <div className="bg-white rounded-lg shadow-sm overflow-hidden">
          <div className="flex border-b border-gray-200">
            {[
              { key: 'active', label: '🟢 Active', icon: '' },
              { key: 'completed', label: '✅ Completed', icon: '' },
              { key: 'cancelled', label: '❌ Cancelled', icon: '' }
            ].map((tab) => (
              <button
                key={tab.key}
                onClick={() => setActiveTab(tab.key)}
                className={`flex-1 px-6 py-4 font-semibold text-center border-b-2 transition ${
                  activeTab === tab.key
                    ? 'border-blue-600 text-blue-600 bg-blue-50'
                    : 'border-transparent text-gray-600 hover:text-gray-900'
                }`}
              >
                {tab.label}
                <span className="ml-3 inline-block px-3 py-1 bg-gray-200 text-gray-800 rounded-full text-xs font-bold">
                  {shifts[tab.key].length}
                </span>
              </button>
            ))}
          </div>

          {/* Content */}
          <div className="p-6">{renderTabContent(activeTab)}</div>
        </div>
      </div>
    </div>
  );
};

export default Jobs;
