import 'package:dartz/dartz.dart';
import '../../../../../core/error/failure.dart';
import '../../domain/entities/booking_addon.dart';
import '../../domain/entities/booking_drink.dart';
import '../../domain/entities/booking_slots.dart';
import '../../domain/entities/customer_booking.dart';
import '../../../../../shared/rating_target.dart';
import '../../domain/repos/i_customer_booking_repo.dart';
import '../apis/customer_booking_api.dart';
import '../models/booking_slots_model.dart';
import '../models/customer_booking_model.dart';
import '../../../../../core/error/safe_either.dart';

class CustomerBookingRepo implements ICustomerBookingRepo {
  final CustomerBookingApi _api;

  CustomerBookingRepo(this._api);

  @override
  Future<Either<Failure, BookingSlots>> getSlots({
    required int shopId,
    required int serviceTypeId,
    required String date,
  }) async {
    final result = await _api.getSlots(
      shopId: shopId,
      serviceTypeId: serviceTypeId,
      date: date,
    );

    return result.mapSafe(
      (response) =>
          BookingSlotsModel.fromJson(response['data'] as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, (CustomerBooking, String)>> createBooking({
    required int shopId,
    required bool autoSelect,
    int? barberId,
    required int serviceTypeId,
    int? haircutStyleId,
    required String date,
    required String slotTime,
    required String paymentMethod,
    String? note,
    List<BookingAddon> addons = const [],
    List<BookingDrink> drinks = const [],
    bool useLoyaltyReward = false,
  }) async {
    final result = await _api.createBooking({
      'shopId': shopId,
      'autoSelect': autoSelect,
      'barberId': barberId,
      'serviceTypeId': serviceTypeId,
      'haircutStyleId': haircutStyleId,
      'date': date,
      'slotTime': slotTime,
      'paymentMethod': paymentMethod,
      'note': note,
      'addons': addons
          .map((a) => {'productId': a.productId, 'quantity': a.quantity})
          .toList(),
      'drinks': drinks
          .map((d) => {'drinkId': d.drinkId, 'quantity': d.quantity})
          .toList(),
      'useLoyaltyReward': useLoyaltyReward,
    });

    return result.map<(CustomerBooking, String)>(
      (response) => (
        CustomerBookingModel.fromJson(response['data'] as Map<String, dynamic>),
        response['message'] as String? ?? '',
      ),
    );
  }

  @override
  Future<Either<Failure, List<CustomerBooking>>> getBookings() async {
    final result = await _api.getBookings();

    return result.mapSafe(
      (response) => CustomerBookingModel.listFrom(response['data']),
    );
  }

  @override
  Future<Either<Failure, CustomerBooking>> getBooking(int id) async {
    final result = await _api.getBooking(id);

    return result.mapSafe(
      (response) => CustomerBookingModel.fromJson(
        response['data'] as Map<String, dynamic>,
      ),
    );
  }

  @override
  Future<Either<Failure, CustomerBooking>> cancelBooking(int id) async {
    final result = await _api.cancelBooking(id);

    return result.mapSafe(
      (response) => CustomerBookingModel.fromJson(
        response['data'] as Map<String, dynamic>,
      ),
    );
  }

  @override
  Future<Either<Failure, (CustomerBooking, String)>> rescheduleBooking({
    required int bookingId,
    required String date,
    required String slotTime,
  }) async {
    final result = await _api.rescheduleBooking(bookingId, {
      'date': date,
      'slotTime': slotTime,
    });

    return result.map<(CustomerBooking, String)>(
      (response) => (
        CustomerBookingModel.fromJson(response['data'] as Map<String, dynamic>),
        response['message'] as String? ?? '',
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> rateBooking({
    required int bookingId,
    required RatingTarget target,
    required int stars,
    String? note,
  }) async {
    final result = await _api.rateBooking({
      'bookingId': bookingId,
      'target': target.toApi,
      'stars': stars,
      'note': note,
    });

    return result.mapSafe((_) => unit);
  }
}
