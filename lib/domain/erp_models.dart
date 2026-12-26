/// Core, framework-independent ERP rules for Afnan Software.
///
/// Monetary values are stored as integer minor units (for PKR, paisa) to avoid
/// floating-point rounding errors. Posted documents are immutable; corrections
/// must be represented by a reversal document.
enum CostingMethod { fifo, weightedAverage }
enum DocumentStatus { draft, held, posted, reversed }
enum LedgerSide { debit, credit }

class Money {
  const Money(this.minorUnits);
  final int minorUnits;
  Money operator +(Money other) => Money(minorUnits + other.minorUnits);
  Money operator -(Money other) => Money(minorUnits - other.minorUnits);
  @override
  bool operator ==(Object other) =>
      other is Money && other.minorUnits == minorUnits;
  @override
  int get hashCode => minorUnits.hashCode;
}

class CompanyScope {
  const CompanyScope({required this.companyId, required this.branchId});
  final String companyId;
  final String branchId;
  void assertOwns(String recordCompanyId) {
    if (companyId != recordCompanyId) {
      throw StateError('Cross-company access denied.');
    }
  }
}

class StockBatch {
  const StockBatch({
    required this.id,
    required this.productId,
    required this.companyId,
    required this.warehouseId,
    required this.batchNumber,
    required this.expiryDate,
    required this.quantity,
    required this.reservedQuantity,
    required this.unitCost,
  })  : assert(quantity >= 0),
        assert(reservedQuantity >= 0),
        assert(reservedQuantity <= quantity);

  final String id;
  final String productId;
  final String companyId;
  final String warehouseId;
  final String batchNumber;
  final DateTime expiryDate;
  final int quantity;
  final int reservedQuantity;
  final Money unitCost;

  int get availableQuantity => quantity - reservedQuantity;
}

class InvoiceLine {
  const InvoiceLine({
    required this.productId,
    required this.batchId,
    required this.quantity,
    required this.unitRate,
    this.discount = const Money(0),
  }) : assert(quantity > 0);

  final String productId;
  final String batchId;
  final int quantity;
  final Money unitRate;
  final Money discount;

  Money get gross => Money(unitRate.minorUnits * quantity);
  Money get net => Money(gross.minorUnits - discount.minorUnits);
}

class SalesInvoice {
  const SalesInvoice({
    required this.id,
    required this.companyId,
    required this.customerId,
    required this.documentNumber,
    required this.status,
    required this.lines,
    required this.createdAt,
  });

  final String id;
  final String companyId;
  final String customerId;
  final String documentNumber;
  final DocumentStatus status;
  final List<InvoiceLine> lines;
  final DateTime createdAt;

  Money get total => Money(lines.fold(0, (sum, line) => sum + line.net.minorUnits));
}

class JournalLine {
  const JournalLine({
    required this.accountId,
    required this.side,
    required this.amount,
  });
  final String accountId;
  final LedgerSide side;
  final Money amount;
}

class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.companyId,
    required this.sourceDocumentId,
    required this.lines,
    required this.isReversal,
  });
  final String id;
  final String companyId;
  final String sourceDocumentId;
  final List<JournalLine> lines;
  final bool isReversal;

  bool get isBalanced {
    final debit = lines
        .where((line) => line.side == LedgerSide.debit)
        .fold(0, (sum, line) => sum + line.amount.minorUnits);
    final credit = lines
        .where((line) => line.side == LedgerSide.credit)
        .fold(0, (sum, line) => sum + line.amount.minorUnits);
    return lines.isNotEmpty && debit == credit &&
        lines.every((line) => line.amount.minorUnits >= 0);
  }
}

class StockReservation {
  const StockReservation({
    required this.batchId,
    required this.invoiceId,
    required this.quantity,
  });
  final String batchId;
  final String invoiceId;
  final int quantity;
}

class AuditEvent {
  const AuditEvent({
    required this.companyId,
    required this.actorId,
    required this.action,
    required this.recordId,
    required this.occurredAt,
  });
  final String companyId;
  final String actorId;
  final String action;
  final String recordId;
  final DateTime occurredAt;
}

class ErpRules {
  const ErpRules();

  /// Draft/held bookings do not affect stock or customer balances.
  StockReservation reserve({
    required CompanyScope scope,
    required StockBatch batch,
    required SalesInvoice invoice,
    required int quantity,
  }) {
    scope.assertOwns(batch.companyId);
    scope.assertOwns(invoice.companyId);
    if (invoice.status == DocumentStatus.posted ||
        invoice.status == DocumentStatus.reversed) {
      throw StateError('Only an unposted invoice can reserve stock.');
    }
    if (quantity <= 0 || quantity > batch.availableQuantity) {
      throw StateError('Requested quantity exceeds available stock.');
    }
    return StockReservation(
      batchId: batch.id,
      invoiceId: invoice.id,
      quantity: quantity,
    );
  }

  /// A posted invoice must have a balanced double-entry journal.
  void validatePosting({
    required CompanyScope scope,
    required SalesInvoice invoice,
    required JournalEntry journal,
    required List<StockReservation> reservations,
  }) {
    scope.assertOwns(invoice.companyId);
    scope.assertOwns(journal.companyId);
    if (invoice.status == DocumentStatus.posted ||
        invoice.status == DocumentStatus.reversed) {
      throw StateError('Invoice is not in a postable state.');
    }
    if (journal.sourceDocumentId != invoice.id || journal.isReversal) {
      throw StateError('Journal does not match the sales invoice.');
    }
    if (!journal.isBalanced) {
      throw StateError('Journal entry is not balanced.');
    }
    final reserved = reservations
        .where((item) => item.invoiceId == invoice.id)
        .fold(0, (sum, item) => sum + item.quantity);
    final requested = invoice.lines.fold(0, (sum, line) => sum + line.quantity);
    if (reserved != requested) {
      throw StateError('All invoice quantities must be reserved before posting.');
    }
  }

  /// Reversal keeps the original posted record intact and mirrors its journal.
  JournalEntry reverseJournal({
    required CompanyScope scope,
    required JournalEntry original,
    required String reversalId,
  }) {
    scope.assertOwns(original.companyId);
    if (!original.isBalanced || original.isReversal) {
      throw StateError('Only a balanced original journal can be reversed.');
    }
    return JournalEntry(
      id: reversalId,
      companyId: original.companyId,
      sourceDocumentId: original.sourceDocumentId,
      isReversal: true,
      lines: original.lines
          .map((line) => JournalLine(
                accountId: line.accountId,
                side: line.side == LedgerSide.debit
                    ? LedgerSide.credit
                    : LedgerSide.debit,
                amount: line.amount,
              ))
          .toList(growable: false),
    );
  }
}
