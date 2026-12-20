import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Instalment choices of the checkout (web `Checkout.tsx` local state); the
/// rest of the form lives in `checkoutDraftProvider`.
class CheckoutFormState {
  const CheckoutFormState({
    this.downPayment = 0,
    this.installmentMonths = 0,
    this.proofPath,
  });

  /// 0 = untouched: the minimum down payment applies.
  final num downPayment;

  /// 0 = untouched: the first offered plan applies.
  final int installmentMonths;
  final String? proofPath;
}

class CheckoutFlowNotifier extends Notifier<CheckoutFormState> {
  @override
  CheckoutFormState build() => const CheckoutFormState();

  void setDownPayment(num v) => state = CheckoutFormState(
    downPayment: v,
    installmentMonths: state.installmentMonths,
    proofPath: state.proofPath,
  );
  void setInstallmentMonths(int v) => state = CheckoutFormState(
    downPayment: state.downPayment,
    installmentMonths: v,
    proofPath: state.proofPath,
  );
  void setProofPath(String v) => state = CheckoutFormState(
    downPayment: state.downPayment,
    installmentMonths: state.installmentMonths,
    proofPath: v,
  );
}

final checkoutFlowProvider =
    NotifierProvider<CheckoutFlowNotifier, CheckoutFormState>(
      CheckoutFlowNotifier.new,
    );
