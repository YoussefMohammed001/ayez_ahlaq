import 'package:flutter/material.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../../../core/widgets/section_title.dart';
import '../../../../../generated/l10n.dart';
import '../manager/booking_flow_cubit.dart';
import '../manager/booking_flow_state.dart';
import 'booking_addons_picker_field.dart';
import 'booking_drinks_picker_field.dart';
import 'booking_free_payment_note.dart';
import 'booking_payment_methods_row.dart';

class BookingSummaryOptions extends StatelessWidget {
  final BookingFlowState state;
  final BookingFlowCubit cubit;
  final bool serviceFree;
  final TextEditingController noteController;

  const BookingSummaryOptions({
    super.key,
    required this.state,
    required this.cubit,
    required this.serviceFree,
    required this.noteController,
  });

  @override
  Widget build(BuildContext context) {
    final detail = state.shopDetail!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (detail.drinks.isNotEmpty) ...[
          SectionTitle(title: S().drinksTitle),
          BookingDrinksPickerField(
            shopDrinks: detail.drinks,
            selectedDrinks: state.drinks,
            onQuantityChanged: cubit.setDrinkQuantity,
          ),
        ],
        if (detail.addons.isNotEmpty) ...[
          SectionTitle(title: S().walkInAddonsLabel),
          BookingAddonsPickerField(
            shopAddons: detail.addons,
            selectedAddons: state.addons,
            onQuantityChanged: cubit.setAddonQuantity,
          ),
        ],
        SectionTitle(title: S().paymentMethodsSectionTitle),
        if (serviceFree && state.addonsTotal + state.drinksTotal == 0)
          const BookingFreePaymentNote()
        else
          BookingPaymentMethodsRow(
            methods: detail.paymentMethods,
            selectedCode: state.paymentMethod,
            onSelected: cubit.setPaymentMethod,
          ),
        SectionTitle(title: S().walkInNoteLabel),
        AppTextField(
          controller: noteController,
          hint: S().walkInNoteLabel,
          maxLines: 3,
        ),
      ],
    );
  }
}
