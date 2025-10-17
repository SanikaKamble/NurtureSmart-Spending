class CategoryData {
  final String name;
  final int ecoImpact;

  CategoryData(this.name, this.ecoImpact);
}

class Categories {
  static final List<CategoryData> expenseCategories = [
    CategoryData('Public Transport', 5),
    CategoryData('Reusable Items', 3),
    CategoryData('Local Products', 4),
    CategoryData('Groceries', 2),
    CategoryData('Utilities', 0),
    CategoryData('Fast Fashion', -3),
    CategoryData('Plastic Goods', -5),
    CategoryData('Single-Use Items', -4),
    CategoryData('Car/Fuel', -2),
    CategoryData('Other', 0),
  ];

  static final List<CategoryData> incomeCategories = [
    CategoryData('Salary', 0),
    CategoryData('Freelance', 0),
    CategoryData('Business', 0),
    CategoryData('Investment', 0),
    CategoryData('Gift', 0),
    CategoryData('Other', 0),
  ];
}

