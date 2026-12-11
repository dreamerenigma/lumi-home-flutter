import 'package:lumi_home/core/enum/user_rank_type.dart';

class UserReputationModel {
  final int reputation;
  final int completedJournalsCount;

  const UserReputationModel({
    required this.reputation,
    required this.completedJournalsCount,
  });

  UserRankType get rank {
    if (reputation >= 400 && completedJournalsCount >= 1) {
      return UserRankType.grower;
    }

    if (reputation >= 100) {
      return UserRankType.botanist;
    }

    return UserRankType.beginner;
  }

  String get rankName {
    switch (rank) {
      case UserRankType.beginner:
        return 'Новичок';
      case UserRankType.botanist:
        return 'Ботаник';
      case UserRankType.grower:
        return 'Гровер';
      case UserRankType.bioGrover:
        return 'Гровер';
      case UserRankType.professor:
        return 'Гровер';
    }
  }
}
