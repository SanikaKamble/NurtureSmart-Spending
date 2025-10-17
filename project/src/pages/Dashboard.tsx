import { useEffect, useState } from 'react';
import { TrendingUp, TrendingDown, Wallet, Leaf, Plus } from 'lucide-react';
import { useAuth } from '../contexts/AuthContext';
import { supabase, Transaction } from '../lib/supabase';

interface DashboardProps {
  onNavigate: (page: string) => void;
}

export default function Dashboard({ onNavigate }: DashboardProps) {
  const { profile, refreshProfile } = useAuth();
  const [transactions, setTransactions] = useState<Transaction[]>([]);
  const [totalIncome, setTotalIncome] = useState(0);
  const [totalExpense, setTotalExpense] = useState(0);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchTransactions();
  }, []);

  const fetchTransactions = async () => {
    const { data, error } = await supabase
      .from('transactions')
      .select('*')
      .order('date', { ascending: false })
      .limit(10);

    if (!error && data) {
      setTransactions(data);

      const income = data
        .filter(t => t.type === 'income')
        .reduce((sum, t) => sum + Number(t.amount), 0);

      const expense = data
        .filter(t => t.type === 'expense')
        .reduce((sum, t) => sum + Number(t.amount), 0);

      setTotalIncome(income);
      setTotalExpense(expense);
    }

    setLoading(false);
  };

  const balance = totalIncome - totalExpense;

  const getEcoScoreLevel = (score: number) => {
    if (score >= 200) return { level: 'Eco Champion', color: 'text-emerald-700', bg: 'bg-emerald-100' };
    if (score >= 100) return { level: 'Green Leader', color: 'text-teal-700', bg: 'bg-teal-100' };
    if (score >= 50) return { level: 'Eco Warrior', color: 'text-green-700', bg: 'bg-green-100' };
    return { level: 'Getting Started', color: 'text-gray-700', bg: 'bg-gray-100' };
  };

  const ecoLevel = getEcoScoreLevel(profile?.ecoscore || 0);

  const sustainabilityTips = [
    "Use reusable bags to reduce plastic waste",
    "Choose public transport or bike when possible",
    "Buy from local, sustainable brands",
    "Invest in quality items that last longer",
    "Reduce single-use plastics in your daily purchases"
  ];

  const randomTip = sustainabilityTips[Math.floor(Math.random() * sustainabilityTips.length)];

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-gray-900">Dashboard</h1>
          <p className="text-gray-600">Welcome back, {profile?.name}!</p>
        </div>
        <button
          onClick={() => onNavigate('add-transaction')}
          className="bg-emerald-600 hover:bg-emerald-700 text-white px-4 py-2 rounded-lg flex items-center transition-colors"
        >
          <Plus className="w-5 h-5 mr-2" />
          Add Transaction
        </button>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
        <div className="bg-white rounded-xl shadow-md p-6 border-l-4 border-emerald-600">
          <div className="flex items-center justify-between mb-2">
            <h3 className="text-sm font-medium text-gray-600">Total Balance</h3>
            <Wallet className="w-5 h-5 text-emerald-600" />
          </div>
          <p className="text-2xl font-bold text-gray-900">${balance.toFixed(2)}</p>
          <p className="text-xs text-gray-500 mt-1">Available funds</p>
        </div>

        <div className="bg-white rounded-xl shadow-md p-6 border-l-4 border-green-600">
          <div className="flex items-center justify-between mb-2">
            <h3 className="text-sm font-medium text-gray-600">Total Income</h3>
            <TrendingUp className="w-5 h-5 text-green-600" />
          </div>
          <p className="text-2xl font-bold text-gray-900">${totalIncome.toFixed(2)}</p>
          <p className="text-xs text-gray-500 mt-1">Earnings tracked</p>
        </div>

        <div className="bg-white rounded-xl shadow-md p-6 border-l-4 border-red-600">
          <div className="flex items-center justify-between mb-2">
            <h3 className="text-sm font-medium text-gray-600">Total Expenses</h3>
            <TrendingDown className="w-5 h-5 text-red-600" />
          </div>
          <p className="text-2xl font-bold text-gray-900">${totalExpense.toFixed(2)}</p>
          <p className="text-xs text-gray-500 mt-1">Spending tracked</p>
        </div>

        <div className="bg-gradient-to-br from-emerald-500 to-teal-600 rounded-xl shadow-md p-6 text-white">
          <div className="flex items-center justify-between mb-2">
            <h3 className="text-sm font-medium">EcoScore</h3>
            <Leaf className="w-5 h-5" />
          </div>
          <p className="text-2xl font-bold">{profile?.ecoscore || 0}</p>
          <div className={`inline-block px-2 py-1 rounded text-xs font-semibold mt-2 ${ecoLevel.bg} ${ecoLevel.color}`}>
            {ecoLevel.level}
          </div>
        </div>
      </div>

      <div className="bg-gradient-to-r from-teal-50 to-emerald-50 rounded-xl p-6 border border-teal-200">
        <div className="flex items-start">
          <div className="bg-teal-600 rounded-full p-2 mr-4">
            <Leaf className="w-5 h-5 text-white" />
          </div>
          <div>
            <h3 className="font-semibold text-gray-900 mb-1">Sustainability Tip</h3>
            <p className="text-gray-700">{randomTip}</p>
          </div>
        </div>
      </div>

      <div className="bg-white rounded-xl shadow-md p-6">
        <div className="flex items-center justify-between mb-4">
          <h2 className="text-lg font-bold text-gray-900">Recent Transactions</h2>
          <button
            onClick={() => onNavigate('transactions')}
            className="text-emerald-600 hover:text-emerald-700 text-sm font-semibold"
          >
            View All
          </button>
        </div>

        {loading ? (
          <p className="text-gray-500 text-center py-4">Loading transactions...</p>
        ) : transactions.length === 0 ? (
          <div className="text-center py-8">
            <p className="text-gray-500 mb-4">No transactions yet</p>
            <button
              onClick={() => onNavigate('add-transaction')}
              className="text-emerald-600 hover:text-emerald-700 font-semibold"
            >
              Add your first transaction
            </button>
          </div>
        ) : (
          <div className="space-y-3">
            {transactions.slice(0, 5).map((transaction) => (
              <div
                key={transaction.id}
                className="flex items-center justify-between p-3 bg-gray-50 rounded-lg hover:bg-gray-100 transition-colors"
              >
                <div className="flex items-center space-x-3">
                  <div className={`p-2 rounded-full ${
                    transaction.type === 'income' ? 'bg-green-100' : 'bg-red-100'
                  }`}>
                    {transaction.type === 'income' ? (
                      <TrendingUp className={`w-4 h-4 text-green-600`} />
                    ) : (
                      <TrendingDown className={`w-4 h-4 text-red-600`} />
                    )}
                  </div>
                  <div>
                    <p className="font-medium text-gray-900">{transaction.category}</p>
                    <p className="text-sm text-gray-500">{transaction.description}</p>
                  </div>
                </div>
                <div className="text-right">
                  <p className={`font-semibold ${
                    transaction.type === 'income' ? 'text-green-600' : 'text-red-600'
                  }`}>
                    {transaction.type === 'income' ? '+' : '-'}${Number(transaction.amount).toFixed(2)}
                  </p>
                  <p className="text-xs text-gray-500">{new Date(transaction.date).toLocaleDateString()}</p>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
