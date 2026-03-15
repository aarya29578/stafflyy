import { useState } from 'react';
import { Mail, Lock, AlertCircle } from 'lucide-react';
import { signInAnonymously } from 'firebase/auth';
import { authService } from '../services/auth.service';
import { auth } from '../services/firebase';
import { useNavigate } from 'react-router-dom';

const Login = () => {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);
  const navigate = useNavigate();

  const handleLogin = async (e) => {
    e.preventDefault();
    setError('');
    setLoading(true);

    try {
      await authService.login(email, password);
      navigate('/dashboard');
    } catch (err) {
      setError(err.message || 'Login failed');
    } finally {
      setLoading(false);
    }
  };

  const handleSkipLogin = async () => {
    setError('');
    setLoading(true);
    try {
      // Sign in anonymously so Firestore rules (isAuthenticated) pass
      await signInAnonymously(auth);
      // Enable demo mode - bypass email/password auth check in App.jsx
      localStorage.setItem('demoMode', 'true');
      navigate('/dashboard');
    } catch (err) {
      setError(err.message || 'Skip login failed');
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-primary to-orange-900 flex items-center justify-center p-4">
      <div className="w-full max-w-md">
        <div className="bg-white rounded-lg shadow-xl p-8">
          <div className="text-center mb-8">
            <h1 className="text-4xl font-bold text-primary mb-2">Staffly</h1>
            <p className="text-gray-600">Admin Panel</p>
          </div>

          <form onSubmit={handleLogin} className="space-y-6">
            {error && (
              <div className="p-4 bg-red-50 border border-red-200 rounded-lg flex gap-3 text-red-700">
                <AlertCircle size={20} className="flex-shrink-0" />
                <p className="text-sm">{error}</p>
              </div>
            )}

            <div>
              <label className="block text-sm font-medium text-gray-700 mb-2">
                Email Address
              </label>
              <div className="relative">
                <Mail className="absolute left-3 top-3 text-gray-400" size={20} />
                <input
                  type="email"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  placeholder="admin@staffly.com"
                  className="input-field pl-10"
                  required
                />
              </div>
            </div>

            <div>
              <label className="block text-sm font-medium text-gray-700 mb-2">
                Password
              </label>
              <div className="relative">
                <Lock className="absolute left-3 top-3 text-gray-400" size={20} />
                <input
                  type="password"
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  placeholder="••••••••"
                  className="input-field pl-10"
                  required
                />
              </div>
            </div>

            <button
              type="submit"
              disabled={loading}
              className="btn-primary w-full py-3 font-semibold"
            >
              {loading ? 'Signing in...' : 'Sign In'}
            </button>
            <button
              type="button"
              onClick={handleSkipLogin}
              disabled={loading}
              className="mt-3 w-full py-2 border border-dashed text-sm text-gray-700 rounded-lg"
            >
              {loading ? 'Signing in...' : 'Skip Sign In (Demo)'}
            </button>
          </form>

          <p className="text-center text-sm text-gray-600 mt-6">
            Demo: Use Firebase credentials to login
          </p>
        </div>
      </div>
    </div>
  );
};

export default Login;
