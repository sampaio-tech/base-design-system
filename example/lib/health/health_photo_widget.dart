part of 'health_flow_widget.dart';

final class HealthCameraWidget extends StatelessWidget {
  const HealthCameraWidget({
    super.key,
    required this.photograph,
    required this.vivid,
    required this.onBack,
    required this.onCancel,
    required this.onText,
    required this.onExample,
  });
  final ImageProvider<Object>? photograph;
  final bool vivid;
  final VoidCallback onBack, onCancel, onText, onExample;

  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    final provider = photograph;
    return BaseScaffoldWidget(
      header: RegistrationHeaderWidget(
        title: copy('Log by photo', 'Registro por foto'),
        onBack: onBack,
        trailing: HealthPhotoCloseWidget(onCancel),
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (provider == null)
            const HealthMissingImageWidget()
          else
            Image(
              image: provider,
              fit: BoxFit.cover,
              height: 456,
              width: double.infinity,
              semanticLabel: copy(
                'Sample meal photo',
                'Foto da refeição de exemplo',
              ),
              errorBuilder: (context, error, trace) =>
                  const HealthMissingImageWidget(failed: true),
              frameBuilder: (context, child, frame, synchronous) =>
                  HealthPhotoFrameWidget(vivid: vivid, child: child),
            ),
        ],
      ),
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HealthActionWidget(
              copy('Describe in text', 'Descrever por texto'),
              onText,
              key: const ValueKey('health/describe'),
            ),
            const SizedBox(height: 12),
            HealthActionWidget(
              provider == null
                  ? copy('View sample without photo', 'Ver exemplo sem foto')
                  : copy('View sample meal', 'Ver exemplo da refeição'),
              onExample,
              primary: true,
              key: const ValueKey('health/example'),
            ),
          ],
        ),
      ),
    );
  }
}

final class HealthPhotoCloseWidget extends StatelessWidget {
  const HealthPhotoCloseWidget(this.onPressed, {super.key});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    key: const ValueKey('health/photo-close'),
    tooltip: HealthCopy.of(context).cancel,
    onPressed: onPressed,
    icon: const BaseIconWidget(BaseIconData.delete),
  );
}

final class HealthPhotoFrameWidget extends StatelessWidget {
  const HealthPhotoFrameWidget({
    super.key,
    required this.vivid,
    required this.child,
  });
  final bool vivid;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          children: [
            SizedBox(
              height: stacked(context) ? 284 : 456,
              child: ClipRect(
                child: Transform.scale(scale: 1.16, child: child),
              ),
            ),
            Positioned.fill(
              top: 90,
              bottom: 24,
              left: 22,
              right: 22,
              child: CustomPaint(painter: const _HealthFramePainter()),
            ),
            PositionedDirectional(
              start: 18,
              top: 16,
              end: 18,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xff11161b),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (vivid) ...[
                          const BaseIconWidget(
                            BaseIconData.camera,
                            size: 22,
                            color: Color(0xff77bcff),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: HealthTextWidget(
                            copy('Demo photo', 'Foto de demonstração'),
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
          child: HealthTextWidget(
            copy('Pancakes with berries', 'Panquecas com frutas'),
            size: 24,
            heavy: true,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: HealthTextWidget(
            copy(
              'This is a sample photo. The camera is disabled in this demo.',
              'Esta foto é um exemplo. A câmera está desativada nesta demonstração.',
            ),
            secondary: true,
          ),
        ),
      ],
    );
  }
}

final class _HealthFramePainter extends CustomPainter {
  const _HealthFramePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    for (final horizontal in [-1, 1]) {
      for (final vertical in [-1, 1]) {
        final x = horizontal == 1 ? 0.0 : size.width;
        final y = vertical == 1 ? 0.0 : size.height;
        path.moveTo(x + horizontal * 40, y);
        path.lineTo(x, y);
        path.lineTo(x, y + vertical * 40);
      }
    }
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 6
      ..color = const Color(0xff303236);
    canvas.drawPath(path, stroke);
    stroke
      ..strokeWidth = 4
      ..color = Colors.white;
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(_HealthFramePainter oldDelegate) => false;
}

final class HealthMissingImageWidget extends StatelessWidget {
  const HealthMissingImageWidget({super.key, this.failed = false});
  final bool failed;
  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    final palette = HealthPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            child: Container(
              alignment: Alignment.center,
              constraints: BoxConstraints(
                minHeight: stacked(context) ? 208 : 365,
              ),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 37,
                    backgroundColor: BaseThemeWidget.of(
                      context,
                    ).colors.backgroundPrimary,
                    child: BaseIconWidget(
                      failed ? BaseIconData.error : BaseIconData.image,
                      size: 36,
                      color: palette.secondary,
                    ),
                  ),
                  const SizedBox(height: 18),
                  HealthTextWidget(
                    failed
                        ? copy(
                            'Photo failed to load',
                            'Erro ao carregar a foto',
                          )
                        : copy('No photo provided', 'Foto não disponível'),
                    size: 21,
                    heavy: true,
                    center: true,
                  ),
                  const SizedBox(height: 10),
                  HealthTextWidget(
                    failed
                        ? copy(
                            'You can continue without the image.',
                            'Você pode continuar sem a imagem.',
                          )
                        : copy(
                            'No image was supplied.',
                            'Nenhuma imagem foi fornecida.',
                          ),
                    size: 15,
                    secondary: true,
                    center: true,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          HealthTextWidget(
            copy('Other ways to log', 'Outras formas de registrar'),
            size: 22,
            heavy: true,
          ),
          const SizedBox(height: 12),
          HealthTextWidget(
            copy(
              'Use the sample data or describe your meal in writing.',
              'Use os dados de exemplo ou descreva a sua refeição por escrito.',
            ),
            secondary: true,
          ),
        ],
      ),
    );
  }
}

final class HealthAnalysisWidget extends StatelessWidget {
  const HealthAnalysisWidget({
    super.key,
    required this.photograph,
    required this.vivid,
    required this.date,
    required this.meal,
    required this.onBack,
    required this.onCancel,
    required this.onContinue,
  });
  final ImageProvider<Object>? photograph;
  final bool vivid;
  final String date;
  final Meal meal;
  final VoidCallback onBack, onCancel, onContinue;

  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    final palette = HealthPalette.of(context);
    final provider = photograph;
    return BaseScaffoldWidget(
      header: RegistrationHeaderWidget(
        title: copy('Add food', 'Adicionar alimento'),
        onBack: onBack,
        trailing: HealthPhotoCloseWidget(onCancel),
      ),
      content: Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(19),
              child: SizedBox(
                height: 215,
                child: provider == null
                    ? const HealthPhotoFallbackWidget()
                    : Image(
                        image: provider,
                        fit: BoxFit.cover,
                        semanticLabel: copy(
                          'Sample meal photo',
                          'Foto da refeição de exemplo',
                        ),
                        errorBuilder: (context, error, trace) =>
                            const HealthPhotoFallbackWidget(),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            HealthTextWidget(
              copy('Sample meal', 'Refeição de exemplo'),
              size: 27,
              heavy: true,
            ),
            const SizedBox(height: 10),
            HealthTextWidget(
              copy(
                'The foods and portions are predefined. No photo was analyzed.',
                'Os itens e as porções já estavam definidos. A foto não foi analisada.',
              ),
              secondary: true,
              size: 15,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (vivid) ...[
                  BaseIconWidget(
                    BaseIconData.checklist,
                    size: 24,
                    color: palette.nutrients.first,
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: HealthTextWidget(
                    copy('Meal items', 'Itens da refeição'),
                    size: 20,
                    heavy: true,
                  ),
                ),
                HealthTextWidget(
                  '${copy.number(HealthProduct.pancakes.quantity)} g',
                  size: 17,
                  secondary: true,
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final (name, english, translation, grams, _)
                in HealthProduct.components) ...[
              if (name == 'Berries') const Divider(height: 1, indent: 60),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: vivid
                    ? RegistrationSpotWidget(name: name, vivid: true)
                    : CircleAvatar(
                        backgroundColor: palette.surface,
                        child: BaseIconWidget(
                          BaseIconData.check,
                          color: palette.ink,
                        ),
                      ),
                title: HealthTextWidget(copy(english, translation)),
                subtitle: HealthTextWidget(
                  name == 'Berries'
                      ? copy('1 serving', '1 porção')
                      : copy('2 pancakes', '2 unidades'),
                  secondary: true,
                  size: 14,
                ),
                trailing: HealthTextWidget('$grams g'),
              ),
            ],
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HealthTextWidget(
                    '$date · ${copy(meal.english, meal.portuguese)}',
                  ),
                  const SizedBox(height: 4),
                  HealthTextWidget(
                    copy(
                      'Adjust the meal and portion next.',
                      'Ajuste a refeição e a porção a seguir.',
                    ),
                    size: 14,
                    secondary: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      footer: RegistrationFooterWidget(
        label: copy('Check portion', 'Conferir porção'),
        onPressed: onContinue,
      ),
    );
  }
}
