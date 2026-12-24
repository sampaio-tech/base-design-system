part of 'health_flow_widget.dart';

final class HealthFavoritesWidget extends StatefulWidget {
  const HealthFavoritesWidget({
    super.key,
    required this.date,
    required this.meal,
    required this.vivid,
    required this.favorites,
    required this.onBack,
    required this.onChoose,
  });
  final String date;
  final Meal meal;
  final bool vivid;
  final List<HealthProduct> favorites;
  final VoidCallback onBack;
  final void Function(HealthProduct?, bool) onChoose;
  @override
  State<HealthFavoritesWidget> createState() => _HealthFavoritesWidgetState();
}

final class _HealthFavoritesWidgetState extends State<HealthFavoritesWidget> {
  final search = TextEditingController();
  bool editing = false;

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    final palette = HealthPalette.of(context);
    final query = normalizeGalleryQuery(search.text);
    final results = widget.favorites.where(
      (item) => normalizeGalleryQuery(copy.name(item.name)).contains(query),
    );
    return BaseScaffoldWidget(
      header: RegistrationHeaderWidget(
        title:
            '${widget.date} · ${copy(widget.meal.english, widget.meal.portuguese)}',
        onBack: widget.onBack,
        trailing: IconButton(
          tooltip: editing
              ? copy('Done', 'Concluir')
              : copy('Edit favorites', 'Editar favoritos'),
          onPressed: () => setState(() => editing = !editing),
          icon: BaseIconWidget(
            editing ? BaseIconData.check : BaseIconData.edit,
          ),
        ),
      ),
      content: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),
            HealthTextWidget(
              copy('My favorites', 'Meus favoritos'),
              size: 31,
              heavy: true,
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('health/search'),
              controller: search,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: copy('Search favorites', 'Buscar nos favoritos'),
                filled: true,
                fillColor: palette.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                prefixIcon: const Center(
                  widthFactor: 1,
                  child: BaseIconWidget(BaseIconData.search),
                ),
                suffixIcon: search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).clearButtonTooltip,
                        icon: const BaseIconWidget(BaseIconData.delete),
                        onPressed: () => setState(search.clear),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            if (editing)
              HealthTextWidget(
                copy(
                  'Edit a food and use the star at review to update your list when saving.',
                  'Edite um alimento e use a estrela na revisão para atualizar a lista ao salvar.',
                ),
                size: 14,
                secondary: true,
              ),
            if (results.isEmpty)
              HealthTextWidget(
                copy('No favorites found', 'Nenhum favorito encontrado'),
                secondary: true,
              ),
            for (final (index, item) in results.indexed) ...[
              if (index > 0) const Divider(height: 1, indent: 56),
              ListTile(
                key: ValueKey(
                  'health/favorite/${widget.favorites.indexOf(item)}',
                ),
                contentPadding: EdgeInsets.zero,
                minTileHeight: 65,
                leading: RegistrationSpotWidget(
                  name: item.name,
                  vivid: widget.vivid,
                ),
                title: HealthTextWidget(copy.name(item.name)),
                subtitle: HealthTextWidget(
                  '${copy.decimal(item.quantity)} ${copy.unit(item.unit, item.quantity)} · ${copy.energy(item.calories)}',
                  size: 14,
                  secondary: true,
                ),
                trailing: CircleAvatar(
                  radius: 21,
                  backgroundColor: palette.surface,
                  child: BaseIconWidget(
                    editing ? BaseIconData.edit : BaseIconData.plus,
                    color: palette.action,
                    size: editing ? 21 : 30,
                  ),
                ),
                onTap: () {
                  FocusScope.of(context).unfocus();
                  widget.onChoose(item, editing);
                },
              ),
            ],
          ],
        ),
      ),
      footer: RegistrationFooterWidget(
        note: copy(
          'Sample data · Review before saving',
          'Dados de exemplo · Revise antes de salvar',
        ),
        label: copy('Add favorite', 'Adicionar favorito'),
        onPressed: () => widget.onChoose(null, false),
      ),
    );
  }
}

final class RegistrationHeaderWidget extends StatelessWidget {
  const RegistrationHeaderWidget({
    super.key,
    required this.title,
    required this.onBack,
    required this.trailing,
  });
  final String title;
  final VoidCallback onBack;
  final Widget trailing;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10),
    child: Row(
      children: [
        IconButton(
          key: const ValueKey('health/registration-back'),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: onBack,
          icon: const BaseIconWidget(BaseIconData.back),
        ),
        Expanded(child: HealthTextWidget(title, center: true)),
        trailing,
      ],
    ),
  );
}

final class RegistrationFooterWidget extends StatelessWidget {
  const RegistrationFooterWidget({
    super.key,
    required this.label,
    required this.onPressed,
    this.note,
  });
  final String? note;
  final String label;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 8, 18, 4),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (note != null && MediaQuery.viewInsetsOf(context).bottom == 0) ...[
          HealthTextWidget(note!, size: 13, secondary: true, center: true),
          const SizedBox(height: 14),
        ],
        HealthActionWidget(label, onPressed, primary: true),
      ],
    ),
  );
}

final class RegistrationSpotWidget extends StatelessWidget {
  const RegistrationSpotWidget({
    super.key,
    required this.name,
    required this.vivid,
  });
  final String name;
  final bool vivid;
  @override
  Widget build(BuildContext context) {
    final drawing = switch (name) {
      'Banana' =>
        '<path d="M34 7Q42 36 7 34Q23 51 39 30Q44 18 34 7" fill="#FFBC17"/><path stroke="#946534" stroke-width="4" d="M34 8l-2-5"/>',
      'Scrambled eggs' =>
        '<circle cx="24" cy="24" r="21" fill="#E8BD7A"/><circle cx="24" cy="24" r="18" fill="#FFF8EA"/><circle cx="26" cy="22" r="10" fill="#FFAB12"/>',
      'Pancakes with berries' =>
        '<rect x="3" y="24" width="42" height="13" rx="6" fill="#B85712"/><rect x="3" y="19" width="42" height="12" rx="6" fill="#EE952A"/><rect x="3" y="13" width="42" height="11" rx="5" fill="#FFC457"/><circle cx="17" cy="11" r="6" fill="#DF2547"/><circle cx="28" cy="9" r="6" fill="#343A86"/>',
      'Berries' =>
        '<circle cx="17" cy="22" r="12" fill="#E32752"/><circle cx="32" cy="18" r="10" fill="#AE204C"/><circle cx="29" cy="32" r="10" fill="#3B4895"/>',
      'Greek yogurt' => Illustration.milk.markup,
      'Grilled chicken' => Illustration.dinner.markup,
      'Brown rice' => Illustration.rice.markup,
      _ => null,
    };
    return CircleAvatar(
      radius: 22,
      backgroundColor: HealthPalette.of(context).surface,
      child: !vivid
          ? const BaseIconWidget(BaseIconData.star, size: 22)
          : drawing != null
          ? SvgPicture.string(
              drawing.startsWith('<svg')
                  ? drawing
                  : '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48">$drawing</svg>',
              width: 32,
              height: 32,
              excludeFromSemantics: true,
            )
          : name == 'Whole wheat bread'
          ? const BaseIllustrationWidget(BaseIllustrationData.toast, size: 32)
          : const HealthSpotWidget(BaseIconData.nutrition, vivid: true),
    );
  }
}
