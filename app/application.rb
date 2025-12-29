require 'rho/rhoapplication'

class AppApplication < Rho::RhoApplication
  def initialize
    # Tab items are loaded left->right, @tabs[0] is leftmost tab in the tab-bar
    # Super must be called *after* settings @tabs!
    @tabs = nil
    #To remove default toolbar uncomment next line:
    #@@toolbar = nil


    @@toolbar = [
      {:action => :home},
       {:action => :refresh},
      { :label => 'Refresh',  :action => '/app/CurrencyRate/load_rates', :icon => '/public/images/refresh.png' },
      { :label => 'Convert',  :action => '/app/CurrencyRate/converter',  :icon => '/public/images/calc.png' }
    ]
    
    super
    @@default_currencies = ['USD', 'EUR', 'GBP', 'JPY', 'CNY', 'RUB']
    @@base_currency = 'EUR'

    
  end


end
