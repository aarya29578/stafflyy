import { useState, useEffect } from 'react';
import StatCard from '../components/StatCard';
import { Users, Building2, Briefcase, TrendingUp } from 'lucide-react';
import { analyticsService } from '../services/analytics.service';

const Dashboard = () => {
  const [stats, setStats] = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const loadStats = async () => {
      try {
        const data = await analyticsService.getDashboardStats();
        setStats(data);
      } catch (error) {
        console.error('Failed to load stats:', error);
      } finally {
        setLoading(false);
      }
    };

    loadStats();
  }, []);

  if (loading) {
    return (
      <div className="p-6">
        <p className="text-center py-12">Loading dashboard...</p>
      </div>
    );
  }

  return (
    <div className="p-6 space-y-6">
      {/* Header */}
      <div>
        <h1 className="text-3xl font-bold text-gray-900">Dashboard</h1>
        <p className="text-gray-600 mt-2">Welcome back! Here's your overview.</p>
      </div>

      {/* Stats Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
        <StatCard
          title="Total Workers"
          value={stats?.totalWorkers || 0}
          icon={Users}
          trend="+12% this month"
          color="primary"
        />
        <StatCard
          title="Total Restaurants"
          value={stats?.totalRestaurants || 0}
          icon={Building2}
          trend="+5% this month"
          color="success"
        />
        <StatCard
          title="Active Jobs"
          value={stats?.activeJobs || 0}
          icon={Briefcase}
          trend="Live now"
          color="blue"
        />
        <StatCard
          title="Completed Jobs"
          value={stats?.completedJobs || 0}
          icon={TrendingUp}
          trend="All time"
          color="purple"
        />
      </div>

      {/* Charts Section */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Daily Activity */}
        <div className="card">
          <h2 className="text-lg font-bold text-gray-900 mb-4">Weekly Activity</h2>
          <div className="space-y-4">
            {['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'].map((day, idx) => (
              <div key={day} className="flex items-center gap-4">
                <div className="w-12 text-sm font-medium text-gray-600">{day}</div>
                <div className="flex-1 bg-border rounded-full h-8 overflow-hidden">
                  <div
                    className="bg-primary h-full rounded-full transition-all"
                    style={{ width: `${(idx + 1) * 12}%` }}
                  />
                </div>
                <div className="w-12 text-right text-sm text-gray-600">{(idx + 1) * 8} jobs</div>
              </div>
            ))}
          </div>
        </div>

        {/* Top Performers */}
        <div className="card">
          <h2 className="text-lg font-bold text-gray-900 mb-4">Top Earning Workers</h2>
          <div className="space-y-4">
            {[
              { name: 'John Doe', earnings: '$8,500' },
              { name: 'Jane Smith', earnings: '$7,200' },
              { name: 'Mike Johnson', earnings: '$6,800' }
            ].map((worker, idx) => (
              <div key={idx} className="flex justify-between items-center p-3 bg-subtle rounded-lg">
                <div>
                  <p className="font-medium text-gray-900">{worker.name}</p>
                  <p className="text-xs text-gray-500">Top performer</p>
                </div>
                <p className="font-bold text-primary">{worker.earnings}</p>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Quick Actions */}
      <div className="card">
        <h2 className="text-lg font-bold text-gray-900 mb-4">Quick Actions</h2>
        <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
          {[
            { label: 'Send Notification', action: 'notifications' },
            { label: 'Review KYC', action: 'kyc' },
            { label: 'Check Disputes', action: 'disputes' },
            { label: 'View Payments', action: 'payments' }
          ].map((item) => (
            <button
              key={item.action}
              className="p-4 border-2 border-primary rounded-lg text-center hover:bg-orange-50 transition"
            >
              <p className="text-sm font-medium text-primary">{item.label}</p>
            </button>
          ))}
        </div>
      </div>
    </div>
  );
};

export default Dashboard;
