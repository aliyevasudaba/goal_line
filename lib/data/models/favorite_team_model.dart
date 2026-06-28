class FavoriteTeamModel {
  const FavoriteTeamModel({
    required this.id,
    required this.name,
    required this.competition,
    required this.areaName,
  });

  final int id;
  final String name;
  final String competition;
  final String areaName;

  factory FavoriteTeamModel.fromJson(Map<String, dynamic> json) {
    return FavoriteTeamModel(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? 'Unknown Team',
      competition: json['competition'] as String? ?? 'Competition',
      areaName: json['areaName'] as String? ?? 'Unknown Area',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'competition': competition,
      'areaName': areaName,
    };
  }
}