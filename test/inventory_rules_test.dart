import 'package:flutter_test/flutter_test.dart';
import 'package:afnan_software/domain/erp_models.dart';
import 'package:afnan_software/domain/inventory_rules.dart';

void main() {
  const rules = InventoryRules();
  const scope = CompanyScope(companyId: 'company-a', branchId: 'main');
  final today = DateTime.utc(2026, 12, 28);

  StockBatch batch(String id, int qty, int reserved, DateTime expiry,
          {String warehouse = 'wh-1'}) =>
      StockBatch(
        id: id,
        productId: 'med-1',
        companyId: 'company-a',
        warehouseId: warehouse,
        batchNumber: id,
        expiryDate: expiry,
        quantity: qty,
        reservedQuantity: reserved,
        unitCost: const Money(1000),
      );

  test('stock totals separate physical, reserved and available quantities', () {
    final batches = [
      batch('b1', 10, 2, DateTime.utc(2027, 1, 10)),
      batch('b2', 5, 1, DateTime.utc(2027, 2, 10)),
    ];
    expect(rules.physicalStock(batches, 'med-1'), 15);
    expect(rules.reservedStock(batches, 'med-1'), 3);
    expect(rules.availableStock(batches, 'med-1'), 12);
  });

  test('FEFO allocates earliest expiry first and splits across batches', () {
    final allocations = rules.allocateFefo(
      scope: scope,
      batches: [
        batch('later', 10, 0, DateTime.utc(2027, 3, 1)),
        batch('earlier', 3, 1, DateTime.utc(2027, 1, 1)),
        batch('expired', 20, 0, DateTime.utc(2026, 12, 1)),
        batch('other-warehouse', 20, 0, DateTime.utc(2027, 1, 2),
            warehouse: 'wh-2'),
      ],
      productId: 'med-1',
      warehouseId: 'wh-1',
      invoiceId: 'inv-1',
      quantity: 7,
      asOf: today,
    );
    expect(allocations.map((a) => a.batchId).toList(),
        ['earlier', 'later']);
    expect(allocations.map((a) => a.quantity).toList(), [2, 5]);
  });

  test('FEFO rejects requests exceeding unexpired available stock', () {
    expect(
      () => rules.allocateFefo(
        scope: scope,
        batches: [batch('b1', 4, 1, DateTime.utc(2027, 1, 10))],
        productId: 'med-1',
        warehouseId: 'wh-1',
        invoiceId: 'inv-1',
        quantity: 4,
        asOf: today,
      ),
      throwsStateError,
    );
  });

  test('expiry alerts include available batches within requested window', () {
    final result = rules.expiringWithin(
      batches: [
        batch('soon', 5, 0, DateTime.utc(2027, 1, 20)),
        batch('far', 5, 0, DateTime.utc(2027, 4, 20)),
        batch('fully-reserved', 5, 5, DateTime.utc(2027, 1, 10)),
      ],
      asOf: today,
      withinDays: 30,
    );
    expect(result.map((b) => b.id).toList(), ['soon']);
  });
}
