import '../core/constants.dart';

class Profile {
  const Profile({required this.name, required this.xp});

  final String name;
  final int xp;

  int get level => xp ~/ xpPerLevel + 1;
  int get xpInLevel => xp % xpPerLevel;

  factory Profile.fromMap(Map<String, dynamic>? m, {String fallbackName = 'Player'}) =>
      Profile(
        name: (m?['name'] as String?) ?? fallbackName,
        xp: (m?['xp'] as num?)?.toInt() ?? 0,
      );
}
