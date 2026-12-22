abstract final class DisplayCurrency {
  static const usd = r'USD ($)';
  static const pkr = 'PKR (Rs)';
  static const eur = 'EUR (€)';
  static const gbp = 'GBP (£)';
  static const options = [usd, pkr, eur, gbp];

  static String prefixFor(String preference) {
    return switch (preference.trim().split(' ').first) {
      'PKR' => 'Rs ',
      'EUR' => '€',
      'GBP' => '£',
      _ => r'$',
    };
  }
}
