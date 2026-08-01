class Expense {
  const Expense({
    required this.localId,
    required this.serverId,
    required this.databaseName,
    required this.version,
    required this.syncStatus,
    required this.description,
    required this.category,
    required this.amount,
    required this.expenseDate,
    required this.notes,
    required this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final int localId;
  final int? serverId;
  final String databaseName;
  final int version;
  final String syncStatus;

  final String description;
  final String category;
  final double amount;
  final String expenseDate;
  final String notes;
  final String deletedAt;
  final String createdAt;
  final String updatedAt;

  Expense copyWith({
    String? description,
    String? category,
    double? amount,
    String? expenseDate,
    String? notes,
  }) {
    return Expense(
      localId: localId,
      serverId: serverId,
      databaseName: databaseName,
      version: version,
      syncStatus: syncStatus,
      description: description ?? this.description,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      expenseDate: expenseDate ?? this.expenseDate,
      notes: notes ?? this.notes,
      deletedAt: deletedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
