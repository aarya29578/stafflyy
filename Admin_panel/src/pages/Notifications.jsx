import { useState, useEffect } from 'react';
import { notificationsService } from '../services/notifications.service';
import Modal from '../components/Modal';
import Table from '../components/Table';
import { Send, Mail, MessageCircle } from 'lucide-react';
import { formatDate, capitalize } from '../utils/formatters';

const Notifications = () => {
  const [showSendModal, setShowSendModal] = useState(false);
  const [title, setTitle] = useState('');
  const [body, setBody] = useState('');
  const [target, setTarget] = useState('all');
  const [notificationHistory, setNotificationHistory] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    loadHistory();
  }, []);

  const loadHistory = async () => {
    try {
      setLoading(true);
      const history = await notificationsService.getNotificationHistory();
      setNotificationHistory(history);
    } catch (error) {
      console.error('Failed to load history:', error);
    } finally {
      setLoading(false);
    }
  };

  const handleSendNotification = async () => {
    if (!title.trim() || !body.trim()) {
      alert('Please fill in all fields');
      return;
    }

    try {
      if (target === 'all') {
        await notificationsService.sendNotificationToAll(title, body, target);
      } else if (target === 'workers') {
        await notificationsService.sendNotificationToWorkers(title, body);
      } else if (target === 'restaurants') {
        await notificationsService.sendNotificationToRestaurants(title, body);
      }

      setTitle('');
      setBody('');
      setTarget('all');
      setShowSendModal(false);
      loadHistory();
      alert('Notification sent successfully!');
    } catch (error) {
      console.error('Failed to send notification:', error);
      alert('Failed to send notification');
    }
  };

  const columns = [
    {
      key: 'title',
      label: 'Title',
      sortable: true,
      render: (row) => <div className="font-medium">{row.title}</div>
    },
    {
      key: 'body',
      label: 'Message',
      render: (row) => <div className="text-gray-600 truncate">{row.body}</div>
    },
    {
      key: 'target',
      label: 'Target',
      render: (row) => (
        <span className={`badge ${
          row.target === 'all' ? 'bg-blue-100 text-blue-800' :
          row.target === 'workers' ? 'bg-green-100 text-green-800' :
          'bg-purple-100 text-purple-800'
        }`}>
          {capitalize(row.target)}
        </span>
      )
    },
    {
      key: 'sentAt',
      label: 'Sent',
      render: (row) => <div className="text-gray-600">{formatDate(row.sentAt)}</div>
    }
  ];

  return (
    <div className="p-6 space-y-6">
      <div className="flex justify-between items-start">
        <div>
          <h1 className="text-3xl font-bold text-gray-900">Notifications</h1>
          <p className="text-gray-600 mt-2">Send announcements and push notifications</p>
        </div>
        <button
          onClick={() => setShowSendModal(true)}
          className="btn-primary flex items-center gap-2"
        >
          <Send size={20} />
          Send Notification
        </button>
      </div>

      {/* Quick Actions */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
        <div className="card cursor-pointer hover:shadow-md transition">
          <div className="flex items-center gap-4">
            <div className="p-3 bg-blue-50 rounded-lg">
              <Mail className="text-blue-600" size={24} />
            </div>
            <div>
              <p className="text-sm text-gray-600">Send to All</p>
              <p className="text-lg font-semibold">Broadcast</p>
            </div>
          </div>
        </div>

        <div className="card cursor-pointer hover:shadow-md transition">
          <div className="flex items-center gap-4">
            <div className="p-3 bg-green-50 rounded-lg">
              <MessageCircle className="text-green-600" size={24} />
            </div>
            <div>
              <p className="text-sm text-gray-600">Workers Only</p>
              <p className="text-lg font-semibold">Targeted</p>
            </div>
          </div>
        </div>

        <div className="card cursor-pointer hover:shadow-md transition">
          <div className="flex items-center gap-4">
            <div className="p-3 bg-purple-50 rounded-lg">
              <Mail className="text-purple-600" size={24} />
            </div>
            <div>
              <p className="text-sm text-gray-600">Restaurants Only</p>
              <p className="text-lg font-semibold">Targeted</p>
            </div>
          </div>
        </div>
      </div>

      {/* Notification History */}
      <div>
        <h2 className="text-xl font-bold text-gray-900 mb-4">Recent Notifications</h2>
        <Table columns={columns} data={notificationHistory} loading={loading} />
      </div>

      {/* Send Notification Modal */}
      <Modal
        isOpen={showSendModal}
        title="Send Notification"
        onClose={() => setShowSendModal(false)}
        size="lg"
        actions={[
          {
            label: 'Cancel',
            onClick: () => setShowSendModal(false),
            className: 'btn-outline'
          },
          {
            label: 'Send',
            onClick: handleSendNotification,
            className: 'btn-primary'
          }
        ]}
      >
        <div className="space-y-4">
          <div>
            <label className="block text-sm font-medium text-gray-700 mb-2">
              Send To
            </label>
            <select
              value={target}
              onChange={(e) => setTarget(e.target.value)}
              className="input-field"
            >
              <option value="all">All Users (Workers & Restaurants)</option>
              <option value="workers">Workers Only</option>
              <option value="restaurants">Restaurants Only</option>
            </select>
          </div>

          <div>
            <label className="block text-sm font-medium text-gray-700 mb-2">
              Title
            </label>
            <input
              type="text"
              value={title}
              onChange={(e) => setTitle(e.target.value)}
              placeholder="Notification title..."
              className="input-field"
              maxLength={60}
            />
            <p className="text-xs text-gray-500 mt-1">{title.length}/60</p>
          </div>

          <div>
            <label className="block text-sm font-medium text-gray-700 mb-2">
              Message
            </label>
            <textarea
              value={body}
              onChange={(e) => setBody(e.target.value)}
              placeholder="Notification message..."
              className="input-field"
              rows="5"
              maxLength={200}
            />
            <p className="text-xs text-gray-500 mt-1">{body.length}/200</p>
          </div>

          <div className="p-4 bg-blue-50 rounded-lg">
            <p className="text-sm text-blue-900">
              <strong>Preview:</strong> Users will see "{title}" with message "{body.substring(0, 50)}..."
            </p>
          </div>
        </div>
      </Modal>
    </div>
  );
};

export default Notifications;
