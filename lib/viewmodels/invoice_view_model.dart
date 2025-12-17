import 'package:flutter/material.dart';
import '../repositories/invoice_repository.dart';
import '../models/invoice_model.dart';

class InvoiceViewModel with ChangeNotifier {
  final InvoiceRepository _invoiceRepository = InvoiceRepository();
  List<Invoice> _invoices = [];
  bool _isLoading = false;

  List<Invoice> get invoices => _invoices;
  bool get isLoading => _isLoading;

  Future<void> fetchInvoices() async {
    _isLoading = true;
    notifyListeners();
    try {
      _invoices = await _invoiceRepository.getInvoices();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createInvoice(Map<String, dynamic> invoiceData) async {
    final success = await _invoiceRepository.createInvoice(invoiceData);
    if (success) {
      await fetchInvoices();
    }
    return success;
  }

  Future<bool> deleteInvoice(int id) async {
    final success = await _invoiceRepository.deleteInvoice(id);
    if (success) {
      await fetchInvoices();
    }
    return success;
  }
}
