# The model has already been created by the framework, and extends Rhom::RhomObject
# You can add more methods here
class CurrencyRate
  include Rhom::PropertyBag

  # Uncomment the following line to enable sync with CurrencyRate.
  # enable :sync

  #add model specific code here
  def self.update_rates(base_currency = 'EUR')
    # implement later
  end
  

  def self.convert(amount, from_currency, to_currency)
    # implement later
  end
end
