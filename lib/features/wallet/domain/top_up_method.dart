enum TopUpMethod {
  vietQr(apiKey: 'vietqr', requiresQr: true),
  eWallet(apiKey: 'ewallet'),
  counter(apiKey: 'counter');

  const TopUpMethod({required this.apiKey, this.requiresQr = false});

  final String apiKey;
  final bool requiresQr;
}
