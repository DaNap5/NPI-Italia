class Group {
  Group({
    required this.id,
    required this.name,
    required this.creator,
    required List<String> members,
  }) : members = List.unmodifiable(members);

  final String id;
  final String name;
  final String creator;
  final List<String> members;

  factory Group.fromJson(Map<String, dynamic> json) {
    return Group(
      id: json['id'] as String,
      name: json['name'] as String,
      creator: json['creator'] as String,
      members: List<String>.from(json['members'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'creator': creator,
      'members': members,
    };
  }

  Group copyWith({
    String? id,
    String? name,
    String? creator,
    List<String>? members,
  }) {
    return Group(
      id: id ?? this.id,
      name: name ?? this.name,
      creator: creator ?? this.creator,
      members: members ?? this.members,
    );
  }
}