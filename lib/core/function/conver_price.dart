num? convertPriceFromTextToNumber(String text, String unit) {
  final n = num.tryParse(text);
  if (n == null) return null;
  switch (unit) {
    case 'K':
      return n * 1000;
    case 'M':
      return n * 1000000;
    default:
      return n;
  }
}

String? convertPriceFromNumberToText(num? price) {
  if (price == null) return null;
  if (price < 1000) return price.toString();
  if (price < 1000000) return '${price / 1000}K';
  return '${price / 1000000}M';
}
