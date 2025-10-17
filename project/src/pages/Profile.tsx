import { useState, useEffect } from 'react';
import { ArrowLeft, User, Mail, Trophy, Leaf, LogOut, Award } from 'lucide-react';
import { useAuth } from '../contexts/AuthContext';
import { supabase, UserChallenge } from '../lib/supabase';

interface ProfileProps {
  onNavigate: (page: string) => void;
}

export default function Profile({ onNavigate }: ProfileProps) {
  const { user, profile, signOut } = useAuth();
  const [completedChallenges, setCompletedChallenges] = useState<UserChallenge[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchCompletedChallenges();
  }, []);

  const fetchCompletedChallenges = async () => {
    const { data, error } = await supabase
      .from('user_challenges')
      .select('*, challenges(*)')
      .eq('status', 'completed')
      .order('completed_at', { ascending: false });

    if (!error && data) {
      setCompletedChallenges(data);
    }

    setLoading(false);
  };

  const handleSignOut = async () => {
    await signOut();
  };

  const getEcoScoreLevel = (score: number) => {
    if (score >= 200) return { level: 'Eco Champion', color: 'emerald', icon: '🏆' };
    if (score >= 100) return { level: 'Green Leader', color: 'teal', icon: '⭐' };
    if (score >= 50) return { level: 'Eco Warrior', color: 'green', icon: '🌟' };
    return { level: 'Getting Started', color: 'gray', icon: '🌱' };
  };

  const ecoLevel = getEcoScoreLevel(profile?.ecoscore || 0);
  const totalPoints = completedChallenges.reduce(
    (sum, uc) => sum + (uc.challenges?.points || 0),
    0
  );

  return (
    <div className="space-y-6">
      <button
        onClick={() => onNavigate('dashboard')}
        className="flex items-center text-gray-700 hover:text-gray-900 transition-colors"
      >
        <ArrowLeft className="w-5 h-5 mr-2" />
        Back to Dashboard
      </button>

      <div className="bg-white rounded-xl shadow-md overflow-hidden">
        <div className="bg-gradient-to-r from-emerald-600 to-teal-600 px-6 py-8">
          <div className="flex items-center space-x-4">
            <div className="bg-white p-4 rounded-full">
              <User className="w-12 h-12 text-emerald-600" />
            </div>
            <div className="text-white">
              <h2 className="text-2xl font-bold">{profile?.name}</h2>
              <p className="text-emerald-100">{user?.email}</p>
            </div>
          </div>
        </div>

        <div className="p-6 space-y-6">
          <div>
            <h3 className="text-lg font-semibold text-gray-900 mb-4">Account Details</h3>
            <div className="space-y-3">
              <div className="flex items-center p-3 bg-gray-50 rounded-lg">
                <User className="w-5 h-5 text-gray-600 mr-3" />
                <div>
                  <p className="text-sm text-gray-600">Full Name</p>
                  <p className="font-medium text-gray-900">{profile?.name}</p>
                </div>
              </div>
              <div className="flex items-center p-3 bg-gray-50 rounded-lg">
                <Mail className="w-5 h-5 text-gray-600 mr-3" />
                <div>
                  <p className="text-sm text-gray-600">Email Address</p>
                  <p className="font-medium text-gray-900">{user?.email}</p>
                </div>
              </div>
            </div>
          </div>

          <div>
            <h3 className="text-lg font-semibold text-gray-900 mb-4">EcoScore Status</h3>
            <div className="bg-gradient-to-br from-emerald-50 to-teal-50 rounded-xl p-6 border-2 border-emerald-200">
              <div className="flex items-center justify-between mb-4">
                <div className="flex items-center space-x-3">
                  <span className="text-4xl">{ecoLevel.icon}</span>
                  <div>
                    <p className="text-2xl font-bold text-gray-900">{profile?.ecoscore || 0}</p>
                    <p className="text-sm text-gray-600">Total EcoScore</p>
                  </div>
                </div>
                <div className={`px-4 py-2 rounded-lg bg-${ecoLevel.color}-100 border border-${ecoLevel.color}-300`}>
                  <p className={`text-sm font-semibold text-${ecoLevel.color}-700`}>
                    {ecoLevel.level}
                  </p>
                </div>
              </div>

              <div className="space-y-2 text-sm text-gray-700">
                <p>🌱 Getting Started: 0-49 points</p>
                <p>🌟 Eco Warrior: 50-99 points</p>
                <p>⭐ Green Leader: 100-199 points</p>
                <p>🏆 Eco Champion: 200+ points</p>
              </div>
            </div>
          </div>

          <div>
            <h3 className="text-lg font-semibold text-gray-900 mb-4 flex items-center">
              <Trophy className="w-5 h-5 mr-2 text-emerald-600" />
              Achievements
            </h3>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-4 mb-4">
              <div className="bg-gradient-to-br from-yellow-50 to-amber-50 rounded-lg p-4 border border-yellow-200">
                <div className="flex items-center space-x-3">
                  <Trophy className="w-8 h-8 text-yellow-600" />
                  <div>
                    <p className="text-2xl font-bold text-gray-900">
                      {completedChallenges.length}
                    </p>
                    <p className="text-sm text-gray-600">Challenges Completed</p>
                  </div>
                </div>
              </div>

              <div className="bg-gradient-to-br from-emerald-50 to-green-50 rounded-lg p-4 border border-emerald-200">
                <div className="flex items-center space-x-3">
                  <Award className="w-8 h-8 text-emerald-600" />
                  <div>
                    <p className="text-2xl font-bold text-gray-900">{totalPoints}</p>
                    <p className="text-sm text-gray-600">Points from Challenges</p>
                  </div>
                </div>
              </div>
            </div>

            {loading ? (
              <p className="text-gray-500 text-center py-4">Loading achievements...</p>
            ) : completedChallenges.length > 0 ? (
              <div className="space-y-2">
                <p className="text-sm font-medium text-gray-700 mb-2">Recent Achievements:</p>
                {completedChallenges.slice(0, 5).map((uc) => {
                  const challenge = uc.challenges;
                  if (!challenge) return null;

                  return (
                    <div
                      key={uc.id}
                      className="flex items-center justify-between p-3 bg-gray-50 rounded-lg"
                    >
                      <div className="flex items-center space-x-3">
                        <div className="bg-emerald-100 p-2 rounded-full">
                          <Trophy className="w-4 h-4 text-emerald-600" />
                        </div>
                        <div>
                          <p className="font-medium text-gray-900">{challenge.title}</p>
                          <p className="text-xs text-gray-500">
                            Completed {new Date(uc.completed_at || '').toLocaleDateString()}
                          </p>
                        </div>
                      </div>
                      <div className="text-emerald-600 font-semibold text-sm">
                        +{challenge.points}
                      </div>
                    </div>
                  );
                })}
              </div>
            ) : (
              <div className="text-center py-8 bg-gray-50 rounded-lg">
                <p className="text-gray-500 mb-2">No achievements yet</p>
                <button
                  onClick={() => onNavigate('challenges')}
                  className="text-emerald-600 hover:text-emerald-700 font-semibold"
                >
                  Start a challenge
                </button>
              </div>
            )}
          </div>

          <button
            onClick={handleSignOut}
            className="w-full bg-red-600 hover:bg-red-700 text-white font-semibold py-3 px-6 rounded-lg transition-colors flex items-center justify-center"
          >
            <LogOut className="w-5 h-5 mr-2" />
            Sign Out
          </button>
        </div>
      </div>
    </div>
  );
}
