import 'package:json_annotation/json_annotation.dart';
import 'package:splittr/features/expenses/data/models/split_model.dart';

part 'expense_details_model.g.dart';

@JsonSerializable()
class ExpenseDetailsModel {
  const ExpenseDetailsModel({
    required this.id,
    required this.description,
    required this.amount,
    required this.currency,
    required this.paidBy,
    required this.createdBy,
    required this.isPayment,
    required this.spentAt,
    required this.splits,
    this.category,
    this.groupId,
    this.splitType,
  });

  factory ExpenseDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$ExpenseDetailsModelFromJson(json);

  final String id;
  final String description;
  final num amount;
  final String currency;
  final String paidBy;
  final String createdBy;
  final bool isPayment;
  final DateTime spentAt;
  final List<SplitModel> splits;
  final String? category;
  final String? groupId;
  final String? splitType;
}
