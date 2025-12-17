import '../api/dio_client.dart';
import '../models/invoice_model.dart';

class InvoiceRepository {
  Future<List<Invoice>> getInvoices() async {
    try {
      final resInvoices = await DioClient().dio.get('/facturas');
      final resClients = await DioClient().dio.get('/clientes');

      final invoicesData = resInvoices.data['data'] as List;
      final clientsData = resClients.data['data'] as List;
      final clientsMap = {for (var c in clientsData) c['id']: c};

      return invoicesData.map((json) {
        var invoice = Invoice.fromJson(json);
        Map<String, dynamic>? clientData;

        if (invoice.cliente != null) {
          clientData = invoice.cliente;
        } else if (invoice.clienteId != null) {
          clientData = clientsMap[invoice.clienteId];
        }

        if (clientData != null) {
          return Invoice(
            id: invoice.id,
            clienteId: invoice.clienteId,
            pedidoId: invoice.pedidoId,
            fecha: invoice.fecha,
            total: invoice.total,
            cliente: clientData,
          );
        }
        return invoice;
      }).toList();
    } catch (e) {
      print('Error fetching invoices: $e');
      return [];
    }
  }

  Future<bool> createInvoice(Map<String, dynamic> invoiceData) async {
    try {
      await DioClient().dio.post('/facturas', data: invoiceData);
      return true;
    } catch (e) {
      print('Error creating invoice: $e');
      return false;
    }
  }

  Future<bool> deleteInvoice(int id) async {
    try {
      await DioClient().dio.delete('/facturas/$id');
      return true;
    } catch (e) {
      print('Error deleting invoice: $e');
      return false;
    }
  }
}
