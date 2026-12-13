/// One photo of a destination. The first one of a destination is its cover.
class DestinationImage {
  const DestinationImage({required this.url, this.credit});

  /// Builds an image from a row of the Supabase `destination_images` table.
  factory DestinationImage.fromJson(Map<String, dynamic> json) =>
      DestinationImage(
        url: json['url'] as String,
        credit: json['credit'] as String?,
      );

  final String url;

  /// Who took it and the licence, when known.
  final String? credit;
}
