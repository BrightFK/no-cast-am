import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../app/theme/app_theme.dart';
import '../models/request_draft.dart';
import '../models/request_theme.dart';
import '../models/request_templates.dart';
import '../widgets/request_form.dart';
import '../widgets/choices_editor.dart';
import '../widgets/live_preview.dart';
import '../widgets/background_editor.dart';
import '../../publish/request_link.dart';

class StudioPage extends StatefulWidget {
  final RequestTemplate? initialTemplate;

  const StudioPage({super.key, this.initialTemplate});

  @override
  State<StudioPage> createState() => _StudioPageState();
}

class _StudioPageState extends State<StudioPage> {
  final nameController = TextEditingController(text: 'Bright');
  final requestController = TextEditingController(
    text: 'Be honest... you go lend me your charger again abi you don tire?',
  );
  final messageController = TextEditingController(
    text:
        'Na just 20 minutes. My battery dey 4%. This na emergency, no be cruise.',
  );

  RequestTheme selectedTheme = RequestTheme.presets.first;
  List<RequestChoice> choices = [...RequestChoice.defaults];
  PreviewDevice device = PreviewDevice.phone;
  String? selectedTemplateId;

  @override
  void initState() {
    super.initState();
    final template = widget.initialTemplate;
    if (template != null) {
      final draft = template.draft;
      selectedTemplateId = template.id;
      nameController.text = draft.senderName;
      requestController.text = draft.request;
      messageController.text = draft.message;
      choices = [...draft.choices];
      selectedTheme = draft.theme;
    }
  }

  RequestDraft get currentDraft => RequestDraft(
    senderName: nameController.text,
    request: requestController.text,
    message: messageController.text,
    choices: choices,
    theme: selectedTheme,
  );

  void refreshPreview() => setState(() {});

  @override
  void dispose() {
    nameController.dispose();
    requestController.dispose();
    messageController.dispose();
    super.dispose();
  }

  void applyTemplate(RequestTemplate template) {
    final draft = template.draft;
    setState(() {
      selectedTemplateId = template.id;
      nameController.text = draft.senderName;
      requestController.text = draft.request;
      messageController.text = draft.message;
      choices = [...draft.choices];
      selectedTheme = draft.theme;
    });
  }

  Widget _card(String title, String subtitle, IconData icon, Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: purple, size: 19),
              const SizedBox(width: 9),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: muted, fontSize: 13)),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  Widget _editor() {
    return Column(
      children: [
        _card(
          '1. The Ask',
          'Set the trap... sorry, set the scene.',
          Icons.edit_note_rounded,
          RequestForm(
            nameController: nameController,
            requestController: requestController,
            messageController: messageController,
            onChanged: refreshPreview,
          ),
        ),
        const SizedBox(height: 18),
        _card(
          '2. The Choices',
          'Program the buttons and the punchline for each one.',
          Icons.account_tree_rounded,
          ChoicesEditor(
            choices: choices,
            onChanged: (list) => setState(() => choices = list),
          ),
        ),
        const SizedBox(height: 18),
        _card(
          '3. The Look',
          'Dress am up. Comedy wey fine dey land better.',
          Icons.palette_rounded,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final theme in RequestTheme.presets)
                    ChoiceChip(
                      label: Text(theme.name),
                      selected: selectedTheme.id == theme.id,
                      onSelected: (_) => setState(() => selectedTheme = theme),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'COLORS',
                style: TextStyle(
                  color: muted,
                  fontSize: 11,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: 250,
                    child: ColorField(
                      label: 'Left button',
                      value: selectedTheme.accent,
                      onChanged: (c) => setState(
                        () => selectedTheme = selectedTheme.copyWith(accent: c),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 250,
                    child: ColorField(
                      label: 'Text',
                      value: selectedTheme.text,
                      onChanged: (c) => setState(
                        () => selectedTheme = selectedTheme.copyWith(text: c),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 250,
                    child: ColorField(
                      label: 'Small text',
                      value: selectedTheme.secondaryText,
                      onChanged: (c) => setState(
                        () => selectedTheme = selectedTheme.copyWith(
                          secondaryText: c,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 250,
                    child: ColorField(
                      label: 'Right button',
                      value: selectedTheme.surface,
                      onChanged: (c) => setState(
                        () =>
                            selectedTheme = selectedTheme.copyWith(surface: c),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'BACKGROUND',
                style: TextStyle(
                  color: muted,
                  fontSize: 11,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              BackgroundEditor(
                theme: selectedTheme,
                hasUploadedImage: false,
                imageUrlController: TextEditingController(),
                onPickImage: () {},
                onApplyImageUrl: () {},
                onRemoveImage: () {},
                onChanged: (theme) => setState(() => selectedTheme = theme),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _devicePicker() {
    return Row(
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'PREVIEW',
              style: TextStyle(
                color: muted,
                fontSize: 11,
                letterSpacing: 1.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Tap the choices to test them',
              style: TextStyle(color: muted, fontSize: 11),
            ),
          ],
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: panel,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<PreviewDevice>(
              value: device,
              dropdownColor: panel,
              icon: const Icon(Icons.expand_more_rounded, color: muted),
              items: [
                for (final d in PreviewDevice.values)
                  DropdownMenuItem(
                    value: d,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(d.icon, size: 17, color: purple),
                        const SizedBox(width: 8),
                        Text(
                          '${d.label}  ${d.sizeLabel}',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
              ],
              onChanged: (d) {
                if (d != null) setState(() => device = d);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _publishButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () async {
          if (requestController.text.trim().isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Please enter your request first.')),
            );
            return;
          }

          final link = await buildShortRequestLink(currentDraft);
          if (!mounted) return;

          showDialog<void>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              backgroundColor: panel,
              title: const Text('Your trap is ready'),
              content: SizedBox(
                width: 520,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Copy this link and send it to them. When they open it, '
                        'they will go straight to the dodging button.',
                        style: TextStyle(color: muted, height: 1.45),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: panel2,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: borderColor),
                        ),
                        child: SelectableText(
                          link,
                          style: const TextStyle(fontSize: 13, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Close'),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: link));
                    if (!dialogContext.mounted) return;
                    Navigator.pop(dialogContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Link copied. Cast am!')),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Copy link'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purple,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          );
        },
        icon: const Icon(Icons.rocket_launch_rounded),
        label: const Text('Cast am! Publish'),
        style: ElevatedButton.styleFrom(
          backgroundColor: purple,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.all(19),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        title: const Row(
          children: [
            Icon(Icons.bolt_rounded, color: purple),
            SizedBox(width: 7),
            Text('NoCastAm', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(width: 12),
            Text(
              '/ Request Studio',
              style: TextStyle(color: muted, fontSize: 13),
            ),
          ],
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth > 980;

          if (wide) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 6,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.only(bottom: 24),
                          child: _editor(),
                        ),
                      ),
                      const SizedBox(width: 24),
                      SizedBox(
                        width: 420,
                        child: Column(
                          children: [
                            _devicePicker(),
                            const SizedBox(height: 12),
                            Expanded(
                              child: LivePreview(
                                draft: currentDraft,
                                backgroundImageBytes: null,
                                device: device,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _publishButton(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: _devicePicker(),
              ),
              SizedBox(
                height: 330,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: LivePreview(
                    draft: currentDraft,
                    backgroundImageBytes: null,
                    device: device,
                  ),
                ),
              ),
              const Divider(height: 1, color: borderColor),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: _editor(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                child: _publishButton(),
              ),
            ],
          );
        },
      ),
    );
  }
}
