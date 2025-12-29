// public/js/converter.js
function calculateConversion() {
  var amount = document.getElementById('amount').value;
  var from = document.getElementById('fromCurrency').value;
  var to = document.getElementById('toCurrency').value;
  
  // AJAX запрос к Rhodes контроллеру
  $.ajax({
    type: 'POST',
    url: '/app/CurrencyRate/calculate',
    data: {
      amount: amount,
      from: from,
      to: to
    },
    success: function(data) {
      document.getElementById('result').value = data.result;
    }
  });
}