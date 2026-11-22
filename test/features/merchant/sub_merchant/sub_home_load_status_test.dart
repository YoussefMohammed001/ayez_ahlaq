import 'package:ayez_ahlaq/features/barber/attendance/domain/entities/current_attendance.dart';
import 'package:ayez_ahlaq/features/merchant/attendance/presentation/manager/member_attendance_state.dart';
import 'package:ayez_ahlaq/features/merchant/orders/presentation/manager/merchant_orders_state.dart';
import 'package:ayez_ahlaq/features/merchant/products/presentation/manager/merchant_products_state.dart';
import 'package:ayez_ahlaq/features/merchant/sub_merchant/presentation/helpers/sub_home_load_status.dart';
import 'package:ayez_ahlaq/features/merchant/team/domain/entities/merchant_member.dart';
import 'package:ayez_ahlaq/features/merchant/team/domain/entities/merchant_member_permissions.dart';
import 'package:ayez_ahlaq/features/merchant/team/presentation/manager/my_merchant_member_state.dart';
import 'package:ayez_ahlaq/features/merchant/team/presentation/manager/my_schedule_state.dart';
import 'package:flutter_test/flutter_test.dart';

final _member = MyMerchantMemberState(
  status: MyMemberStatus.success,
  member: const MerchantMember(
    id: 1,
    merchantId: 2,
    name: 'Sub',
    phoneNumber: '010',
    active: true,
    mustChangePassword: false,
    permissions: MerchantMemberPermissions(
      canManageProducts: false,
      canSell: false,
    ),
  ),
);

final _loadedAttendance = MemberAttendanceState(
  status: MemberAttendanceStatus.success,
  current: const CurrentAttendance.none(),
  fetchedAt: DateTime(2026, 11, 12),
);

bool _waiting({
  MyMerchantMemberState? member,
  MemberAttendanceState? attendance,
  OrdersStatus orders = OrdersStatus.success,
  ProductsStatus products = ProductsStatus.success,
  MyScheduleStatus schedule = MyScheduleStatus.success,
}) => SubHomeLoadStatus.isWaiting(
  member: member ?? _member,
  attendance: attendance ?? _loadedAttendance,
  orders: MerchantOrdersState(status: orders),
  products: MerchantProductsState(status: products),
  schedule: MyScheduleState(status: schedule),
);

void main() {
  test('everything finished, even with nothing to show, is not waiting', () {
    expect(_waiting(), isFalse);
  });

  test('nothing started yet is waiting', () {
    expect(
      SubHomeLoadStatus.isWaiting(
        member: const MyMerchantMemberState(),
        attendance: const MemberAttendanceState(),
        orders: const MerchantOrdersState(),
        products: const MerchantProductsState(),
        schedule: const MyScheduleState(),
      ),
      isTrue,
    );
  });

  test('one slow part keeps the whole home waiting', () {
    expect(_waiting(orders: OrdersStatus.loading), isTrue);
    expect(_waiting(products: ProductsStatus.loading), isTrue);
    expect(_waiting(schedule: MyScheduleStatus.loading), isTrue);
    expect(
      _waiting(
        attendance: const MemberAttendanceState(
          status: MemberAttendanceStatus.loading,
        ),
      ),
      isTrue,
    );
    expect(
      _waiting(
        member: const MyMerchantMemberState(status: MyMemberStatus.loading),
      ),
      isTrue,
    );
  });

  test('a failed request stops the waiting so the page can show it', () {
    expect(_waiting(orders: OrdersStatus.failure), isFalse);
    expect(
      _waiting(
        attendance: const MemberAttendanceState(
          status: MemberAttendanceStatus.failure,
        ),
      ),
      isFalse,
    );
  });
}
