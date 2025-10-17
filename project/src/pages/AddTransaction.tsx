import { useState } from 'react';
import { ArrowLeft, Plus, AlertCircle, CheckCircle } from 'lucide-react';
import { useAuth } from '../contexts/AuthContext';
import { supabase } from '../lib/supabase';

interface AddTransactionProps {
  onNavigate: (page: string) => void;
}

const expenseCategories = [
  { name: 'Public Transport', ecoImpact: 5 },
  { name: 'Reusable Items', ecoImpact: 3 },
  { name: 'Local Products', ecoImpact: 4 },
  { name: 'Groceries', ecoImpact: 2 },
  { name: 'Utilities', ecoImpact: 0 },
  { name: 'Fast Fashion', ecoImpact: -3 },
  { name: 'Plastic Goods', ecoImpact: -5 },
  { name: 'Single-Use Items', ecoImpact: -4 },
  { name: 'Car/Fuel', ecoImpact: -2 },
  { name: 'Other', ecoImpact: 0 },
];

const incomeCategories = [
  { name: 'Salary', ecoImpact: 0 },
  { name: 'Freelance', ecoImpact: 0 },
  { name: 'Business', ecoImpact: 0 },
  { name: 'Investment', ecoImpact: 0 },
  { name: 'Gift', ecoImpact: 0 },
  { name: 'Other', ecoImpact: 0 },
];

export default function AddTransaction({ onNavigate }: AddTransactionProps) {
  const { user, refreshProfile } = useAuth();
  const [type, setType] = useState<'income' | 'expense'>('expense');
  const [amount, setAmount] = useState('');
  const [category, setCategory] = useState('');
  const [description, setDescription] = useState('');
  const [date, setDate] = useState(new Date().toISOString().split('T')[0]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState(false);

  const categories = type === 'expense' ? expenseCategories : incomeCategories;
  const selectedCategory = categories.find(c => c.name === category);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    setLoading(true);

    if (!user) return;

    const ecoImpact = selectedCategory?.ecoImpact || 0;

    const { error: transactionError } = await supabase
      .from('transactions')
      .insert([
        {
          user_id: user.id,
          amount: parseFloat(amount),
          type,
          category,
          description,
          date,
          eco_impact: ecoImpact,
        },
      ]);

    if (transactionError) {
      setError(transactionError.message);
      setLoading(false);
      return;
    }

    const { data: profile } = await supabase
      .from('profiles')
      .select('ecoscore')
      .eq('id', user.id)
      .maybeSingle();

    if (profile) {
      const newEcoScore = (profile.ecoscore || 0) + ecoImpact;
      await supabase
        .from('profiles')
        .update({ ecoscore: newEcoScore })
        .eq('id', user.id);
    }

    await refreshProfile();

    setSuccess(true);
    setLoading(false);

    setTimeout(() => {
      onNavigate('dashboard');
    }, 1500);
  };

  return (
    <div className="max-w-2xl mx-auto space-y-6">
      <button
        onClick={() => onNavigate('dashboard')}
        className="flex items-center text-gray-700 hover:text-gray-900 transition-colors"
      >
        <ArrowLeft className="w-5 h-5 mr-2" />
        Back to Dashboard
      </button>

      <div className="bg-white rounded-xl shadow-md p-6">
        <h2 className="text-2xl font-bold text-gray-900 mb-6">Add Transaction</h2>

        {error && (
          <div className="bg-red-50 border border-red-200 rounded-lg p-3 flex items-start mb-4">
            <AlertCircle className="w-5 h-5 text-red-600 mr-2 flex-shrink-0 mt-0.5" />
            <p className="text-sm text-red-800">{error}</p>
          </div>
        )}

        {success && (
          <div className="bg-green-50 border border-green-200 rounded-lg p-3 flex items-start mb-4">
            <CheckCircle className="w-5 h-5 text-green-600 mr-2 flex-shrink-0 mt-0.5" />
            <p className="text-sm text-green-800">Transaction added successfully!</p>
          </div>
        )}

        <form onSubmit={handleSubmit} className="space-y-4">
          <div>
            <label className="block text-sm font-medium text-gray-700 mb-2">
              Transaction Type
            </label>
            <div className="flex space-x-4">
              <button
                type="button"
                onClick={() => {
                  setType('expense');
                  setCategory('');
                }}
                className={`flex-1 py-3 px-4 rounded-lg font-semibold transition-colors ${
                  type === 'expense'
                    ? 'bg-red-600 text-white'
                    : 'bg-gray-100 text-gray-700 hover:bg-gray-200'
                }`}
              >
                Expense
              </button>
              <button
                type="button"
                onClick={() => {
                  setType('income');
                  setCategory('');
                }}
                className={`flex-1 py-3 px-4 rounded-lg font-semibold transition-colors ${
                  type === 'income'
                    ? 'bg-green-600 text-white'
                    : 'bg-gray-100 text-gray-700 hover:bg-gray-200'
                }`}
              >
                Income
              </button>
            </div>
          </div>

          <div>
            <label htmlFor="amount" className="block text-sm font-medium text-gray-700 mb-1">
              Amount ($)
            </label>
            <input
              id="amount"
              type="number"
              step="0.01"
              value={amount}
              onChange={(e) => setAmount(e.target.value)}
              required
              className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-emerald-500 focus:border-transparent outline-none transition"
              placeholder="0.00"
            />
          </div>

          <div>
            <label htmlFor="category" className="block text-sm font-medium text-gray-700 mb-1">
              Category
            </label>
            <select
              id="category"
              value={category}
              onChange={(e) => setCategory(e.target.value)}
              required
              className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-emerald-500 focus:border-transparent outline-none transition"
            >
              <option value="">Select a category</option>
              {categories.map((cat) => (
                <option key={cat.name} value={cat.name}>
                  {cat.name} {cat.ecoImpact !== 0 && `(${cat.ecoImpact > 0 ? '+' : ''}${cat.ecoImpact} EcoScore)`}
                </option>
              ))}
            </select>
            {selectedCategory && selectedCategory.ecoImpact !== 0 && (
              <p className={`text-sm mt-1 ${selectedCategory.ecoImpact > 0 ? 'text-green-600' : 'text-red-600'}`}>
                This will {selectedCategory.ecoImpact > 0 ? 'increase' : 'decrease'} your EcoScore by {Math.abs(selectedCategory.ecoImpact)} points
              </p>
            )}
          </div>

          <div>
            <label htmlFor="description" className="block text-sm font-medium text-gray-700 mb-1">
              Description
            </label>
            <input
              id="description"
              type="text"
              value={description}
              onChange={(e) => setDescription(e.target.value)}
              className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-emerald-500 focus:border-transparent outline-none transition"
              placeholder="Brief description (optional)"
            />
          </div>

          <div>
            <label htmlFor="date" className="block text-sm font-medium text-gray-700 mb-1">
              Date
            </label>
            <input
              id="date"
              type="date"
              value={date}
              onChange={(e) => setDate(e.target.value)}
              required
              className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-emerald-500 focus:border-transparent outline-none transition"
            />
          </div>

          <button
            type="submit"
            disabled={loading || success}
            className="w-full bg-emerald-600 hover:bg-emerald-700 text-white font-semibold py-3 px-6 rounded-lg transition-colors disabled:opacity-50 disabled:cursor-not-allowed flex items-center justify-center"
          >
            <Plus className="w-5 h-5 mr-2" />
            {loading ? 'Adding...' : success ? 'Added!' : 'Add Transaction'}
          </button>
        </form>
      </div>
    </div>
  );
}
