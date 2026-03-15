import { useState, useEffect, useRef } from 'react';
import { kycService, KycRole } from '../services/kyc.service';
import Table from '../components/Table';
import Modal from '../components/Modal';
import { formatDate, getStatusColor, capitalize } from '../utils/formatters';

const FIELD_TYPES = ['text', 'number', 'file'];

// â”€â”€â”€ Role toggle labels â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
const ROLE_TABS = [
  { role: KycRole.RESTAURANT, label: 'Restaurant KYC' },
  { role: KycRole.WORKER,     label: 'Worker KYC' },
];

const KYC = () => {
  // â”€â”€ Role selection â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  const [selectedRole, setSelectedRole] = useState(KycRole.RESTAURANT);

  // â”€â”€ Submissions state â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  const [kycSubmissions, setKycSubmissions] = useState([]);
  const [loading, setLoading] = useState(true);
  const [selectedKYC, setSelectedKYC] = useState(null);
  const [showModal, setShowModal] = useState(false);
  const [showConfirm, setShowConfirm] = useState(false);
  const [confirmAction, setConfirmAction] = useState(null);
  const [rejectionReason, setRejectionReason] = useState('');

  // â”€â”€ Field config state â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  const [kycFields, setKycFields] = useState([]);
  const [fieldsLoading, setFieldsLoading] = useState(true);
  const [fieldsSaving, setFieldsSaving] = useState(false);
  const [newFieldLabel, setNewFieldLabel] = useState('');
  const [newFieldType, setNewFieldType] = useState('text');
  const [newFieldRequired, setNewFieldRequired] = useState(true);
  const [fieldsSaved, setFieldsSaved] = useState(false);


  const unsubRef = useRef(null);

  // (Auto-migration removed)

  // â”€â”€ Effect: re-run whenever selectedRole changes â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  useEffect(() => {
    // Reset UI for new role
    setLoading(true);
    setFieldsLoading(true);
    setKycSubmissions([]);
    setKycFields([]);
    setFieldsSaved(false);

    // Unsubscribe any previous listener
    if (unsubRef.current) {
      unsubRef.current();
      unsubRef.current = null;
    }

    // Load field config for THIS role only
    kycService.getFields(selectedRole).then(f => {
      setKycFields(f);
      setFieldsLoading(false);
    });

    // Real-time listener for pending submissions for THIS role only
    unsubRef.current = kycService.subscribeToPending(
      selectedRole,
      (data) => { setKycSubmissions(data); setLoading(false); },
      (err) => { console.error('KYC listener error:', err); setLoading(false); },
    );

    return () => {
      if (unsubRef.current) unsubRef.current();
    };
  }, [selectedRole]);

  // â”€â”€ Field management â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  const handleAddField = () => {
    const label = newFieldLabel.trim();
    if (!label) return;
    // Build id from label
    const id = label.toLowerCase().replace(/\s+/g, '_') + '_' + Date.now();
    setKycFields(prev => [...prev, { id, label, type: newFieldType, required: newFieldRequired }]);
    setNewFieldLabel('');
    setNewFieldType('text');
    setNewFieldRequired(true);
    setFieldsSaved(false);
  };

  const handleRemoveField = (idx) => {
    setKycFields(prev => prev.filter((_, i) => i !== idx));
    setFieldsSaved(false);
  };

  // Saves ONLY to kyc_configs/{selectedRole} â€” never touches the other role.
  const handleSaveFields = async () => {
    setFieldsSaving(true);
    try {
      await kycService.saveFields(selectedRole, kycFields);
      setFieldsSaved(true);
    } catch (e) {
      alert('Error saving fields: ' + e.message);
    } finally {
      setFieldsSaving(false);
    }
  };

  // (Manual migration handler removed)

  // â”€â”€ Submission actions â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  const handleViewDetails = (kyc) => { setSelectedKYC(kyc); setShowModal(true); };
  const handleApprove = (kyc) => { setSelectedKYC(kyc); setConfirmAction('approve'); setShowConfirm(true); };
  const handleReject  = (kyc) => { setSelectedKYC(kyc); setConfirmAction('reject'); setRejectionReason(''); setShowConfirm(true); };

  const confirmAction_exec = async () => {
    if (!selectedKYC) return;
    try {
      if (confirmAction === 'approve') {
        await kycService.approveKYC(selectedRole, selectedKYC.id);
      } else {
        if (!rejectionReason.trim()) { alert('Please provide a rejection reason'); return; }
        await kycService.rejectKYC(selectedRole, selectedKYC.id, rejectionReason);
      }
      setShowConfirm(false);
      setRejectionReason('');
      setSelectedKYC(null);
    } catch (error) {
      console.error('Failed to process KYC:', error);
      alert('Error: ' + error.message);
    }
  };

  // â”€â”€ Table columns (adapt label for role) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  const submitterLabel = selectedRole === KycRole.RESTAURANT ? 'Restaurant' : 'Worker';
  const columns = [
    {
      key: 'name',
      label: submitterLabel,
      sortable: true,
      render: (row) => (
        <div className="font-medium">
          {selectedRole === KycRole.RESTAURANT
            ? (row.restaurantName || row.ownerName || 'Unknown')
            : (row.workerName || row.name || 'Unknown')}
        </div>
      ),
    },
    {
      key: 'submittedAt',
      label: 'Submitted',
      render: (row) => <div className="text-gray-600">{formatDate(row.submittedAt)}</div>,
    },
    {
      key: 'status',
      label: 'Status',
      render: (row) => (
        <span className={`badge ${getStatusColor(row.status)}`}>
          {capitalize(row.status || 'pending')}
        </span>
      ),
    },
  ];

  const actions = [
    { label: 'View',    onClick: handleViewDetails, className: 'text-blue-600 hover:bg-blue-50 px-3 py-1 rounded transition' },
    { label: 'Approve', onClick: handleApprove,     className: 'text-green-600 hover:bg-green-50 px-3 py-1 rounded transition' },
    { label: 'Reject',  onClick: handleReject,      className: 'text-red-600 hover:bg-red-50 px-3 py-1 rounded transition' },
  ];

  return (
    <div className="p-6 space-y-8">

      {/* â”€â”€ Page header â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€ */}
      <div>
        <h1 className="text-3xl font-bold text-gray-900">KYC Approval</h1>
        <p className="text-gray-600 mt-2">
          Configure required fields and review KYC submissions â€” each role is strictly isolated.
        </p>
      </div>

      {/* â”€â”€ Role segmented toggle â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€ */}
      <div className="flex gap-2 bg-gray-100 p-1 rounded-xl w-fit">
        {ROLE_TABS.map(({ role, label }) => (
          <button
            key={role}
            onClick={() => setSelectedRole(role)}
            className={`px-5 py-2 rounded-lg text-sm font-semibold transition-all duration-150 ${
              selectedRole === role
                ? 'bg-white shadow text-orange-600'
                : 'text-gray-500 hover:text-gray-700'
            }`}
          >
            {label}
          </button>
        ))}
      </div>
      {/* (Migration UI removed) */}
      {/* â”€â”€ KycFieldBuilder â€” scoped to selectedRole â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€ */}
      <KycFieldBuilder
        role={selectedRole}
        fields={kycFields}
        fieldsLoading={fieldsLoading}
        fieldsSaving={fieldsSaving}
        fieldsSaved={fieldsSaved}
        newFieldLabel={newFieldLabel}
        newFieldType={newFieldType}
        newFieldRequired={newFieldRequired}
        onLabelChange={(v) => { setNewFieldLabel(v); setFieldsSaved(false); }}
        onTypeChange={setNewFieldType}
        onRequiredChange={setNewFieldRequired}
        onAddField={handleAddField}
        onRemoveField={handleRemoveField}
        onSaveFields={handleSaveFields}
      />

      {/* â”€â”€ Pending KYC Submissions â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€ */}
      <div>
        <h2 className="text-xl font-bold text-gray-800 mb-4">
          Pending {submitterLabel} KYC Submissions
        </h2>
        <Table columns={columns} data={kycSubmissions} onAction={actions} loading={loading} />
      </div>

      {/* â”€â”€ Details Modal â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€ */}
      <Modal
        isOpen={showModal}
        title={`KYC Submission Details (${capitalize(selectedRole)})`}
        onClose={() => setShowModal(false)}
        size="lg"
      >
        {selectedKYC && (
          <div className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <p className="text-sm text-gray-600 font-medium">{submitterLabel}</p>
                <p className="text-lg font-semibold">
                  {selectedRole === KycRole.RESTAURANT
                    ? (selectedKYC.restaurantName || selectedKYC.ownerName || 'â€”')
                    : (selectedKYC.workerName || selectedKYC.name || 'â€”')}
                </p>
              </div>
              <div>
                <p className="text-sm text-gray-600 font-medium">Submitted</p>
                <p className="text-lg">{formatDate(selectedKYC.submittedAt)}</p>
              </div>
              <div>
                <p className="text-sm text-gray-600 font-medium">Status</p>
                <span className={`badge ${getStatusColor(selectedKYC.status)}`}>
                  {capitalize(selectedKYC.status || 'pending')}
                </span>
              </div>
            </div>
            {selectedKYC.fields && Object.entries(selectedKYC.fields).length > 0 && (
              <div className="border-t border-gray-100 pt-4 space-y-3">
                <p className="text-sm font-semibold text-gray-700">Submitted Information</p>
                {Object.entries(selectedKYC.fields).map(([label, value]) => (
                  <div key={label}>
                    <p className="text-xs text-gray-500 font-medium">{label}</p>
                    {typeof value === 'string' && value.startsWith('https://') ? (
                      <img src={value} alt={label} className="mt-1 h-32 rounded-lg object-cover border" />
                    ) : (
                      <p className="text-base text-gray-800">{value || 'â€”'}</p>
                    )}
                  </div>
                ))}
              </div>
            )}
          </div>
        )}
      </Modal>

      {/* â”€â”€ Confirm Dialog â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€ */}
      <Modal
        isOpen={showConfirm}
        title={confirmAction === 'approve' ? 'Approve KYC' : 'Reject KYC'}
        onClose={() => setShowConfirm(false)}
        size="md"
        actions={[
          { label: 'Cancel', onClick: () => setShowConfirm(false), className: 'btn-outline' },
          {
            label: confirmAction === 'approve' ? 'Approve' : 'Reject',
            onClick: confirmAction_exec,
            className: confirmAction === 'approve' ? 'btn-success' : 'btn-danger',
          },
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
          <p className="text-gray-700">Are you sure you want to approve this KYC submission?</p>
        )}
      </Modal>
    </div>
  );
};

// â”€â”€â”€ KycFieldBuilder â€” reusable, scoped to a single role â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// Receives `role` as a prop so it is always clear which doc it targets.
// It never reads or writes to the opposite role.
function KycFieldBuilder({
  role,
  fields, fieldsLoading, fieldsSaving, fieldsSaved,
  newFieldLabel, newFieldType, newFieldRequired,
  onLabelChange, onTypeChange, onRequiredChange,
  onAddField, onRemoveField, onSaveFields,
}) {
  const roleLabel = role === KycRole.RESTAURANT ? 'Restaurant' : 'Worker';
  return (
    <div className="bg-white border border-gray-200 rounded-xl p-6 space-y-4">
      <div className="flex items-center justify-between">
        <div>
          <h2 className="text-lg font-bold text-gray-800">
            {roleLabel} KYC Field Configuration
          </h2>
          <p className="text-sm text-gray-500 mt-1">
            Fields added here apply ONLY to <strong>{roleLabel}</strong> KYC submissions.
          </p>
        </div>
        <button
          onClick={onSaveFields}
          disabled={fieldsSaving || fields.length === 0}
          className="px-4 py-2 bg-orange-600 text-white rounded-lg text-sm font-semibold disabled:opacity-50 hover:bg-orange-700 transition"
        >
          {fieldsSaving ? 'Savingâ€¦' : fieldsSaved ? 'âœ… Saved' : 'Save Fields'}
        </button>
      </div>

      {/* Existing fields list */}
      {fieldsLoading ? (
        <p className="text-sm text-gray-400">Loading fieldsâ€¦</p>
      ) : fields.length === 0 ? (
        <p className="text-sm text-gray-400 italic">
          No fields configured yet for {roleLabel} KYC. Add one below.
        </p>
      ) : (
        <div className="space-y-2">
          {fields.map((f, i) => (
            <div
              key={f.id || i}
              className="flex items-center justify-between bg-gray-50 border border-gray-200 rounded-lg px-4 py-2"
            >
              <div className="flex items-center gap-3">
                <span className="font-medium text-gray-800">{f.label}</span>
                <span className="text-xs bg-blue-100 text-blue-700 px-2 py-0.5 rounded">{f.type}</span>
                {f.required && <span className="text-xs bg-red-100 text-red-600 px-2 py-0.5 rounded">Required</span>}
              </div>
              <button
                onClick={() => onRemoveField(i)}
                className="text-red-500 hover:text-red-700 text-sm font-medium ml-4"
              >
                Remove
              </button>
            </div>
          ))}
        </div>
      )}

      {/* Add new field */}
      <div className="flex flex-wrap gap-2 items-end pt-2 border-t border-gray-100">
        <div className="flex-1 min-w-[160px]">
          <label className="text-xs text-gray-500 font-medium block mb-1">Field Label</label>
          <input
            type="text"
            value={newFieldLabel}
            onChange={e => onLabelChange(e.target.value)}
            onKeyDown={e => e.key === 'Enter' && onAddField()}
            placeholder={role === KycRole.RESTAURANT ? 'e.g. Business Registration No.' : 'e.g. National ID No.'}
            className="w-full border border-gray-300 rounded-lg px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-orange-400"
          />
        </div>
        <div>
          <label className="text-xs text-gray-500 font-medium block mb-1">Type</label>
          <select
            value={newFieldType}
            onChange={e => onTypeChange(e.target.value)}
            className="border border-gray-300 rounded-lg px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-orange-400"
          >
            {FIELD_TYPES.map(t => <option key={t} value={t}>{t}</option>)}
          </select>
        </div>
        <div className="flex items-center gap-1 pb-2">
          <input
            id={`req-check-${role}`}
            type="checkbox"
            checked={newFieldRequired}
            onChange={e => onRequiredChange(e.target.checked)}
            className="accent-orange-600"
          />
          <label htmlFor={`req-check-${role}`} className="text-sm text-gray-600">Required</label>
        </div>
        <button
          onClick={onAddField}
          disabled={!newFieldLabel.trim()}
          className="px-4 py-2 bg-gray-800 text-white rounded-lg text-sm font-semibold disabled:opacity-40 hover:bg-gray-900 transition"
        >
          + Add Field
        </button>
      </div>
    </div>
  );
}

export default KYC;
