// Dispute service mock - returns sample disputes without Firebase

export const disputeService = {
  async getAllDisputes() {
    return [
      { id: 'd1', title: 'Payment dispute', status: 'open', createdAt: new Date() }
    ];
  },

  async getDisputeById(disputeId) {
    return { id: disputeId, title: 'Sample dispute', status: 'open' };
  },

  async resolveDispute(disputeId, resolution, winner) {
    return true;
  },

  async getOpenDisputesCount() {
    return 1;
  }
};
