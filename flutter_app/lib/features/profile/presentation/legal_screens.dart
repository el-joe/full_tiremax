import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../services/presentation/tm_page_bits.dart';

Widget _contact(BuildContext context) => Center(
  child: TmButton(
    label: context.l10n.tmPagesContactUs,
    style: TmButtonStyle.outline,
    expand: false,
    onPressed: () => context.push('/contact'),
  ),
);

/// Web `/privacy-policy`: one reading panel.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return TmPage(
      title: l.profilePrivacyPolicy,
      children: [
        InfRead(
          sections: [
            InfSection(
              title: l.profilePrivacyPolicy,
              h1: true,
              children: [infP(l.privacyPolicyDescription)],
            ),
            InfSection(
              title: l.dataCollection,
              children: [
                infP(l.dataCollectionDescription),
                infBullets([
                  l.privacyPersonalInformation,
                  l.vehicleData,
                  l.paymentInformation,
                  l.locationData,
                ]),
              ],
            ),
            for (final (h, p) in [
              (l.howWeUseInformation, l.howWeUseInformationDescription),
              (l.dataProtection, l.dataProtectionDescription),
              (l.userRights, l.userRightsDescription),
              (l.havePrivacyQuestions, l.havePrivacyQuestionsDescription),
            ])
              InfSection(title: h, children: [infP(p)]),
          ],
          footer: [_contact(context)],
        ),
      ],
    );
  }
}

/// Web `/termsAndConditions`: one reading panel, five numbered sections.
class TermsAndConditionsScreen extends StatelessWidget {
  const TermsAndConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget h3(String t) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(t, style: tmH3),
    );
    return TmPage(
      title: l.profileTerms,
      children: [
        InfRead(
          sections: [
            InfSection(
              title: l.profileTerms,
              h1: true,
              children: [infP(l.termsAndConditionsDescription)],
            ),
            InfSection(
              title: '1. ${l.legalSectionIntroduction}',
              children: [
                infP(l.introductionParagraph1),
                infP(l.introductionParagraph2),
              ],
            ),
            InfSection(
              title: '2. ${l.legalSectionUserObligations}',
              children: [
                h3(l.informationAccuracy),
                infP(l.informationAccuracyDescription),
                h3(l.accountSecurity),
                infP(l.accountSecurityDescription),
              ],
            ),
            InfSection(
              title: '3. ${l.legalSectionPurchasesAndPayments}',
              children: [
                infP(l.purchasesAndPaymentsParagraph1),
                infBullets([
                  l.purchasesAndPaymentsParagraph2,
                  l.purchasesAndPaymentsParagraph3,
                ]),
              ],
            ),
            InfSection(
              title: '4. ${l.legalSectionWarranties}',
              children: [
                infP(l.warrantiesDescription),
                infBullets([
                  l.trafficAccidents,
                  l.misuse,
                  l.incorrectInstallation,
                  l.improperStorage,
                ]),
              ],
            ),
            InfSection(
              title: '5. ${l.legalSectionLimitationOfLiability}',
              children: [
                infP(l.limitationOfLiabilityParagraph1),
                infP(l.limitationOfLiabilityParagraph2),
              ],
            ),
          ],
          footer: [
            Text(
              l.lastUpdated,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
            _contact(context),
          ],
        ),
      ],
    );
  }
}
