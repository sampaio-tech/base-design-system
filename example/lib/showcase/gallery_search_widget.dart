import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/copy.dart';
import 'gallery_directory.dart';

final class GallerySearchWidget extends StatefulWidget {
  const GallerySearchWidget({super.key, required this.families});
  final List<GalleryFamily> families;
  @override
  State<GallerySearchWidget> createState() => _GallerySearchWidgetState();
}

final class _GallerySearchWidgetState extends State<GallerySearchWidget> {
  final query = TextEditingController();
  final focus = FocusNode();
  GalleryFamily? selection;
  @override
  void dispose() {
    query.dispose();
    focus.dispose();
    super.dispose();
  }

  void choose(GalleryFamily? group) {
    focus.unfocus();
    query.clear();
    setState(() => selection = group);
  }

  void open(GalleryDestination destination) {
    focus.unfocus();
    Navigator.of(context).pop(destination);
  }

  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context),
        colors = BaseThemeWidget.of(context).colors;
    final family = selection;
    final browse = family == null && query.text.trim().isEmpty;
    final results = browse
        ? const <GalleryDestination>[]
        : galleryMatches(
            family == null ? widget.families : [family],
            query.text,
          );
    final total = widget.families.fold<int>(
      0,
      (count, group) => count + group.screens.length,
    );
    return Scaffold(
      backgroundColor: colors.backgroundPrimary,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(4, 8, 16, 8),
              child: Row(
                children: [
                  BackButton(
                    onPressed: family == null
                        ? () => Navigator.of(context).pop()
                        : () => choose(null),
                  ),
                  Expanded(
                    child: TextField(
                      controller: query,
                      focusNode: focus,
                      textInputAction: TextInputAction.search,
                      autocorrect: false,
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (text) {
                        final matches = galleryMatches(
                          family == null ? widget.families : [family],
                          text,
                        );
                        if (matches.length == 1) open(matches.single);
                      },
                      decoration: InputDecoration(
                        hintText: family?.name ?? copy.findScreen,
                        filled: true,
                        fillColor: colors.backgroundSecondary,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: query.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: MaterialLocalizations.of(
                                  context,
                                ).clearButtonTooltip,
                                onPressed: () {
                                  query.clear();
                                  focus.requestFocus();
                                  setState(() {});
                                },
                                icon: const Icon(Icons.clear),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: browse
                  ? ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      children: [
                        BaseSectionHeaderWidget(
                          title: copy.directorySummary(
                            widget.families.length,
                            total,
                          ),
                        ),
                        const SizedBox(height: 12),
                        LayoutBuilder(
                          builder: (context, space) {
                            final columns =
                                MediaQuery.textScalerOf(context).scale(16) >
                                        19 ||
                                    space.maxWidth < 310
                                ? 1
                                : 2;
                            return Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                for (final group in widget.families)
                                  SizedBox(
                                    width:
                                        (space.maxWidth - 10 * (columns - 1)) /
                                        columns,
                                    child: GalleryFamilyWidget(
                                      group: group,
                                      onPressed: () => choose(group),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ],
                    )
                  : ListView.builder(
                      key: ValueKey((family?.name, query.text)),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: results.length + 1,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return Semantics(
                            liveRegion: true,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                              child: Text(
                                results.isEmpty
                                    ? copy.noScreens
                                    : copy.screenCount(results.length),
                                style: TextStyle(
                                  color: colors.contentSecondary,
                                ),
                              ),
                            ),
                          );
                        }
                        final item = results[index - 1];
                        return ListTile(
                          key: ValueKey('result/${item.family}/${item.number}'),
                          title: Text(
                            copy.portuguese ? item.portuguese : item.english,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text('${item.family} · ${item.number}'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => open(item),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

final class GalleryFamilyWidget extends StatelessWidget {
  const GalleryFamilyWidget({
    super.key,
    required this.group,
    required this.onPressed,
  });
  final GalleryFamily group;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context),
        colors = BaseThemeWidget.of(context).colors;
    return BasePressButtonWidget(
      key: ValueKey('family/${group.name}'),
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        alignment: AlignmentDirectional.centerStart,
        minimumSize: const Size(48, 70),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: colors.backgroundSecondary,
        foregroundColor: colors.contentPrimary,
      ),
      onPressed: onPressed,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            group.watchPreview ? "Interval Timer" : group.name,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            group.watchPreview
                ? copy.watchPreviews(group.screens.length)
                : copy.screenCount(group.screens.length),
            style: TextStyle(
              color: colors.contentSecondary,
              fontSize: 14,
              fontWeight: FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
