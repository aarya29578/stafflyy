// Analytics mock service - returns static/mock data without Firebase

export const analyticsService = {
  async getDashboardStats() {
    return {
      totalWorkers: 120,
      totalRestaurants: 45,
      totalJobs: 520,
      activeJobs: 62,
      completedJobs: 400,
      pendingKYC: 5,
      pendingPayments: 3
    };
  },

  async getUsageTrends() {
    return this._getMockTrends();
  },

  async getJobDemandByCity() {
    return this._getMockJobDemand();
  },

  async getEarningsSummary() {
    return this._getMockEarnings();
  },

  _getMockTrends() {
    return {
      daily: [
        { date: 'Mon', jobs: 45, workers: 120, revenue: 2400 },
        { date: 'Tue', jobs: 52, workers: 135, revenue: 2210 },
        { date: 'Wed', jobs: 48, workers: 128, revenue: 2290 },
        { date: 'Thu', jobs: 61, workers: 150, revenue: 2000 },
        { date: 'Fri', jobs: 55, workers: 145, revenue: 2181 },
        { date: 'Sat', jobs: 72, workers: 160, revenue: 2500 },
        { date: 'Sun', jobs: 38, workers: 110, revenue: 2100 }
      ],
      monthly: [
        { month: 'Jan', jobs: 400, revenue: 24000 },
        { month: 'Feb', jobs: 380, revenue: 22100 },
        { month: 'Mar', jobs: 420, revenue: 24200 }
      ]
    };
  },

  _getMockJobDemand() {
    return [
      { city: 'Mumbai', demand: 85, jobs: 245 },
      { city: 'Delhi', demand: 72, jobs: 189 },
      { city: 'Bengaluru', demand: 68, jobs: 156 },
      { city: 'Hyderabad', demand: 55, jobs: 120 }
    ];
  },

  _getMockEarnings() {
    return {
      totalEarnings: 156250,
      totalPayouts: 142000,
      pendingPayouts: 14250,
      averageJobPay: 75.5,
      topWorkers: [
        { id: '1', name: 'John Doe', earnings: 8500 },
        { id: '2', name: 'Jane Smith', earnings: 7200 }
      ]
    };
  }
};
