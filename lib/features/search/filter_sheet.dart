import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/localization/l10n_ext.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/theme_ext.dart';
import '../../core/utils/format.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/chips.dart';
import '../../core/widgets/overlays.dart';
import '../../data/models/dish.dart';
import '../../data/models/order.dart';
import '../../data/providers/search_providers.dart';

/// Opens the filter bottom sheet. Changes are applied with the Apply button.
Future<void> showFilterSheet(BuildContext context) {
  return showAppSheet<void>(
    context,
    builder: (BuildContext ctx) => const _FilterSheet(),
  );
}

class _FilterSheet extends ConsumerStatefulWidget {
  const _FilterSheet();

  @override
  ConsumerState<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<_FilterSheet> {
  late SearchFilters _draft = ref.read(searchFiltersProvider);

  static const List<DietaryTag> _tags = <DietaryTag>[
    DietaryTag.vegetarian,
    DietaryTag.vegan,
    DietaryTag.spicy,
  ];
  static const List<double> _ratings = <double>[0, 4.0, 4.5, 4.8];

  void _update(SearchFilters next) => setState(() => _draft = next);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        0,
        AppSpacing.gutter,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(l10n.filterTitle, style: context.text.headlineSmall),
              ),
              TextButton(
                onPressed: () =>
                    _update(SearchFilters(sort: _draft.sort)),
                child: Text(l10n.reset),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _label(context, l10n.filterMaxPrice, trailing: formatPrice(context, _draft.maxPrice)),
          Slider(
            value: _draft.maxPrice.toDouble(),
            min: 10,
            max: SearchFilters.priceCeiling.toDouble(),
            divisions: 11,
            label: formatPrice(context, _draft.maxPrice),
            onChanged: (double v) =>
                _update(_draft.copyWith(maxPrice: v.round())),
          ),
          const SizedBox(height: 8),
          _label(context, l10n.filterFulfillment),
          Wrap(
            spacing: 8,
            children: <Widget>[
              AppChip(
                label: l10n.filterAny,
                selected: _draft.fulfillment == null,
                onTap: () => _update(_draft.copyWith(fulfillment: null)),
              ),
              for (final Fulfillment f in Fulfillment.values)
                AppChip(
                  label: f.label(l10n),
                  icon: f.icon,
                  selected: _draft.fulfillment == f,
                  onTap: () => _update(_draft.copyWith(fulfillment: f)),
                ),
            ],
          ),
          const SizedBox(height: 8),
          _label(context, l10n.filterDietary),
          Wrap(
            spacing: 8,
            children: <Widget>[
              for (final DietaryTag t in _tags)
                AppChip(
                  label: t.label(l10n),
                  icon: t.icon,
                  selected: _draft.tags.contains(t),
                  onTap: () {
                    final Set<DietaryTag> next = <DietaryTag>{..._draft.tags};
                    if (!next.remove(t)) {
                      next.add(t);
                    }
                    _update(_draft.copyWith(tags: next));
                  },
                ),
            ],
          ),
          const SizedBox(height: 8),
          _label(context, l10n.filterMinRating),
          Wrap(
            spacing: 8,
            children: <Widget>[
              for (final double r in _ratings)
                AppChip(
                  label: r == 0 ? l10n.filterAny : '${r.toStringAsFixed(1)}+',
                  icon: r == 0 ? null : Icons.star_rounded,
                  selected: _draft.minRating == r,
                  onTap: () => _update(_draft.copyWith(minRating: r)),
                ),
            ],
          ),
          const SizedBox(height: 12),
          MergeSemantics(
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.filterAvailableToday,
                        style: context.text.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.filterAvailableTodayHint,
                        style: context.text.bodySmall?.copyWith(
                          color: context.mutedColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _draft.availableToday,
                  onChanged: (bool v) =>
                      _update(_draft.copyWith(availableToday: v)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          AppButton(
            label: l10n.apply,
            onPressed: () {
              ref.read(searchFiltersProvider.notifier).set(_draft);
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  Widget _label(BuildContext context, String text, {String? trailing}) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(text, style: context.text.labelLarge)),
          if (trailing != null)
            Text(
              trailing,
              style: context.text.labelLarge?.copyWith(
                color: context.inkPrimary,
              ),
            ),
        ],
      ),
    );
  }
}
