import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/tajweed_parser.dart';
import '../widgets/tuma_toast.dart';

class KidsGiftStoreScreen extends StatelessWidget {
  final AppState state;
  const KidsGiftStoreScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final c = TumaColors.of(context);
    final ar = state.isAr;
    final gifts = GiftItem.forGender(state.childIsBoy);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            ar ? 'متجر هدايا البطل 🎁' : 'Kids Gift Store 🎁',
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12, start: 6),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: c.surfaceGold, borderRadius: BorderRadius.circular(999)),
                child: Text(
                  ar ? '⭐ ${TajweedParser.toArabicDigits(state.kidsPoints)} نقطة' : '⭐ ${state.kidsPoints} pts',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: c.accentGold),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.surfaceEmerald,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  ar
                      ? 'اختر هديتك المفضلة من نقاط القراءة والأذكار — وسيظهر طلبك لماما أو بابا لإحضارها لك!'
                      : 'Pick a reward using your reading & Adhkar points — your parents will see your request!',
                  style: TextStyle(fontSize: 13, color: c.primary, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 16),
              ...gifts.map((g) {
                final canAfford = state.kidsPoints >= g.cost;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: canAfford ? c.borderSubtle : c.borderSubtle.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: c.surfaceGold, borderRadius: BorderRadius.circular(14)),
                        child: Text(g.emoji, style: const TextStyle(fontSize: 26)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(ar ? g.nameAr : g.nameEn, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: c.textPrimary)),
                            Text(
                              ar ? '${TajweedParser.toArabicDigits(g.cost)} نقطة' : '${g.cost} points',
                              style: TextStyle(fontSize: 12, color: canAfford ? c.primary : c.textTertiary, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: canAfford ? c.primary : c.surfaceSubtle,
                          foregroundColor: canAfford ? c.textOnPrimary : c.textTertiary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: canAfford
                            ? () {
                                state.requestGift(g);
                                TumaToast.show(
                                  context,
                                  ar ? 'تم إرسال طلب ${g.nameAr} لولي الأمر بنجاح!' : 'Requested ${g.nameEn} from parents!',
                                  icon: Icons.card_giftcard_rounded,
                                );
                              }
                            : null,
                        child: Text(canAfford ? (ar ? 'اطلبها' : 'Redeem') : (ar ? 'قريباً' : 'Locked')),
                      ),
                    ],
                  ),
                );
              }),
              if (state.requestedGifts.isNotEmpty) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: c.surfaceGold,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: c.accentGold),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ar ? 'لوحة ولي الأمر — طلبات بانتظار التسليم (${TajweedParser.toArabicDigits(state.requestedGifts.length)})' : 'Parent Panel — Pending Requests (${state.requestedGifts.length})',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: c.primary),
                      ),
                      const SizedBox(height: 10),
                      ...state.requestedGifts.asMap().entries.map((entry) => Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(14)),
                            child: Row(
                              children: [
                                Expanded(child: Text(entry.value, style: const TextStyle(fontWeight: FontWeight.bold))),
                                FilledButton.tonalIcon(
                                  onPressed: () {
                                    state.approveAndDeliverGift(entry.key);
                                    TumaToast.show(
                                      context,
                                      ar ? 'تم تأكيد تسليم الهدية للبطل!' : 'Gift marked as delivered!',
                                      icon: Icons.check_circle_rounded,
                                    );
                                  },
                                  icon: const Icon(Icons.check_rounded, size: 16),
                                  label: Text(ar ? 'تم التسليم' : 'Delivered'),
                                ),
                              ],
                            ),
                          )),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
