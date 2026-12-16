class MapsSearchUrl {
  const MapsSearchUrl._();

  static String? of(String? place) {
    final query = place?.trim() ?? '';
    if (query.isEmpty) return null;
    return Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': query,
    }).toString();
  }
}
