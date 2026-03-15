import { AlertTriangle } from 'lucide-react';
import Modal from './Modal';

const ConfirmDialog = ({ isOpen, title, message, onConfirm, onCancel, isDangerous = false }) => {
  return (
    <Modal
      isOpen={isOpen}
      title={title}
      onClose={onCancel}
      size="sm"
      actions={[
        {
          label: 'Cancel',
          onClick: onCancel,
          className: 'btn-outline'
        },
        {
          label: 'Confirm',
          onClick: onConfirm,
          className: isDangerous ? 'btn-danger' : 'btn-primary'
        }
      ]}
    >
      <div className="flex gap-4">
        {isDangerous && <AlertTriangle className="text-red-600 flex-shrink-0" size={24} />}
        <p className="text-gray-700">{message}</p>
      </div>
    </Modal>
  );
};

export default ConfirmDialog;
