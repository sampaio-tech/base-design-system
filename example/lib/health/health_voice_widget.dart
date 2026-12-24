part of 'health_flow_widget.dart';

final class HealthVoiceWidget extends StatefulWidget {
  const HealthVoiceWidget({super.key, required this.vivid});

  final bool vivid;

  @override
  State<HealthVoiceWidget> createState() => _HealthVoiceWidgetState();
}

final class _HealthVoiceWidgetState extends State<HealthVoiceWidget> {
  bool closing = false;

  void finish(bool write) {
    if (closing) return;
    closing = true;
    Navigator.pop(context, write);
  }

  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    final palette = HealthPalette.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
              key: const ValueKey('health/voice-close'),
              tooltip: copy.cancel,
              onPressed: () => finish(false),
              icon: const BaseIconWidget(BaseIconData.delete),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final voice in [false, true]) ...[
              if (voice) const SizedBox(width: 8),
              Expanded(
                child: Semantics(
                  selected: voice,
                  child: BasePressButtonWidget(
                    onPressed: voice ? null : () => finish(true),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      backgroundColor: palette.surface,
                      disabledBackgroundColor: palette.ink,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (widget.vivid) ...[
                          BaseIconWidget(
                            voice ? BaseIconData.microphone : BaseIconData.edit,
                            color: voice ? palette.onAction : palette.ink,
                            size: 20,
                          ),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: HealthTextWidget(
                            voice
                                ? copy('Voice', 'Voz')
                                : copy('Text', 'Texto'),
                            color: voice ? palette.onAction : palette.ink,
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
        const SizedBox(height: 24),
        Center(
          child: CircleAvatar(
            radius: 43,
            backgroundColor: palette.surface,
            child: ExcludeSemantics(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  HealthSpotWidget(
                    BaseIconData.microphone,
                    vivid: widget.vivid,
                    size: 52,
                  ),
                  Transform.rotate(
                    angle: math.pi / 4,
                    child: Container(
                      width: 60,
                      height: 9,
                      padding: const EdgeInsets.all(2),
                      color: palette.surface,
                      child: ColoredBox(color: palette.action),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        HealthTextWidget(
          copy('Microphone unavailable', 'Microfone indisponível'),
          size: 22,
          heavy: true,
          center: true,
        ),
        const SizedBox(height: 12),
        HealthTextWidget(
          copy(
            'This example does not record audio.\nEnter a name and fill in the values.',
            'Este exemplo não grava áudio.\nDigite o nome e informe os valores.',
          ),
          secondary: true,
          center: true,
        ),
        const SizedBox(height: 32),
        HealthActionWidget(
          copy('Write meal description', 'Escrever refeição'),
          () => finish(true),
          key: const ValueKey('health/voice-write'),
          primary: true,
        ),
      ],
    );
  }
}
