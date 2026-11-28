import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:grocer_mate/core/theme/theme_context.dart';
import 'package:grocer_mate/core/widgets/status_panel.dart';

import '../../controllers/shopping_bloc.dart';
import '../../controllers/shopping_event.dart';
import '../../controllers/shopping_state.dart';
import 'shopping_line_tile.dart';

class const ShoppingItemsList({
  super.key,
  required final String title,
  required final bool saved,
  required final ShopState state,
  required final Widget emptyState,
  required final VoidCallback onSettings,
  final Widget? header,
  final Widget? footer,
}) extends StatefulWidget {
  @override
  State<ShoppingItemsList> createState() => _ShoppingItemsListState();
}

class _ShoppingItemsListState() extends State<ShoppingItemsList> {
  Set<String>? _selection;

  @override
  Widget build(BuildContext context) {
    final saved = widget.saved;
    final state = widget.state;
    final data = state.data;
    final lines = saved ? data?.saved : data?.cart;
    final bloc = context.read<ShoppingBloc>();
    final selection = _selection;
    final ids =
        lines?.map((line) => line.product.id).toSet() ?? const <String>{};
    final selected = selection?.intersection(ids) ?? const <String>{};

    return CustomScrollView(
      key: PageStorageKey(saved ? 'saved' : 'cart'),
      slivers: [
        //------------ Header ---------------

        SliverPadding(
          padding: const .fromLTRB(20, 16, 20, 10),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: context.textTheme.headlineLarge,
                  ),
                ),
                IconButton.outlined(
                  tooltip: 'Settings',
                  onPressed: widget.onSettings,
                  icon: const Icon(Icons.tune_rounded, size: 21),
                ),
              ],
            ),
          ),
        ),

        //------------ Loading or Error ---------------
        if (lines == null)
          SliverToBoxAdapter(
            child: state.loadError
                ? StatusPanel(
                    icon: Icons.error_outline,
                    title: 'Couldn’t load your lists',
                    message: 'Try opening your cart again.',
                    action: 'Try again',
                    onAction: () => bloc.add(const ShopStarted()),
                  )
                : const Center(
                    child: Padding(
                      padding: .all(36),
                      child: CircularProgressIndicator(),
                    ),
                  ),
          )
        else ...[
          //------------ Checkout Status and Empty List ---------------

          if (widget.header case final header?)
            SliverPadding(
              padding: const .fromLTRB(20, 0, 20, 12),
              sliver: SliverToBoxAdapter(child: header),
            ),
          if (lines.isEmpty && (saved || data?.pending == null))
            SliverToBoxAdapter(child: widget.emptyState),

          if (lines.isNotEmpty) ...[
            //------------ Selection Controls ---------------

            SliverPadding(
              padding: const .fromLTRB(20, 0, 20, 8),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        selection != null
                            ? '${selected.length} selected'
                            : '${lines.length} ${lines.length == 1 ? 'product' : 'products'}',
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() {
                        _selection = selection == null ? {} : null;
                      }),
                      child: Text(
                        selection == null ? 'Select items' : 'Cancel selection',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (selection != null)
              SliverPadding(
                padding: const .fromLTRB(20, 0, 20, 10),
                sliver: SliverToBoxAdapter(
                  child: Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: () => setState(() {
                          _selection = selected.length == ids.length ? {} : ids;
                        }),
                        child: Text(
                          selected.length == ids.length
                              ? 'Deselect all'
                              : 'Select all',
                        ),
                      ),
                      FilledButton.tonal(
                        onPressed: selected.isEmpty
                            ? null
                            : () {
                                bloc.add(
                                  ItemsMoved(selected, fromSaved: saved),
                                );
                                setState(() => _selection = null);
                              },
                        child: Text(
                          saved ? 'Move selected to cart' : 'Save selected',
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            //------------ Item List ---------------
            SliverPadding(
              padding: const .symmetric(horizontal: 20),
              sliver: SliverList.separated(
                itemCount: lines.length,
                separatorBuilder: (_, _) => const SizedBox(height: 9),
                itemBuilder: (context, index) {
                  final line = lines[index];
                  final id = line.product.id;
                  return ShoppingLineTile(
                    key: ValueKey(id),
                    line: line,
                    saved: saved,
                    selected: selected.contains(id),
                    onSelect: selection == null
                        ? null
                        : (value) => setState(() {
                            if (value) {
                              selection.add(id);
                            } else {
                              selection.remove(id);
                            }
                          }),
                  );
                },
              ),
            ),

            //------------ Cart Summary ---------------
            if (widget.footer case final footer?)
              SliverPadding(
                padding: const .fromLTRB(20, 16, 20, 24),
                sliver: SliverToBoxAdapter(child: footer),
              ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
        ],
      ],
    );
  }
}
