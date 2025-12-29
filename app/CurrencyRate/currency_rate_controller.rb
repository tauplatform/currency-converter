require 'rho/rhocontroller'
require 'helpers/browser_helper'
require 'time'

class CurrencyRateController < Rho::RhoController
  include BrowserHelper

  # GET /CurrencyRate
  def index

    if should_update_rates?
      load_rates
    else @rates = CurrencyRate.find(:all)
    render :action => :index
    end
  end

  # GET /CurrencyRate/{1}
  def show
    @currencyrate = CurrencyRate.find(@params['id'])
    if @currencyrate
      render :action => :show, :back => url_for(:action => :index)
    else redirect :action => :index
    end
  end

  # GET /CurrencyRate/new
  def new
    @currencyrate = CurrencyRate.new
    render :action => :new, :back => url_for(:action => :index)
  end

  # GET /CurrencyRate/{1}/edit
  def edit
    @currencyrate = CurrencyRate.find(@params['id'])
    if @currencyrate
      render :action => :edit, :back => url_for(:action => :index)
    else redirect :action => :index
    end
  end

  # POST /CurrencyRate/create
  def create
    @currencyrate = CurrencyRate.create(@params['currencyrate'])
    redirect :action => :index
  end

  # POST /CurrencyRate/{1}/update
  def update
    @currencyrate = CurrencyRate.find(@params['id'])
    @currencyrate.update_attributes(@params['currencyrate']) if @currencyrate
    redirect :action => :index
  end

  # POST /CurrencyRate/{1}/delete
  def delete
    @currencyrate = CurrencyRate.find(@params['id'])
    @currencyrate.destroy if @currencyrate
    redirect :action => :index
  end

  # app/CurrencyRate/currencyrate_controller.rb

  def converter
    @currencies = CurrencyRate.find(:all).map(&:target_currency).uniq
    @currencies << 'EUR' # Добавляем базовую валюту
    @currencies.sort!

    render :action => :converter
  end

  def calculate
    amount = @params['amount'].to_f
    from_currency = @params['from']
    to_currency = @params['to']

    # Получаем курс через базовую валюту (EUR)
    if from_currency == 'EUR'
      rate = get_rate_to_eur(to_currency)
      result = amount / rate
    elsif to_currency == 'EUR'
      rate = get_rate_to_eur(from_currency)
      result = amount * rate
    else # Конвертация через EUR
      rate_from = get_rate_to_eur(from_currency)
      rate_to = get_rate_to_eur(to_currency)
      result = (amount * rate_from) / rate_to
    end

    @result = sprintf('%.2f', result)
    render :json => { :result => @result }
  end

  def get_rate_to_eur(currency)
    return 1.0 if currency == 'EUR'

    rate = CurrencyRate.find(:first, :conditions => { 'target_currency' => currency }
    )

    rate ? rate.rate.to_f : 1.0

  end

  def load_rates
        Rho::Log.warning("loading rates", "test")
    base_currency = 'EUR' # Frankfurter uses EUR as the base currency

    response = Rho::Network.get(
      {
        url: "https://api.frankfurter.app/latest?from=#{base_currency}", 
        headers: { 'Accept' => 'application/json' },
        verifyPeerCertificate: false,
       },
       url_for(:action => :rates_callback)
    )

    # Show loading screen
    render :action => :loading
  end

  def rates_callback
    if @params['status'] == 'ok'
      data = Rho::JSON.parse(@params['body'])

      # Clear old data
      CurrencyRate.delete_all

      # Set base currency
      data['rates'].each do |currency, rate|
        CurrencyRate.create('base_currency' => data['base'], 'target_currency' => currency, 'rate' => rate.to_s, 'last_updated' => Time.now.to_s
        )
      end

      @rates = CurrencyRate.find(:all)
      Rho::Log.warning("Rates updated successfully", "test")
      Rho::WebView.navigate(url_for(:action => :index))
    else @error = "Ошибка загрузки данных: #{@params['body']}"
    render :action => :error
    end
  end

  def should_update_rates?
    last_rate = CurrencyRate.find(:first)
    Rho::Log.warning("#{last_rate}", "test")
    return true if last_rate.nil?

    last_update = Time.parse(last_rate.last_updated)
    (Time.now - last_update) > 3600 # 1 час
  end

end
