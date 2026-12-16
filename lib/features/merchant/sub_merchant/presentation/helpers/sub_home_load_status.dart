import '../../../attendance/presentation/manager/member_attendance_state.dart';
import '../../../orders/presentation/manager/merchant_orders_state.dart';
import '../../../products/presentation/manager/merchant_products_state.dart';
import '../../../team/presentation/manager/my_merchant_member_state.dart';
import '../../../team/presentation/manager/my_schedule_state.dart';

class SubHomeLoadStatus {
  const SubHomeLoadStatus._();

  static bool isWaiting({
    required MyMerchantMemberState member,
    required MemberAttendanceState attendance,
    required MerchantOrdersState orders,
    required MerchantProductsState products,
    required MyScheduleState schedule,
  }) =>
      (member.member == null &&
          (member.status == MyMemberStatus.initial ||
              member.status == MyMemberStatus.loading)) ||
      (!attendance.hasLoaded &&
          attendance.status != MemberAttendanceStatus.failure) ||
      (orders.allOrders.isEmpty &&
          (orders.status == OrdersStatus.initial ||
              orders.status == OrdersStatus.loading)) ||
      (products.products.isEmpty &&
          (products.status == ProductsStatus.initial ||
              products.status == ProductsStatus.loading)) ||
      (schedule.days.isEmpty &&
          (schedule.status == MyScheduleStatus.initial ||
              schedule.status == MyScheduleStatus.loading));
}
