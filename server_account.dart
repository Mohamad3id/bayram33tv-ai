class ServerAccount {
  final String serverName;
  final String hostUrl;
  final String username;
  final String password;
  final String expiryDate;

  ServerAccount({
    required this.serverName,
    required this.hostUrl,
    required this.username,
    required this.password,
    required this.expiryDate,
  });

  Map<String, dynamic> toJson() => {
        'serverName': serverName,
        'hostUrl': hostUrl,
        'username': username,
        'password': password,
        'expiryDate': expiryDate,
      };

  factory ServerAccount.fromJson(Map<String, dynamic> json) => ServerAccount(
        serverName: json['serverName'] ?? 'Bayram33Tv Server',
        hostUrl: json['hostUrl'] ?? '',
        username: json['username'] ?? '',
        password: json['password'] ?? '',
        expiryDate: json['expiryDate'] ?? 'غير محدد',
      );
}

class MediaItem {
  final String id;
  final String title;
  final String category;
  final String streamUrl;
  final String posterUrl;
  final String type; // live, movie, series

  MediaItem({
    required this.id,
    required this.title,
    required this.category,
    required this.streamUrl,
    required this.posterUrl,
    required this.type,
  });
}
