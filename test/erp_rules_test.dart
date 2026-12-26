import 'package:flutter_test/flutter_test.dart';
import 'package:afnan_software/domain/erp_models.dart';

void main() {
  const rules = ErpRules();
  final scope = CompanyScope(companyId: 'company-a', branchId: 'main');

  SalesInvoice invoice({DocumentStatus status = DocumentStatus.draft}) =>
      SalesInvoice(
        id: 'inv-1',
        companyId: 'company-a',
        customerId: 'customer-1',
        documentNumber: 'SI-0001',
        status: status,
        createdAt: DateTime.utc(2026, 1, 1),
        lines: const [
          InvoiceLine(
            productId: 'med-1',
            batchId: 'batch-1',
            quantity: 2,
            unitRate: Money(12500),
          ),
        ],
      );

  test('money uses exact integer minor units', () {
    expect((const Money(125) + const Money(75)).minorUnits, 200);
  });

  test('company scope blocks cross-company records', () {
    expect(() => scope.assertOwns('company-b'), throwsStateError);
  });

  test('reservation checks available quantity and does not post invoice', () {
    const batch = StockBatch(
      id: 'batch-1',
      productId: 'med-1',
      companyId: 'company-a',
      warehouseId: 'wh-1',
      batchNumber: 'B-01',
      expiryDate: DateTime.utc(2027, 1, 1),
      quantity: 10,
      reservedQuantity: 3,
      unitCost: Money(7000),
    );
    final reservation = rules.reserve(
      scope: scope,
      batch: batch,
      invoice: invoice(),
      quantity: 2,
    );
    expect(reservation.quantity, 2);
    expect(batch.quantity, 10);
    expect(batch.availableQuantity, 7);
  });

  test('reservation rejects overselling', () {
    const batch = StockBatch(
      id: 'batch-1',
      productId: 'med-1',
      companyId: 'company-a',
      warehouseId: 'wh-1',
      batchNumber: 'B-01',
      expiryDate: DateTime.utc(2027, 1, 1),
      quantity: 5,
      reservedQuantity: 4,
      unitCost: Money(7000),
    );
    expect(
      () => rules.reserve(
        scope: scope,
        batch: batch,
        invoice: invoice(),
        quantity: 2,
      ),
      throwsStateError,
    );
  });

  test('posting requires balanced journal and complete reservations', () {
    final doc = invoice();
    const journal = JournalEntry(
      id: 'j-1',
      companyId: 'company-a',
      sourceDocumentId: 'inv-1',
      isReversal: false,
      lines: [
        JournalLine(accountId: 'receivable', side: LedgerSide.debit, amount: Money(25000)),
        JournalLine(accountId: 'sales', side: LedgerSide.credit, amount: Money(25000)),
      ],
    );
    const reservations = [
      StockReservation(batchId: 'batch-1', invoiceId: 'inv-1', quantity: 2),
    ];
    expect(
      () => rules.validatePosting(
        scope: scope,
        invoice: doc,
        journal: journal,
        reservations: reservations,
      ),
      returnsNormally,
    );
    expect(
      () => rules.validatePosting(
        scope: scope,
        invoice: doc,
        journal: journal,
        reservations: const [],
      ),
      throwsStateError,
    );
  });

  test('reversal swaps debit and credit without editing original', () {
    const original = JournalEntry(
      id: 'j-1',
      companyId: 'company-a',
      sourceDocumentId: 'inv-1',
      isReversal: false,
      lines: [
        JournalLine(accountId: 'receivable', side: LedgerSide.debit, amount: Money(25000)),
        JournalLine(accountId: 'sales', side: LedgerSide.credit, amount: Money(25000)),
      ],
    );
    final reversal = rules.reverseJournal(
      scope: scope,
      original: original,
      reversalId: 'j-1-reversal',
    );
    expect(reversal.isBalanced, isTrue);
    expect(reversal.isReversal, isTrue);
    expect(reversal.lines.first.side, LedgerSide.credit);
    expect(original.lines.first.side, LedgerSide.debit);
  });
}
