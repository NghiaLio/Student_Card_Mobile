enum TopUpMethod {
  vietQr(apiKey: 'vietqr', requiresQr: true),
  counter(apiKey: 'counter');

  const TopUpMethod({required this.apiKey, this.requiresQr = false});

  final String apiKey;
  final bool requiresQr;
}
