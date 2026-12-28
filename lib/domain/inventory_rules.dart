import 'erp_models.dart';

/// Batch-aware inventory calculations shared by desktop and mobile clients.
/// This layer is deterministic and persistence-agnostic; repositories must
/// persist its results in a database transaction before reporting success.
class InventoryRules {
  const InventoryRules();

  int physicalStock(Iterable<StockBatch> batches, String productId) =>
      batches.where((b) => b.productId == productId)
          .fold(0, (sum, b) => sum + b.quantity);

  int reservedStock(Iterable<StockBatch> batches, String productId) =>
      batches.where((b) => b.productId == productId)
          .fold(0, (sum, b) => sum + b.reservedQuantity);

  int availableStock(Iterable<StockBatch> batches, String productId) =>
      physicalStock(batches, productId) - reservedStock(batches, productId);

  /// Returns batches expiring on or before [asOf] + [withinDays].
  List<StockBatch> expiringWithin({
    required Iterable<StockBatch> batches,
    required DateTime asOf,
    required int withinDays,
  }) {
    if (withinDays < 0) {
      throw ArgumentError.value(withinDays, 'withinDays', 'Must not be negative.');
    }
    final cutoff = DateTime(asOf.year, asOf.month, asOf.day)
        .add(Duration(days: withinDays));
    return batches.where((batch) {
      final expiry = DateTime(
        batch.expiryDate.year,
        batch.expiryDate.month,
        batch.expiryDate.day,
      );
      return !expiry.isBefore(DateTime(asOf.year, asOf.month, asOf.day)) &&
          !expiry.isAfter(cutoff) && batch.availableQuantity > 0;
    }).toList(growable: false)
      ..sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
  }

  /// FEFO allocation: earliest-expiring eligible batches are consumed first.
  /// Expired stock and batches from another company/warehouse are excluded.
  List<StockReservation> allocateFefo({
    required CompanyScope scope,
    required Iterable<StockBatch> batches,
    required String productId,
    required String warehouseId,
    required String invoiceId,
    required int quantity,
    required DateTime asOf,
  }) {
    if (quantity <= 0) {
      throw ArgumentError.value(quantity, 'quantity', 'Must be positive.');
    }
    final eligible = batches.where((batch) {
      scope.assertOwns(batch.companyId);
      return batch.productId == productId &&
          batch.warehouseId == warehouseId &&
          batch.expiryDate.isAfter(asOf) &&
          batch.availableQuantity > 0;
    }).toList()
      ..sort((a, b) {
        final expiryOrder = a.expiryDate.compareTo(b.expiryDate);
        return expiryOrder != 0 ? expiryOrder : a.id.compareTo(b.id);
      });

    var remaining = quantity;
    final allocations = <StockReservation>[];
    for (final batch in eligible) {
      if (remaining == 0) break;
      final take = remaining < batch.availableQuantity
          ? remaining
          : batch.availableQuantity;
      allocations.add(StockReservation(
        batchId: batch.id,
        invoiceId: invoiceId,
        productId: productId,
        quantity: take,
      ));
      remaining -= take;
    }
    if (remaining != 0) {
      throw StateError('Insufficient unexpired available stock in this warehouse.');
    }
    return allocations;
  }
}
