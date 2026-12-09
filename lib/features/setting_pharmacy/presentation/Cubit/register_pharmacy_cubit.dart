import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacy_app/core/widget/toast_message.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pharmacy_app/features/setting_pharmacy/data/repositories/pharmacy_repositories.dart';
import 'package:pharmacy_app/features/setting_pharmacy/presentation/Cubit/register_pharmacy_state.dart';

import '../../data/models/pharmacy_modal.dart';

class PharmacyCubit extends Cubit<PharmacyState> {
  final PharmacyRepositoryImpl repository;
  final FlutterSecureStorage storage;

  static const _cacheKey = 'pharmacy';

  PharmacyCubit({
    required this.repository,
    required this.storage,
  }) : super(PharmacyInitial());

  Future<PharmacyModel?> _readCache() async {
    final raw = await storage.read(key: _cacheKey);
    if (raw == null) return null;
    try {
      return PharmacyModel.fromJson(jsonDecode(raw));
    } catch (_) {
      // كاش تالف: نمسحه ونكمل كأنه مفيش كاش
      await storage.delete(key: _cacheKey);
      return null;
    }
  }

  Future<void> _writeCache(PharmacyModel pharmacy) =>
      storage.write(key: _cacheKey, value: jsonEncode(pharmacy.toJson()));

  Future<void> registerPharmacy(RegisterPharmacyRequest pharmacy) async {
    emit(PharmacyLoading());

    try {
      final result = await repository.registerPharmacy(pharmacy);
      await _writeCache(result);
      emit(PharmacySuccess(result));
    } catch (e) {
      emit(PharmacyError(AppToast.getErrorMessage(
        e,
        fallback: 'تعذر إتمام العملية الخاصة بالصيدلية. حاول مرة أخرى.',
      )));
    }
  }

  /// بيعرض الكاش فورًا لو موجود، وبعدها بيحدّث من السيرفر بشكل صامت.
  Future<void> getPharmacy() async {
    final cached = await _readCache();

    if (cached != null) {
      emit(PharmacySuccess(cached));
    } else {
      emit(PharmacyLoading());
    }

    try {
      final fresh = await repository.getPharmacy();
      await _writeCache(fresh);
      if (!isClosed) emit(PharmacySuccess(fresh));
    } catch (e) {
      // لو في بيانات معروضة من الكاش نسكت، ولو مفيش نبيّن الخطأ
      if (cached == null && !isClosed) {
        emit(PharmacyError(AppToast.getErrorMessage(
          e,
          fallback: 'تعذر تحميل بيانات الصيدلية. حاول مرة أخرى.',
        )));
      }
    }
  }

  Future<void> pharmacyStatus(bool status) async {
    // آخر بيانات معروضة (من الحالة الحالية، ثم الكاش)
    final current = state is PharmacySuccess
        ? (state as PharmacySuccess).pharmacy
        : await _readCache();

    try {
      await repository.pharmacyStatus(status);

      if (current != null) {
        final updated = current.copyWith(isOpen: status);
        await _writeCache(updated);
        emit(PharmacySuccess(updated));
      }
    } catch (e) {
      final message = AppToast.getErrorMessage(
        e,
        fallback: 'تعذر تغيير حالة الصيدلية. حاول مرة أخرى.',
      );

      emit(current != null
          ? PharmacyActionError(current, message)
          : PharmacyError(message));
    }
  }
}
