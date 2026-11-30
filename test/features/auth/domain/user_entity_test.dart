import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/features/auth/domain/entities/user_entity.dart';

void main() {
  group('UserEntity role helpers', () {
    test('identifies a customer', () {
      const user = UserEntity(
        id: '1',
        email: 'customer@example.com',
        name: 'Customer',
        phone: '01000000000',
        role: UserRole.customer,
      );

      expect(user.isCustomer, isTrue);
      expect(user.isPharmacist, isFalse);
      expect(user.isSuperAdmin, isFalse);
      expect(user.hasPharmacy, isFalse);
    });

    test('identifies a pharmacist with a registered pharmacy', () {
      const user = UserEntity(
        id: '2',
        email: 'pharmacist@example.com',
        name: 'Pharmacist',
        phone: '01000000001',
        role: UserRole.pharmacist,
        pharmacyId: 'pharmacy-1',
      );

      expect(user.isPharmacist, isTrue);
      expect(user.hasPharmacy, isTrue);
    });

    test('pharmacist without pharmacy is not considered to have one', () {
      const user = UserEntity(
        id: '3',
        email: 'new@example.com',
        name: 'New Pharmacist',
        phone: '01000000002',
        role: UserRole.pharmacist,
      );

      expect(user.isPharmacist, isTrue);
      expect(user.hasPharmacy, isFalse);
    });
  });
}
