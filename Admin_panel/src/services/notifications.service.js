// Notifications service mock - operates locally without Firebase

export const notificationsService = {
  async sendNotificationToAll(title, body, target = 'all') {
    const notification = { id: 'n1', title, body, target, sentAt: new Date() };
    return notification;
  },

  async sendNotificationToWorkers(title, body) {
    return { id: 'n2', title, body, target: 'workers', sentAt: new Date() };
  },

  async sendNotificationToRestaurants(title, body) {
    return { id: 'n3', title, body, target: 'restaurants', sentAt: new Date() };
  },

  async getNotificationHistory() {
    return [
      { id: 'n1', title: 'Test', body: 'Notification history (local)', sentAt: new Date() }
    ];
  }
};
