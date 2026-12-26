# Afnan Software — Product Requirements Baseline

Status: approved scope baseline, implementation is incremental. This document records requirements; it does not imply every feature is already implemented.

## Product and platforms
- Product: Afnan Software.
- Initial company profile: Ghufran Enterprises Okara, Pakistan. Each future company has independent branding and data.
- Native Flutter applications for Windows desktop, iOS and Android. Web is not a primary target.
- Online and offline operation with reliable synchronization.
- English and Urdu interface, including bilingual print templates.
- Multiple named employee accounts; owner is Master Admin.
- Desktop-first professional workspace with sidebar, dense invoice grid and keyboard/barcode workflows; responsive mobile dashboard, invoice/order screens and bottom navigation.
- Per-user/device theme preference (dark/light), persisted independently.
- Visual identity: premium navy/black, electric blue and gold; Afnan A mark and wordmark.

## Core business modules
1. Dashboard: sales, purchases, gross/net profit, expenses, cash/bank, stock valuation, receivables and payables.
2. Sales: cash/credit invoices, discounts, returns, delivery challans, receipts, print, estimates/quotations.
3. Purchases: purchase orders, goods-received notes, supplier invoices/returns, free schemes and bonus quantities.
4. Inventory: products, categories, brands, batches, expiry, barcode, rack, warehouse/branch transfers, opening stock, adjustments, physical counts, damaged/expired/short stock, valuation and alerts.
5. Customers and suppliers: master records, ledgers, credit limits, statements and balances.
6. Accounting/finance: double-entry journals, chart of accounts, general ledger, trial balance, P&L, balance sheet, cash/bank books, reconciliation, debit/credit notes, opening/closing balances, financial-year close and locked periods.
7. Expenses and other income.
8. Salesmen: profiles, allocations, territories, targets, commission, sales/recovery ledgers, customer visits/routes and performance.
9. HR/payroll: employees, attendance, salaries, advances, commission and deductions.
10. Reports: daily/monthly/yearly and customer/product/salesman/stock/financial reports.
11. Users, permissions, audit, backup/sync and settings.
12. Print Studio: invoices, purchases, receipts, vouchers, returns, challans, estimates, quotations, statements, stock reports, financial reports and payslips.

## Medicine distribution workflows
- Batch-wise purchase and sale with expiry date and supplier traceability.
- Expiry alerts configurable for 30/60/90 days.
- Free schemes such as 10+2 and 20+5, with bonus quantity separately traceable.
- Configurable trade, retail and net rates; company-wise medicine/product records.
- Shortage, damaged, expired and near-expiry stock workflows.
- Product/supplier-specific expiry return policy and configurable warranty/terms; medicine expiry policy is not generic product warranty.
- Invoice product selection shows current physical stock, available-to-sell, reserved demand, batch quantities/expiry, pending purchase quantities, purchase history and customer-specific sales price history.
- Customer price autofill may use only that same customer's latest valid posted invoice price, then customer price list/default selling price. Manual overrides require permission and audit.
- Estimates and quotations never affect stock, ledgers or profit until converted and posted.

## Inventory costing and controls
- Selectable FIFO or moving weighted-average costing.
- One consistent valuation method per company/defined accounting scope; never mix methods in a valuation.
- Costing-policy changes require owner authorization, accounting-period controls, migration/revaluation plan and immutable audit trail.
- Inventory adjustments, transfers, returns and physical counts require reason, actor, timestamp and audit trail.
- Physical on-hand, reserved/allocated and available-to-sell are separate quantities.
- Pending order booking is not a sale and does not post customer debt or deduct physical stock. Reservations reduce available-to-sell only.
- Revalidate stock on server when offline orders sync or are fulfilled; prevent overselling and double posting.

## Salesman and recovery
- Distinguish assigned/allocated salesman from actual selling salesman.
- Fixed and flexible customer allocation with complete transfer history.
- Customer outstanding is authoritative in the customer ledger. Salesman ledger tracks responsibility, collection and handover, not a duplicate customer liability.
- Cash, bank and cheque receipts; partial/full and multi-invoice allocation; unsubmitted recovery, cash-in-hand, handover and reconciliation.
- Salesman targets, commissions, route plans and daily visit management.
- Mobile order booking includes customer, products, batch/expiry, live or last-synced stock, rates, schemes, credit/outstanding subject to permissions, and previous items. Offline bookings queue safely and show last sync time. Office reviews and converts booking to invoice/dispatch.

## Invoice workspace
- 5–10 simultaneous invoice drafts/tabs.
- Hold and resume restores exact customer, lines, quantities, rates, discounts and cursor/work state.
- Draft/held documents auto-save and do not post stock, customer ledger or profit.
- Concurrency control, ownership/locking and duplicate-post prevention.
- Proposed default shortcuts (customizable): F1 help; F2 customer search; F3 product search; F4 new customer; F5 refresh; F6 purchase; F7 stock inquiry; F8 new invoice; F9 estimate; F10 payment/recovery; F11 receipt voucher; F12 print; Ctrl+S save; Ctrl+P print; Ctrl+F global search; Ctrl+N new; Esc close/cancel; Ctrl+K command center; Ctrl+H hold; Ctrl+Tab next invoice; Ctrl+Shift+Tab previous; Alt+R resume. Detect conflicts and support barcode scanners and keyboard navigation.

## Security, tenant isolation and approvals
- True multi-company/multi-tenant isolation for invoices, ledgers, stock, customers, suppliers, users, files, reports and backups.
- Tenant-scoped identifiers, backend/API authorization, database row-level security where supported, and automated cross-tenant access tests. UI hiding alone is not security.
- Owner Master Admin; granular View/Add/Edit/Delete/Print/Export/Approve permissions, module access, financial/report visibility, salesman/customer scope, discount and amount limits.
- Employee PIN, sensitive-action passcode and owner master passcode; mandatory protection for sensitive settings and financial actions.
- Owner approval required for invoice cancellation and other configured sensitive actions. Invoice cancellation/deletion requires passcode, approval and reason; posted documents are never hard-deleted and are corrected by reversal/credit note.
- Permission history, activity audit, device restriction, emergency lock/suspension, auto-lock, failed-attempt lockout and owner alert; 2FA for critical remote approvals.
- Company deletion requires owner authorization, verified export/backup, explicit confirmation, audit and recovery/retention safeguards. Platform support access is restricted and audited.

## Data safety, backups and updates
- Posted financial records are immutable; corrections use linked reversals/credit notes.
- Versioned database migrations, integrity checks, verified pre-update backup, rollback/recovery path and migration history.
- Never silently overwrite or delete business data during app updates.
- Encrypted independent backups to Dropbox, plus local/external backup options. Dropbox is a backup destination, not the live database.
- Proposed Dropbox policy: daily incremental, weekly full, monthly archive, version history, backup health/failure alerts, integrity verification and owner-only restore.
- Restore must be tested and audited; backup success is not claimed until verified.
- Offline-first local database and robust sync queue with conflict detection, idempotency keys, retry, visible sync status and server-authoritative posting/stock checks.

## Print Studio
- A-to-Z configurable templates for all supported document types.
- A4/A5/A6/Letter/custom and thermal 58mm/80mm; portrait/landscape; margins, fonts, sizes, spacing, header/footer, page numbering, B&W/color.
- Company logo, address, phone/email, NTN/STRN, bank details, invoice numbering, branch headers, stamp/signature, watermark, barcode/QR, bilingual English/Urdu text and per-document terms/warranty.
- Preview and test print before saving; template versioning and per-company/per-branch settings.

## WhatsApp reminders
- Official WhatsApp Business Platform/API integration only; no assumption that a personal WhatsApp account can be automated.
- Admin-selectable automatic mode (due-date/overdue rules) and manual review/edit/send mode; configurable per customer/reminder type where practical.
- Consent/opt-in, approved templates as required, role permissions, duplicate-send protection, delivery/status logs and audit.
- Recalculate outstanding after each payment and stop/update reminders automatically.
- Meta approval, business verification, templates and fees may apply; credentials must be provided/authorized by the company owner.

## Integrations
- Dropbox encrypted backup integration.
- Official WhatsApp Business Platform/API reminder integration.
- Integrations remain disabled until the owner connects and authorizes the relevant accounts/secrets.

## Quality and release standards
- Unit, integration, end-to-end, regression, accounting reconciliation, inventory costing, tenant-isolation, permissions, offline-sync, backup/restore, migration, print, load/performance and security tests.
- Test large datasets, concurrency, duplicate requests, clock/time-zone edge cases and interrupted network/power scenarios.
- Staged releases, monitoring/error logging, safe migrations and rollback.
- No software can honestly guarantee zero bugs; target minimal defects, no intentional data loss and verifiable recovery.

## Migration from existing Bookkeeper software
- Preserve an import path for customers, suppliers, products, stock and opening balances after source data is inspected and mapped.
- Do not assume which migration scope was selected in the earlier discussion. No live import until the owner/source files and mapping are verified.
- Dry-run import, row-level error report, duplicate detection, balance reconciliation, backup and owner sign-off before production import.

## Delivery principle
Build real, tested workflows in safe increments. A visible placeholder is not a completed feature. Do not label the product production-ready until persistence, accounting, stock, security, sync, backup/restore and release checks are implemented and verified.
