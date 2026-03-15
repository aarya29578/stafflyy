import React, { useState, useEffect } from 'react';
import { motion, AnimatePresence } from 'motion/react';
import SplashScreen from './components/screens/SplashScreen';
import OnboardingScreen from './components/screens/OnboardingScreen';
import PermissionsScreen from './components/screens/PermissionsScreen';
import LoginScreen from './components/screens/LoginScreen';
import OTPScreen from './components/screens/OTPScreen';
import HomeScreen from './components/screens/HomeScreen';
import NotificationsScreen from './components/screens/NotificationsScreen';
import FavoritesScreen from './components/screens/FavoritesScreen';
import PostShiftScreen from './components/screens/PostShiftScreen';
import ApplicationsScreen from './components/screens/ApplicationsScreen';
import WorkerProfileScreen from './components/screens/WorkerProfileScreen';
import ChatScreen from './components/screens/ChatScreen';
import ActiveShiftsScreen from './components/screens/ActiveShiftsScreen';
import MapScreen from './components/screens/MapScreen';
import PaymentReleaseScreen from './components/screens/PaymentReleaseScreen';
import PaymentHistoryScreen from './components/screens/PaymentHistoryScreen';
import AnalyticsScreen from './components/screens/AnalyticsScreen';
import ProfileScreen from './components/screens/ProfileScreen';
import KYCScreen from './components/screens/KYCScreen';
import SettingsScreen from './components/screens/SettingsScreen';
import BranchManagementScreen from './components/screens/BranchManagementScreen';
import LogoutScreen from './components/screens/LogoutScreen';

export type Screen = 
  | 'splash'
  | 'onboarding'
  | 'permissions'
  | 'login'
  | 'otp'
  | 'home'
  | 'notifications'
  | 'favorites'
  | 'post-shift'
  | 'applications'
  | 'worker-profile'
  | 'chat'
  | 'active-shifts'
  | 'map'
  | 'payment-release'
  | 'payment-history'
  | 'analytics'
  | 'profile'
  | 'kyc'
  | 'settings'
  | 'branch-management'
  | 'logout';

export interface NavigationContextType {
  currentScreen: Screen;
  navigate: (screen: Screen, data?: any) => void;
  goBack: () => void;
  screenData: any;
}

export const NavigationContext = React.createContext<NavigationContextType>({
  currentScreen: 'splash',
  navigate: () => {},
  goBack: () => {},
  screenData: null,
});

export default function App() {
  const [currentScreen, setCurrentScreen] = useState<Screen>('splash');
  const [screenData, setScreenData] = useState<any>(null);
  const [history, setHistory] = useState<Screen[]>(['splash']);
  const [direction, setDirection] = useState(1);

  const navigate = (screen: Screen, data?: any) => {
    setDirection(1);
    setCurrentScreen(screen);
    setScreenData(data || null);
    setHistory(prev => [...prev, screen]);
  };

  const goBack = () => {
    if (history.length > 1) {
      setDirection(-1);
      const newHistory = history.slice(0, -1);
      setHistory(newHistory);
      setCurrentScreen(newHistory[newHistory.length - 1]);
      setScreenData(null);
    }
  };

  const slideVariants = {
    enter: (direction: number) => ({
      x: direction > 0 ? '100%' : '-100%',
      opacity: 0,
    }),
    center: {
      x: 0,
      opacity: 1,
    },
    exit: (direction: number) => ({
      x: direction > 0 ? '-100%' : '100%',
      opacity: 0,
    }),
  };

  const renderScreen = () => {
    switch (currentScreen) {
      case 'splash': return <SplashScreen />;
      case 'onboarding': return <OnboardingScreen />;
      case 'permissions': return <PermissionsScreen />;
      case 'login': return <LoginScreen />;
      case 'otp': return <OTPScreen />;
      case 'home': return <HomeScreen />;
      case 'notifications': return <NotificationsScreen />;
      case 'favorites': return <FavoritesScreen />;
      case 'post-shift': return <PostShiftScreen />;
      case 'applications': return <ApplicationsScreen />;
      case 'worker-profile': return <WorkerProfileScreen />;
      case 'chat': return <ChatScreen />;
      case 'active-shifts': return <ActiveShiftsScreen />;
      case 'map': return <MapScreen />;
      case 'payment-release': return <PaymentReleaseScreen />;
      case 'payment-history': return <PaymentHistoryScreen />;
      case 'analytics': return <AnalyticsScreen />;
      case 'profile': return <ProfileScreen />;
      case 'kyc': return <KYCScreen />;
      case 'settings': return <SettingsScreen />;
      case 'branch-management': return <BranchManagementScreen />;
      case 'logout': return <LogoutScreen />;
      default: return <SplashScreen />;
    }
  };

  return (
    <NavigationContext.Provider value={{ currentScreen, navigate, goBack, screenData }}>
      <div className="min-h-screen bg-gray-100 flex items-center justify-center p-4">
        <div className="relative w-full max-w-[390px] h-[844px] bg-white rounded-[40px] shadow-2xl overflow-hidden">
          <AnimatePresence mode="wait" custom={direction}>
            <motion.div
              key={currentScreen}
              custom={direction}
              variants={slideVariants}
              initial="enter"
              animate="center"
              exit="exit"
              transition={{
                x: { type: 'spring', stiffness: 300, damping: 30 },
                opacity: { duration: 0.2 },
              }}
              className="absolute inset-0"
            >
              {renderScreen()}
            </motion.div>
          </AnimatePresence>
        </div>
      </div>
    </NavigationContext.Provider>
  );
}
