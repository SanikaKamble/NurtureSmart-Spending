import { Leaf } from 'lucide-react';

interface WelcomeProps {
  onNavigate: (page: 'login' | 'signup') => void;
}

export default function Welcome({ onNavigate }: WelcomeProps) {
  return (
    <div className="min-h-screen bg-gradient-to-br from-emerald-50 to-teal-100 flex items-center justify-center p-4">
      <div className="max-w-md w-full text-center space-y-8">
        <div className="flex justify-center">
          <div className="bg-emerald-600 p-4 rounded-full">
            <Leaf className="w-16 h-16 text-white" />
          </div>
        </div>

        <div className="space-y-3">
          <h1 className="text-4xl font-bold text-gray-900">Nurture</h1>
          <p className="text-xl text-gray-700">Spend Smarter. Live Greener.</p>
          <p className="text-gray-600">
            Track your expenses, boost your sustainability score, and make every purchase count for the planet.
          </p>
        </div>

        <div className="space-y-3 pt-4">
          <button
            onClick={() => onNavigate('login')}
            className="w-full bg-emerald-600 hover:bg-emerald-700 text-white font-semibold py-3 px-6 rounded-lg transition-colors"
          >
            Login
          </button>
          <button
            onClick={() => onNavigate('signup')}
            className="w-full bg-white hover:bg-gray-50 text-emerald-600 font-semibold py-3 px-6 rounded-lg border-2 border-emerald-600 transition-colors"
          >
            Sign Up
          </button>
        </div>
      </div>
    </div>
  );
}
