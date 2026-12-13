import 'package:pharmacy_app/features/dashboard_pharmacy/data/modal/all_order_modal.dart';

abstract class AllOrderRemoteDatasource {
  Future<List<AllOrderModal>> getAllOrders();

  /// الصيدلي بيأكد إن الطلب اتسلّم للعميل.
  Future<void> orderDelivered(String orderId);
}
