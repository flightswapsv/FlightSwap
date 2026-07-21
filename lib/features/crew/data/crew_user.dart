import '../../auth/data/models/user_model.dart';

class CrewUser {
  const CrewUser({
    required this.user,
    required this.isFriend,
  });

  final UserModel user;
  final bool isFriend;

  factory CrewUser.fromJson(Map<String, dynamic> json) {
    final user = UserModel.fromJson(json);
    final isFriend = json['is_friend'] == true ||
        json['isFriend'] == true ||
        json['friend'] == true ||
        json['is_crew_friend'] == true;
    return CrewUser(user: user, isFriend: isFriend);
  }
}
