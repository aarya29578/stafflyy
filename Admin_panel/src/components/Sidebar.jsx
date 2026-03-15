import { useNavigate, useLocation } from 'react-router-dom';
import {
  LayoutDashboard,
  Building2,
  MapPin,
  Users,
  FileCheck,
  BookOpen,
  Briefcase,
  AlertCircle,
  DollarSign,
  Bell,
  BarChart3,
  X
} from 'lucide-react';
import { ROUTES } from '../utils/constants';

const menuItems = [
  { label: 'Dashboard', icon: LayoutDashboard, route: ROUTES.DASHBOARD },
  { label: 'Restaurants', icon: Building2, route: ROUTES.RESTAURANTS },
  { label: 'Branches', icon: MapPin, route: ROUTES.BRANCHES },
  { label: 'Workers', icon: Users, route: ROUTES.WORKERS },
  { label: 'KYC Approval', icon: FileCheck, route: ROUTES.KYC },
  { label: 'Training', icon: BookOpen, route: ROUTES.TRAINING },
  { label: 'Jobs', icon: Briefcase, route: ROUTES.JOBS },
  { label: 'Disputes', icon: AlertCircle, route: ROUTES.DISPUTES },
  { label: 'Payments', icon: DollarSign, route: ROUTES.PAYMENTS },
  { label: 'Notifications', icon: Bell, route: ROUTES.NOTIFICATIONS },
  { label: 'Analytics', icon: BarChart3, route: ROUTES.ANALYTICS }
];

const Sidebar = ({ isOpen, closeSidebar }) => {
  const navigate = useNavigate();
  const location = useLocation();

  const handleNavigate = (route) => {
    navigate(route);
    closeSidebar();
  };

  return (
    <>
      {/* Mobile overlay */}
      {isOpen && (
        <div
          className="fixed inset-0 bg-black bg-opacity-50 lg:hidden z-40"
          onClick={closeSidebar}
        />
      )}

      {/* Sidebar */}
      <aside
        className={`fixed left-0 top-0 h-screen w-64 bg-white border-r border-border overflow-y-auto transition-transform duration-300 z-40 lg:translate-x-0 lg:relative ${
          isOpen ? 'translate-x-0' : '-translate-x-full'
        }`}
      >
        <div className="p-6 flex justify-between items-center lg:hidden">
          <h1 className="text-xl font-bold text-primary">Staffly</h1>
          <button onClick={closeSidebar} className="p-2 hover:bg-subtle rounded-lg">
            <X size={20} />
          </button>
        </div>

        <nav className="p-6 space-y-2">
          {menuItems.map((item) => {
            const isActive = location.pathname === item.route;
            return (
              <button
                key={item.route}
                onClick={() => handleNavigate(item.route)}
                className={`sidebar-item w-full text-left ${isActive ? 'active' : ''}`}
              >
                <item.icon size={20} />
                <span>{item.label}</span>
              </button>
            );
          })}
        </nav>
      </aside>
    </>
  );
};

export default Sidebar;
