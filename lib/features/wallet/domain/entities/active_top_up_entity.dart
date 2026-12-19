import 'package:equatable/equatable.dart';
import 'package:student_card_mobile/features/wallet/domain/entities/top_up_order_entity.dart';

class ActiveTopUpEntity extends Equatable {
  const ActiveTopUpEntity({
    this.pending,
    this.recentCompleted,
  });

  factory ActiveTopUpEntity.fromJson(Map<String, dynamic> json) {
    final rawPending = json['pending'];
    final rawCompleted = json['recent_completed'];
    return ActiveTopUpEntity(
      pending: rawPending is Map
          ? TopUpOrderEntity.fromJson(Map<String, dynamic>.from(rawPending))
          : null,
      recentCompleted: rawCompleted is Map
          ? TopUpOrderEntity.fromJson(Map<String, dynamic>.from(rawCompleted))
          : null,
    );
  }

  final TopUpOrderEntity? pending;
  final TopUpOrderEntity? recentCompleted;

  @override
  List<Object?> get props => <Object?>[pending, recentCompleted];
}
