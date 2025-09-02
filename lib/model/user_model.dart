class AuthResponse {
  final User user;
  final String jwtToken;
  final String chatToken;
  final bool agoraUserCreated;

  AuthResponse({
    required this.user,
    required this.jwtToken,
    required this.chatToken,
    required this.agoraUserCreated,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      user: User.fromJson(json['user']),
      jwtToken: json['jwtToken'],
      chatToken: json['chatToken'],
      agoraUserCreated: json['agoraUserCreated'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'jwtToken': jwtToken,
      'chatToken': chatToken,
      'agoraUserCreated': agoraUserCreated,
    };
  }
}

class User {
  final String id;
  final String name;
  final String email;
  final Location location;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.location,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      location: Location.fromJson(json['location']),
    );
  }


  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'location': location.toJson(),
    };
  }
}

class Location {
  final String type;
  final List<double> coordinates;

  Location({
    required this.type,
    required this.coordinates,
  });

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      type: json['type'],
      coordinates: List<double>.from(json['coordinates'].map((x) => x.toDouble())),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'coordinates': coordinates,
    };
  }
}
