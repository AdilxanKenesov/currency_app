import 'package:currency_app/core/theme/app_colors.dart';
import 'package:currency_app/core/theme/app_theme.dart';
import 'package:currency_app/domain/model/currency.dart';
import 'package:flutter/material.dart';

import 'flag_avatar.dart';

Future<String?> showCurrencyPicker(
  BuildContext context, {
  required List<Currency> currencies,
  String? selected,
  bool includeUzs = true,
}) {
  final all = [if (includeUzs) Currency.uzs, ...currencies];
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _PickerBody(all: all, selected: selected),
  );
}

class _PickerBody extends StatefulWidget {
  const _PickerBody({required this.all, this.selected});
  final List<Currency> all;
  final String? selected;

  @override
  State<_PickerBody> createState() => _PickerBodyState();
}

class _PickerBodyState extends State<_PickerBody> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final list = q.isEmpty
        ? widget.all
        : widget.all
              .where(
                (c) =>
                    c.code.toLowerCase().contains(q) ||
                    c.nameUz.toLowerCase().contains(q) ||
                    c.nameEn.toLowerCase().contains(q),
              )
              .toList();

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * .82,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Valyutani tanlang',
                  style: AppText.h1.copyWith(fontSize: 22),
                ),
                const SizedBox(height: 14),
                TextField(
                  autofocus: false,
                  onChanged: (v) => setState(() => _query = v),
                  style: const TextStyle(color: AppColors.text),
                  decoration: _searchDecoration(),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              itemCount: list.length,
              itemBuilder: (context, i) {
                final c = list[i];
                final active = c.code == widget.selected;
                return ListTile(
                  onTap: () => Navigator.pop(context, c.code),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  tileColor: active ? AppColors.navActive : null,
                  leading: FlagAvatar(code: c.code, size: 36),
                  title: Text(c.code, style: AppText.body),
                  subtitle: Text(c.nameUz, style: AppText.caption),
                  trailing: active
                      ? const Icon(Icons.check_rounded, color: AppColors.text)
                      : null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

InputDecoration _searchDecoration() => InputDecoration(
  hintText: 'Valyuta qidirish…',
  hintStyle: const TextStyle(color: AppColors.muted),
  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.muted),
  filled: true,
  fillColor: AppColors.card,
  contentPadding: const EdgeInsets.symmetric(vertical: 14),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: const BorderSide(color: AppColors.cardBorder),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: const BorderSide(color: AppColors.cardBorder),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: const BorderSide(color: Color(0x33FFFFFF)),
  ),
);

InputDecoration searchFieldDecoration() => _searchDecoration();
