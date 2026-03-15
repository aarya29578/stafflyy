import { useState, useEffect } from 'react';
import { analyticsService } from '../services/analytics.service';
import StatCard from '../components/StatCard';
import { TrendingUp, Users, Building2, Briefcase } from 'lucide-react';
import { formatCurrency } from '../utils/formatters';

const Analytics = () => {
  const [stats, setStats] = useState(null);
  const [trends, setTrends] = useState(null);
  const [cities, setCities] = useState(null);
  const [earnings, setEarnings] = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    loadAnalytics();
  }, []);

  const loadAnalytics = async () => {
    try {
      setLoading(true);
      const [dashboardStats, usageTrends, jobDemand, earningsSummary] = await Promise.all([
        analyticsService.getDashboardStats(),
        analyticsService.getUsageTrends(),
        analyticsService.getJobDemandByCity(),
        analyticsService.getEarningsSummary()
      ]);
      setStats(dashboardStats);
      setTrends(usageTrends);
      setCities(jobDemand);
      setEarnings(earningsSummary);
    } catch (error) {
      console.error('Failed to load analytics:', error);
    } finally {
      setLoading(false);
    }
  };

  if (loading) {
    return (
      <div className="p-6">
        <p className="text-center py-12">Loading analytics...</p>
      </div>
    );
  }

  return (
    <div className="p-6 space-y-6">
      {/* Header */}
      <div>
        <h1 className="text-3xl font-bold text-gray-900">Analytics</h1>
        <p className="text-gray-600 mt-2">Platform insights and metrics</p>
      </div>

      {/* Top Stats */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
        <StatCard
          title="Total Workers"
          value={stats?.totalWorkers || 0}
          icon={Users}
          color="primary"
        />
        <StatCard
          title="Total Restaurants"
          value={stats?.totalRestaurants || 0}
          icon={Building2}
          color="success"
        />
        <StatCard
          title="Active Jobs"
          value={stats?.activeJobs || 0}
          icon={Briefcase}
          color="blue"
        />
        <StatCard
          title="Total Earnings"
          value={formatCurrency(earnings?.totalEarnings || 0)}
          icon={TrendingUp}
          color="purple"
        />
      </div>

      {/* Charts */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Weekly Trends */}
        <div className="card">
          <h2 className="text-lg font-bold text-gray-900 mb-4">Weekly Jobs Trend</h2>
          <div className="space-y-4">
            {trends?.daily.map((day, idx) => (
              <div key={idx} className="space-y-2">
                <div className="flex justify-between text-sm">
                  <span className="font-medium">{day.date}</span>
                  <span className="text-gray-600">{day.jobs} jobs</span>
                </div>
                <div className="w-full bg-border rounded-full h-2">
                  <div
                    className="bg-primary h-full rounded-full"
                    style={{ width: `${(day.jobs / 80) * 100}%` }}
                  />
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Top Earning Workers */}
        <div className="card">
          <h2 className="text-lg font-bold text-gray-900 mb-4">Top Earning Workers</h2>
          <div className="space-y-4">
            {earnings?.topWorkers.map((worker, idx) => (
              <div key={idx} className="flex justify-between items-center p-3 bg-subtle rounded-lg">
                <div>
                  <p className="font-medium text-gray-900">#{idx + 1} {worker.name}</p>
                  <p className="text-xs text-gray-500">Top performer</p>
                </div>
                <p className="font-bold text-primary">{formatCurrency(worker.earnings)}</p>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Job Demand Heatmap */}
      <div className="card">
        <h2 className="text-lg font-bold text-gray-900 mb-4">Job Demand by City</h2>
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          {cities?.map((city, idx) => (
            <div key={idx} className="p-4 border border-border rounded-lg">
              <div className="flex justify-between items-start mb-3">
                <div>
                  <p className="font-medium text-gray-900">{city.city}</p>
                  <p className="text-sm text-gray-600">{city.jobs} active jobs</p>
                </div>
                <span className="text-sm font-bold text-primary">{city.demand}%</span>
              </div>
              <div className="w-full bg-border rounded-full h-2">
                <div
                  className="h-full rounded-full"
                  style={{
                    width: `${city.demand}%`,
                    background: `linear-gradient(90deg, #BF5700, #FF8C00)`
                  }}
                />
              </div>
            </div>
          ))}
        </div>
      </div>

      {/* Monthly Revenue */}
      <div className="card">
        <h2 className="text-lg font-bold text-gray-900 mb-4">Monthly Revenue Trend</h2>
        <div className="space-y-6">
          {trends?.monthly.map((month, idx) => (
            <div key={idx} className="space-y-2">
              <div className="flex justify-between text-sm">
                <span className="font-medium">{month.month}</span>
                <span className="text-primary font-bold">{formatCurrency(month.revenue)}</span>
              </div>
              <div className="flex gap-2">
                <div className="flex-1 bg-border rounded-full h-3">
                  <div
                    className="bg-primary h-full rounded-full"
                    style={{ width: `${(month.revenue / 32000) * 100}%` }}
                  />
                </div>
                <div className="text-xs text-gray-600 w-12 text-right">{month.jobs} jobs</div>
              </div>
            </div>
          ))}
        </div>
      </div>

      {/* Summary Cards */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
        <div className="card">
          <p className="text-gray-600 text-sm font-medium">Total Payouts</p>
          <p className="text-3xl font-bold text-green-600 mt-2">
            {formatCurrency(earnings?.totalPayouts || 0)}
          </p>
        </div>
        <div className="card">
          <p className="text-gray-600 text-sm font-medium">Pending Payouts</p>
          <p className="text-3xl font-bold text-orange-600 mt-2">
            {formatCurrency(earnings?.pendingPayouts || 0)}
          </p>
        </div>
        <div className="card">
          <p className="text-gray-600 text-sm font-medium">Average Job Pay</p>
          <p className="text-3xl font-bold text-blue-600 mt-2">
            {formatCurrency(earnings?.averageJobPay || 0)}
          </p>
        </div>
      </div>
    </div>
  );
};

export default Analytics;
