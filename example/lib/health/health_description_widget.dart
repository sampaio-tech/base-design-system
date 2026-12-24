part of 'health_flow_widget.dart';

final class HealthDescriptionWidget extends StatefulWidget {
  const HealthDescriptionWidget({
    super.key,
    required this.day,
    required this.initial,
    required this.vivid,
    this.focusOnOpen = false,
  });
  final DateTime day;
  final String initial;
  final bool vivid, focusOnOpen;
  @override
  State<HealthDescriptionWidget> createState() =>
      _HealthDescriptionWidgetState();
}

final class _HealthDescriptionWidgetState
    extends State<HealthDescriptionWidget> {
  late final description = TextEditingController(text: widget.initial);
  final focus = FocusNode();
  bool closed = false;
  bool explaining = false;

  @override
  void dispose() {
    description.dispose();
    focus.dispose();
    super.dispose();
  }

  void finish(HealthDraft? draft) {
    if (closed) return;
    closed = true;
    focus.unfocus();
    Navigator.pop(context, draft);
  }

  Future<void> voice() async {
    if (explaining || closed) return;
    explaining = true;
    focus.unfocus();
    final write = await BaseAdaptiveSheetWidget.show<bool>(
      context,
      preferredHeight: 467,
      usePrimarySurface: true,
      padding: const EdgeInsets.fromLTRB(18, 32, 18, 12),
      child: BaseThemeWidget(
        data: BaseThemeWidget.of(context),
        child: HealthVoiceWidget(vivid: widget.vivid),
      ),
    );
    explaining = false;
    if (mounted && !closed && write == true) focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    final palette = HealthPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: HealthTextWidget(
                copy('Describe your meal', 'Descreva sua refeição'),
                size: 22,
                heavy: true,
              ),
            ),
            IconButton(
              key: const ValueKey('health/description-close'),
              tooltip: copy.cancel,
              onPressed: () => finish(null),
              icon: const BaseIconWidget(BaseIconData.delete),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final text in [true, false]) ...[
              if (!text) const SizedBox(width: 8),
              Expanded(
                child: Semantics(
                  selected: text,
                  child: BasePressButtonWidget(
                    key: ValueKey(
                      text ? 'health/focus-description' : 'health/voice-info',
                    ),
                    onPressed: text ? () => focus.requestFocus() : voice,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      backgroundColor: text ? palette.ink : palette.surface,
                      foregroundColor: text ? palette.surface : palette.ink,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (widget.vivid) ...[
                          BaseIconWidget(
                            text
                                ? BaseIconData.checklist
                                : BaseIconData.microphone,
                            color: text
                                ? palette.surface
                                : palette.nutrients.first,
                            size: 20,
                          ),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: HealthTextWidget(
                            text ? copy('Text', 'Texto') : copy('Voice', 'Voz'),
                            color: text ? palette.surface : palette.ink,
                            size: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        Semantics(
          label: copy('Meal description', 'Descrição da refeição'),
          child: TextField(
            key: const ValueKey('health/description'),
            controller: description,
            focusNode: focus,
            autofocus: widget.focusOnOpen,
            minLines: 3,
            maxLines: 4,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            style: TextStyle(
              color: palette.ink,
              fontFamily: 'Inter',
              fontSize: 16,
            ),
            decoration: InputDecoration(
              hintText: copy(
                'Describe the food and quantity',
                'Descreva o alimento e a quantidade',
              ),
              hintStyle: TextStyle(color: palette.secondary),
              filled: true,
              fillColor: palette.surface,
              contentPadding: const EdgeInsets.all(16),
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(15),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide(color: palette.action, width: 2),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        HealthTextWidget(
          copy(
            'Enter the portion, calories and macronutrients on the next screen.',
            'Você preenche a porção, as calorias e os macronutrientes na próxima tela.',
          ),
          secondary: true,
          size: 15,
        ),
        const SizedBox(height: 16),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: description,
          builder: (context, value, child) => HealthActionWidget(
            copy('Enter details', 'Preencher dados'),
            value.text.trim().isEmpty
                ? null
                : () => finish(HealthDraft(widget.day, value.text)),
            primary: true,
            key: const ValueKey('health/description-next'),
          ),
        ),
      ],
    );
  }
}
