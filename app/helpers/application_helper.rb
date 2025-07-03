module ApplicationHelper
  def format_currency(amount, user = current_user)
    symbol = user&.currency_symbol || '$'
    formatted_amount = number_with_precision(amount, precision: 2, delimiter: ',')
    "#{symbol}#{formatted_amount}"
  end
  
  def currency_symbol(user = current_user)
    user&.currency_symbol || '$'
  end
end
