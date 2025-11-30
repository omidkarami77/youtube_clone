class ChannelModel {
  final String id;
  final String title;
  final String handle;
  final String description;
  final String thumbnailUrl;
  final String bannerUrl;
  final String subscriberCount;
  final String videoCount;
  final bool isVerified;
  final List<String> links;

  ChannelModel({
    required this.bannerUrl,
    required this.description,
    required this.handle,
    required this.id,
    required this.isVerified,
    required this.links,
    required this.subscriberCount,
    required this.thumbnailUrl,
    required this.title,
    required this.videoCount,
  });

  factory ChannelModel.fromJson(Map<String, dynamic> json) {
    final snippet = json['snippet'] ?? {};
    final statistics = json['statistics'] ?? {};
    final brandingSettings = json['brandingSettings'] ?? {};

    String subscriberCountStr = '0';

    if (statistics['subscriberCount'] != null) {
      int subscribers =
          int.tryParse(statistics['subscriberCount'].toString()) ?? 0;
      if (subscribers > 1000000) {
        subscriberCountStr = '${(subscribers / 1000000).toStringAsFixed(1)}M';
      } else if (subscribers > 1000) {
        subscriberCountStr = '${(subscribers / 1000).toStringAsFixed(1)}K';
      } else {
        subscriberCountStr = subscribers.toString();
      }
    }

    return ChannelModel(
      bannerUrl: brandingSettings['image']?['bannerExternalUrl'] ?? '',
      description: snippet['description'] ?? '',
      handle: '@${snippet['customUrl'] ?? ''}',
      id: json['id'] ?? '',
      isVerified: snippet['isVerified'] ?? false,
      links: List<String>.from(snippet['links'] ?? []),
      subscriberCount: subscriberCountStr,
      thumbnailUrl: snippet['thumbnails']?['default']?['url'] ?? '',
      title: snippet['title'] ?? '',
      videoCount: '${statistics['videoCount']}',
    );
  }
}
