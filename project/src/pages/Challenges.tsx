import { useEffect, useState } from 'react';
import { ArrowLeft, Target, Trophy, CheckCircle, Clock } from 'lucide-react';
import { supabase, Challenge, UserChallenge } from '../lib/supabase';
import { useAuth } from '../contexts/AuthContext';

interface ChallengesProps {
  onNavigate: (page: string) => void;
}

export default function Challenges({ onNavigate }: ChallengesProps) {
  const { user, refreshProfile } = useAuth();
  const [challenges, setChallenges] = useState<Challenge[]>([]);
  const [userChallenges, setUserChallenges] = useState<UserChallenge[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchData();
  }, []);

  const fetchData = async () => {
    const [challengesResult, userChallengesResult] = await Promise.all([
      supabase.from('challenges').select('*').order('points', { ascending: false }),
      supabase
        .from('user_challenges')
        .select('*, challenges(*)')
        .order('started_at', { ascending: false }),
    ]);

    if (!challengesResult.error && challengesResult.data) {
      setChallenges(challengesResult.data);
    }

    if (!userChallengesResult.error && userChallengesResult.data) {
      setUserChallenges(userChallengesResult.data);
    }

    setLoading(false);
  };

  const handleStartChallenge = async (challenge: Challenge) => {
    if (!user) return;

    const existing = userChallenges.find(
      (uc) => uc.challenge_id === challenge.id && uc.status === 'active'
    );

    if (existing) {
      alert('You have already started this challenge!');
      return;
    }

    const { error } = await supabase.from('user_challenges').insert([
      {
        user_id: user.id,
        challenge_id: challenge.id,
        status: 'active',
        progress: 0,
        target: getTargetForChallenge(challenge),
      },
    ]);

    if (!error) {
      await fetchData();
    }
  };

  const handleCompleteChallenge = async (userChallenge: UserChallenge) => {
    if (!user) return;

    const { error } = await supabase
      .from('user_challenges')
      .update({ status: 'completed', completed_at: new Date().toISOString() })
      .eq('id', userChallenge.id);

    if (!error) {
      const { data: profile } = await supabase
        .from('profiles')
        .select('ecoscore')
        .eq('id', user.id)
        .maybeSingle();

      if (profile && userChallenge.challenges) {
        const newEcoScore = (profile.ecoscore || 0) + userChallenge.challenges.points;
        await supabase
          .from('profiles')
          .update({ ecoscore: newEcoScore })
          .eq('id', user.id);
      }

      await refreshProfile();
      await fetchData();
    }
  };

  const getTargetForChallenge = (challenge: Challenge): number => {
    if (challenge.title.includes('5 times')) return 5;
    if (challenge.title.includes('3 purchases')) return 3;
    if (challenge.title.includes('7 days')) return 7;
    return 1;
  };

  const activeChallenges = userChallenges.filter((uc) => uc.status === 'active');
  const completedChallenges = userChallenges.filter((uc) => uc.status === 'completed');
  const availableChallenges = challenges.filter(
    (c) => !userChallenges.some((uc) => uc.challenge_id === c.id && uc.status === 'active')
  );

  const getCategoryIcon = (category: string) => {
    switch (category) {
      case 'transport':
        return '🚲';
      case 'shopping':
        return '🛍️';
      case 'lifestyle':
        return '🌱';
      default:
        return '✨';
    }
  };

  return (
    <div className="space-y-6">
      <button
        onClick={() => onNavigate('dashboard')}
        className="flex items-center text-gray-700 hover:text-gray-900 transition-colors"
      >
        <ArrowLeft className="w-5 h-5 mr-2" />
        Back to Dashboard
      </button>

      <div className="bg-white rounded-xl shadow-md p-6">
        <div className="flex items-center justify-between mb-6">
          <h2 className="text-2xl font-bold text-gray-900">Sustainability Challenges</h2>
          <div className="flex items-center space-x-2 bg-emerald-100 px-4 py-2 rounded-lg">
            <Trophy className="w-5 h-5 text-emerald-600" />
            <span className="font-semibold text-emerald-900">
              {completedChallenges.length} Completed
            </span>
          </div>
        </div>

        {loading ? (
          <p className="text-gray-500 text-center py-8">Loading challenges...</p>
        ) : (
          <div className="space-y-8">
            {activeChallenges.length > 0 && (
              <div>
                <h3 className="text-lg font-semibold text-gray-900 mb-4 flex items-center">
                  <Clock className="w-5 h-5 mr-2 text-emerald-600" />
                  Active Challenges
                </h3>
                <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                  {activeChallenges.map((userChallenge) => {
                    const challenge = userChallenge.challenges;
                    if (!challenge) return null;

                    const progressPercent = (userChallenge.progress / userChallenge.target) * 100;
                    const daysElapsed = Math.floor(
                      (new Date().getTime() - new Date(userChallenge.started_at).getTime()) /
                        (1000 * 60 * 60 * 24)
                    );
                    const daysRemaining = challenge.duration_days - daysElapsed;

                    return (
                      <div
                        key={userChallenge.id}
                        className="bg-gradient-to-br from-emerald-50 to-teal-50 rounded-xl p-6 border-2 border-emerald-200"
                      >
                        <div className="flex items-start justify-between mb-3">
                          <div className="flex items-center space-x-2">
                            <span className="text-3xl">{getCategoryIcon(challenge.category)}</span>
                            <div>
                              <h4 className="font-bold text-gray-900">{challenge.title}</h4>
                              <p className="text-sm text-gray-600">{challenge.description}</p>
                            </div>
                          </div>
                        </div>

                        <div className="mb-4">
                          <div className="flex justify-between text-sm text-gray-700 mb-2">
                            <span>Progress: {userChallenge.progress} / {userChallenge.target}</span>
                            <span>{progressPercent.toFixed(0)}%</span>
                          </div>
                          <div className="w-full bg-gray-200 rounded-full h-2">
                            <div
                              className="bg-emerald-600 h-2 rounded-full transition-all"
                              style={{ width: `${Math.min(progressPercent, 100)}%` }}
                            />
                          </div>
                        </div>

                        <div className="flex items-center justify-between">
                          <div className="text-sm text-gray-600">
                            {daysRemaining > 0 ? `${daysRemaining} days left` : 'Expired'}
                          </div>
                          <button
                            onClick={() => handleCompleteChallenge(userChallenge)}
                            className="bg-emerald-600 hover:bg-emerald-700 text-white px-4 py-2 rounded-lg text-sm font-semibold transition-colors"
                          >
                            Mark Complete
                          </button>
                        </div>

                        <div className="mt-3 flex items-center text-sm font-semibold text-emerald-700">
                          <Trophy className="w-4 h-4 mr-1" />
                          +{challenge.points} EcoScore Points
                        </div>
                      </div>
                    );
                  })}
                </div>
              </div>
            )}

            {availableChallenges.length > 0 && (
              <div>
                <h3 className="text-lg font-semibold text-gray-900 mb-4 flex items-center">
                  <Target className="w-5 h-5 mr-2 text-gray-600" />
                  Available Challenges
                </h3>
                <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                  {availableChallenges.map((challenge) => (
                    <div
                      key={challenge.id}
                      className="bg-white rounded-xl p-6 border-2 border-gray-200 hover:border-emerald-200 transition-colors"
                    >
                      <div className="flex items-start space-x-3 mb-4">
                        <span className="text-3xl">{getCategoryIcon(challenge.category)}</span>
                        <div>
                          <h4 className="font-bold text-gray-900">{challenge.title}</h4>
                          <p className="text-sm text-gray-600">{challenge.description}</p>
                        </div>
                      </div>

                      <div className="flex items-center justify-between mb-4">
                        <div className="text-sm text-gray-600">
                          Duration: {challenge.duration_days} days
                        </div>
                        <div className="flex items-center text-sm font-semibold text-emerald-700">
                          <Trophy className="w-4 h-4 mr-1" />
                          +{challenge.points} Points
                        </div>
                      </div>

                      <button
                        onClick={() => handleStartChallenge(challenge)}
                        className="w-full bg-emerald-600 hover:bg-emerald-700 text-white px-4 py-2 rounded-lg font-semibold transition-colors"
                      >
                        Start Challenge
                      </button>
                    </div>
                  ))}
                </div>
              </div>
            )}

            {completedChallenges.length > 0 && (
              <div>
                <h3 className="text-lg font-semibold text-gray-900 mb-4 flex items-center">
                  <CheckCircle className="w-5 h-5 mr-2 text-green-600" />
                  Completed Challenges
                </h3>
                <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                  {completedChallenges.map((userChallenge) => {
                    const challenge = userChallenge.challenges;
                    if (!challenge) return null;

                    return (
                      <div
                        key={userChallenge.id}
                        className="bg-gray-50 rounded-xl p-6 border-2 border-gray-200 opacity-75"
                      >
                        <div className="flex items-start space-x-3 mb-3">
                          <span className="text-3xl">{getCategoryIcon(challenge.category)}</span>
                          <div>
                            <h4 className="font-bold text-gray-900">{challenge.title}</h4>
                            <p className="text-sm text-gray-600">{challenge.description}</p>
                          </div>
                        </div>

                        <div className="flex items-center justify-between">
                          <div className="flex items-center text-green-600">
                            <CheckCircle className="w-5 h-5 mr-2" />
                            <span className="font-semibold">Completed</span>
                          </div>
                          <div className="flex items-center text-sm font-semibold text-gray-600">
                            <Trophy className="w-4 h-4 mr-1" />
                            +{challenge.points} Points Earned
                          </div>
                        </div>
                      </div>
                    );
                  })}
                </div>
              </div>
            )}
          </div>
        )}
      </div>
    </div>
  );
}
