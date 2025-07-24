class UpdateAssetCategories < ActiveRecord::Migration[8.0]
  def up
    # Create mapping from old categories to new categories
    category_mapping = {
      'Stocks' => 'Individual Stocks',
      'Bonds' => 'Individual Bonds',
      'Index ETFs' => 'Equity ETFs / Index Funds',
      'Mutual Funds' => 'Actively Managed Equity Funds',
      'Real Estate' => 'Investment Property',
      'Commodities' => 'Commodities',
      'Cash' => 'Checking Accounts',
      'Cryptocurrency' => 'Cryptocurrencies'
    }

    # Update existing predefined categories
    category_mapping.each do |old_name, new_name|
      category = AssetCategory.find_by(name: old_name, predefined: true)
      if category
        category.update!(name: new_name)
      end
    end

    # Add new predefined categories that didn't exist before
    new_categories = [
      { name: "Bond ETFs / Funds", description: "Bond ETFs and funds (Anleihen-ETFs / Rentenfonds)" },
      { name: "High-Yield Savings / Call Money", description: "High-yield savings and call money (Tagesgeld)" },
      { name: "Time Deposits / Fixed-Term Deposits", description: "Time deposits and fixed-term deposits (Festgeld)" },
      { name: "Money Market Funds", description: "Money market funds (Geldmarktfonds)" },
      { name: "Primary Residence", description: "Primary residence (Eigenheim)" },
      { name: "Real Estate Securities (REITs)", description: "Real estate securities and REITs" },
      { name: "Crowdinvesting / Private Equity", description: "Crowdinvesting and private equity" }
    ]

    new_categories.each do |category_attrs|
      AssetCategory.find_or_create_by!(
        name: category_attrs[:name],
        predefined: true
      ) do |category|
        category.description = category_attrs[:description]
      end
    end

    # Update descriptions for existing categories
    descriptions = {
      'Individual Stocks' => 'Individual company stocks (Einzelaktien)',
      'Equity ETFs / Index Funds' => 'Equity ETFs and index funds (Aktien-ETFs / Indexfonds)',
      'Actively Managed Equity Funds' => 'Actively managed equity funds (Aktive Aktienfonds)',
      'Individual Bonds' => 'Individual bonds (Einzelanleihen)',
      'Checking Accounts' => 'Checking accounts (Girokonto)',
      'Investment Property' => 'Investment property (Anlageimmobilien)',
      'Commodities' => 'Commodities (Rohstoffe)',
      'Cryptocurrencies' => 'Cryptocurrencies (Kryptowährungen)'
    }

    descriptions.each do |name, description|
      category = AssetCategory.find_by(name: name, predefined: true)
      category&.update!(description: description)
    end
  end

  def down
    # Reverse the category mapping
    reverse_mapping = {
      'Individual Stocks' => 'Stocks',
      'Individual Bonds' => 'Bonds',
      'Equity ETFs / Index Funds' => 'Index ETFs',
      'Actively Managed Equity Funds' => 'Mutual Funds',
      'Investment Property' => 'Real Estate',
      'Commodities' => 'Commodities',
      'Checking Accounts' => 'Cash',
      'Cryptocurrencies' => 'Cryptocurrency'
    }

    # Revert category names
    reverse_mapping.each do |new_name, old_name|
      category = AssetCategory.find_by(name: new_name, predefined: true)
      if category
        category.update!(name: old_name)
      end
    end

    # Remove new categories that were added
    new_category_names = [
      "Bond ETFs / Funds",
      "High-Yield Savings / Call Money", 
      "Time Deposits / Fixed-Term Deposits",
      "Money Market Funds",
      "Primary Residence",
      "Real Estate Securities (REITs)",
      "Crowdinvesting / Private Equity"
    ]

    AssetCategory.where(name: new_category_names, predefined: true).destroy_all
  end
end
