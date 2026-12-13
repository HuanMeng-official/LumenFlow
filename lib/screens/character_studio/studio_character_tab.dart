import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../models/character_studio_draft.dart';
import '../../utils/token_estimator.dart';
import '../../widgets/settings/settings_section.dart';

/// 角色卡编辑页签：支持「结构化表单」与「原始 XML/TXT」双向切换编辑。
class StudioCharacterTab extends StatefulWidget {
  const StudioCharacterTab({
    super.key,
    required this.fields,
    required this.rawMode,
    required this.rawContent,
    required this.onFieldsChanged,
    required this.onRawModeChanged,
    required this.onRawContentChanged,
  });

  final CharacterStudioFields fields;
  final bool rawMode;
  final String rawContent;
  final ValueChanged<CharacterStudioFields> onFieldsChanged;
  final ValueChanged<bool> onRawModeChanged;
  final ValueChanged<String> onRawContentChanged;

  @override
  State<StudioCharacterTab> createState() => _StudioCharacterTabState();
}

class _StudioCharacterTabState extends State<StudioCharacterTab> {
  late final TextEditingController _roleNameCtrl = TextEditingController(
    text: widget.fields.roleName,
  );
  late final TextEditingController _roleNameEnCtrl = TextEditingController(
    text: widget.fields.roleNameEn,
  );
  late final TextEditingController _identityCtrl = TextEditingController(
    text: widget.fields.identity,
  );
  late final TextEditingController _philosophyCtrl = TextEditingController(
    text: widget.fields.philosophy,
  );
  late final TextEditingController _appearanceCtrl = TextEditingController(
    text: widget.fields.appearance,
  );
  late final TextEditingController _personalityCtrl = TextEditingController(
    text: widget.fields.personality,
  );
  late final TextEditingController _addressingCtrl = TextEditingController(
    text: widget.fields.addressing,
  );
  late final TextEditingController _linguisticCtrl = TextEditingController(
    text: widget.fields.linguistic,
  );
  late final TextEditingController _behaviorCtrl = TextEditingController(
    text: widget.fields.behavior,
  );
  late final TextEditingController _interactionCtrl = TextEditingController(
    text: widget.fields.interaction,
  );
  late final TextEditingController _internalMonologueCtrl =
      TextEditingController(text: widget.fields.internalMonologue);
  late final TextEditingController _emotionalDepthCtrl = TextEditingController(
    text: widget.fields.emotionalDepth,
  );
  late final TextEditingController _knowledgeFilterCtrl = TextEditingController(
    text: widget.fields.knowledgeFilter,
  );
  late final TextEditingController _negativeConstraintsCtrl =
      TextEditingController(text: widget.fields.negativeConstraints);
  late final TextEditingController _exampleCtrl = TextEditingController(
    text: widget.fields.example,
  );
  late final TextEditingController _rawCtrl = TextEditingController(
    text: widget.rawContent,
  );

  bool _advancedExpanded = false;
  bool _suppressSync = false;
  CharacterStudioFields? _lastEmittedFields;
  Timer? _tokenDebounce;
  late final ValueNotifier<int> _tokenCountNotifier = ValueNotifier<int>(
    _computeTokensNow(),
  );

  int _computeTokensNow() {
    final text = widget.rawMode
        ? _rawCtrl.text
        : _collectCurrentFields().buildXmlString();
    return TokenEstimator.estimate(text);
  }

  void _scheduleTokenRecompute() {
    _tokenDebounce?.cancel();
    _tokenDebounce = Timer(const Duration(milliseconds: 150), () {
      if (!mounted) return;
      _tokenCountNotifier.value = _computeTokensNow();
    });
  }

  CharacterStudioFields _collectCurrentFields() => CharacterStudioFields(
        roleName: _roleNameCtrl.text,
        roleNameEn: _roleNameEnCtrl.text,
        identity: _identityCtrl.text,
        philosophy: _philosophyCtrl.text,
        appearance: _appearanceCtrl.text,
        personality: _personalityCtrl.text,
        addressing: _addressingCtrl.text,
        linguistic: _linguisticCtrl.text,
        behavior: _behaviorCtrl.text,
        interaction: _interactionCtrl.text,
        internalMonologue: _internalMonologueCtrl.text,
        emotionalDepth: _emotionalDepthCtrl.text,
        knowledgeFilter: _knowledgeFilterCtrl.text,
        negativeConstraints: _negativeConstraintsCtrl.text,
        example: _exampleCtrl.text,
      );

  @override
  void didUpdateWidget(covariant StudioCharacterTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    var needsTokenRefresh = oldWidget.rawMode != widget.rawMode;
    if (oldWidget.fields != widget.fields &&
        !identical(widget.fields, _lastEmittedFields)) {
      _syncFieldControllers(widget.fields);
      needsTokenRefresh = true;
    }
    if (oldWidget.rawContent != widget.rawContent &&
        _rawCtrl.text != widget.rawContent) {
      _suppressSync = true;
      _rawCtrl.text = widget.rawContent;
      _suppressSync = false;
      needsTokenRefresh = true;
    }
    if (needsTokenRefresh) {
      _tokenDebounce?.cancel();
      _tokenCountNotifier.value = _computeTokensNow();
    }
  }

  void _syncFieldControllers(CharacterStudioFields f) {
    _suppressSync = true;
    void setIfDiff(TextEditingController ctrl, String value) {
      if (ctrl.text != value) ctrl.text = value;
    }

    setIfDiff(_roleNameCtrl, f.roleName);
    setIfDiff(_roleNameEnCtrl, f.roleNameEn);
    setIfDiff(_identityCtrl, f.identity);
    setIfDiff(_philosophyCtrl, f.philosophy);
    setIfDiff(_appearanceCtrl, f.appearance);
    setIfDiff(_personalityCtrl, f.personality);
    setIfDiff(_addressingCtrl, f.addressing);
    setIfDiff(_linguisticCtrl, f.linguistic);
    setIfDiff(_behaviorCtrl, f.behavior);
    setIfDiff(_interactionCtrl, f.interaction);
    setIfDiff(_internalMonologueCtrl, f.internalMonologue);
    setIfDiff(_emotionalDepthCtrl, f.emotionalDepth);
    setIfDiff(_knowledgeFilterCtrl, f.knowledgeFilter);
    setIfDiff(_negativeConstraintsCtrl, f.negativeConstraints);
    setIfDiff(_exampleCtrl, f.example);
    _suppressSync = false;
  }

  void _emitFields() {
    if (_suppressSync) return;
    final next = _collectCurrentFields();
    _lastEmittedFields = next;
    widget.onFieldsChanged(next);
    _scheduleTokenRecompute();
  }

  @override
  void dispose() {
    _tokenDebounce?.cancel();
    _tokenCountNotifier.dispose();
    for (final c in [
      _roleNameCtrl,
      _roleNameEnCtrl,
      _identityCtrl,
      _philosophyCtrl,
      _appearanceCtrl,
      _personalityCtrl,
      _addressingCtrl,
      _linguisticCtrl,
      _behaviorCtrl,
      _interactionCtrl,
      _internalMonologueCtrl,
      _emotionalDepthCtrl,
      _knowledgeFilterCtrl,
      _negativeConstraintsCtrl,
      _exampleCtrl,
      _rawCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _labeledField(
    BuildContext context, {
    required String label,
    required TextEditingController controller,
    required String placeholder,
    int maxLines = 1,
    int minLines = 1,
    bool monospace = false,
    ValueChanged<String>? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: SwiftTypography.footnote(
              context,
              color: SwiftColors.labelSecondary(context),
            ).copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 6),
          SwiftTextField(
            controller: controller,
            placeholder: placeholder,
            minLines: minLines,
            maxLines: maxLines,
            radius: 12,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            style: SwiftTypography.body(context).copyWith(
              fontSize: monospace ? 13 : 14.5,
              fontFamily: monospace ? 'monospace' : null,
            ),
            placeholderStyle: SwiftTypography.body(
              context,
              color: SwiftColors.labelTertiary(context),
            ).copyWith(fontSize: 14),
            onChanged: onChanged ?? (_) => _emitFields(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ListView(
      padding: const EdgeInsets.only(top: 10, bottom: 28),
      children: [
        SettingsSection(
          title: l10n.studioEditModeSection,
          footer: l10n.studioEditModeFooter,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: SwiftSegmentedControl<bool>(
                      items: [
                        SwiftSegmentItem(
                          value: false,
                          label: l10n.studioModeStructured,
                        ),
                        SwiftSegmentItem(value: true, label: l10n.studioModeRaw),
                      ],
                      selected: widget.rawMode,
                      onChanged: widget.onRawModeChanged,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: SwiftColors.accentFill(context),
                      borderRadius: BorderRadius.circular(SwiftRadius.pill),
                    ),
                    child: ValueListenableBuilder<int>(
                      valueListenable: _tokenCountNotifier,
                      builder: (context, tokens, _) => Text(
                        '~$tokens tokens',
                        style: SwiftTypography.caption(
                          context,
                          color: SwiftColors.accent(context),
                          tabularFigures: true,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (widget.rawMode)
          SettingsSection(
            title: l10n.studioRawSourceSection,
            children: [
              _labeledField(
                context,
                label: l10n.studioRawSourceLabel,
                controller: _rawCtrl,
                placeholder: '<system_instruction>...</system_instruction>',
                minLines: 14,
                maxLines: 28,
                monospace: true,
                onChanged: (value) {
                  if (!_suppressSync) {
                    widget.onRawContentChanged(value);
                    _scheduleTokenRecompute();
                  }
                },
              ),
            ],
          )
        else ...[
          SettingsSection(
            title: l10n.studioMetaCoreSection,
            children: [
              _labeledField(
                context,
                label: l10n.studioRoleNameLabel,
                controller: _roleNameCtrl,
                placeholder: l10n.studioRoleNamePlaceholder,
              ),
              _labeledField(
                context,
                label: l10n.studioRoleNameEnLabel,
                controller: _roleNameEnCtrl,
                placeholder: l10n.studioRoleNameEnPlaceholder,
              ),
              _labeledField(
                context,
                label: l10n.studioIdentityLabel,
                controller: _identityCtrl,
                placeholder: l10n.studioIdentityPlaceholder,
                minLines: 2,
                maxLines: 5,
              ),
              _labeledField(
                context,
                label: l10n.studioPhilosophyLabel,
                controller: _philosophyCtrl,
                placeholder: l10n.studioPhilosophyPlaceholder,
                minLines: 2,
                maxLines: 5,
              ),
            ],
          ),
          SettingsSection(
            title: l10n.studioAppearancePersonalitySection,
            children: [
              _labeledField(
                context,
                label: l10n.studioAppearanceLabel,
                controller: _appearanceCtrl,
                placeholder: l10n.studioAppearancePlaceholder,
                minLines: 3,
                maxLines: 8,
              ),
              _labeledField(
                context,
                label: l10n.studioPersonalityLabel,
                controller: _personalityCtrl,
                placeholder: l10n.studioPersonalityPlaceholder,
                minLines: 3,
                maxLines: 8,
              ),
            ],
          ),
          SettingsSection(
            title: l10n.studioSpeechInteractionSection,
            children: [
              _labeledField(
                context,
                label: l10n.studioAddressingLabel,
                controller: _addressingCtrl,
                placeholder: l10n.studioAddressingPlaceholder,
                minLines: 2,
                maxLines: 6,
              ),
              _labeledField(
                context,
                label: l10n.studioLinguisticLabel,
                controller: _linguisticCtrl,
                placeholder: l10n.studioLinguisticPlaceholder,
                minLines: 3,
                maxLines: 8,
              ),
              _labeledField(
                context,
                label: l10n.studioBehaviorLabel,
                controller: _behaviorCtrl,
                placeholder: l10n.studioBehaviorPlaceholder,
                minLines: 3,
                maxLines: 8,
              ),
              _labeledField(
                context,
                label: l10n.studioInteractionLabel,
                controller: _interactionCtrl,
                placeholder: l10n.studioInteractionPlaceholder,
                minLines: 3,
                maxLines: 8,
              ),
            ],
          ),
          SettingsSection(
            title: l10n.studioAdvancedSection,
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: SwiftDisclosureGroup(
                  isExpanded: _advancedExpanded,
                  onChanged: (v) => setState(() => _advancedExpanded = v),
                  header: Text(
                    _advancedExpanded
                        ? l10n.studioAdvancedCollapse
                        : l10n.studioAdvancedExpand,
                    style: SwiftTypography.subheadline(
                      context,
                      color: SwiftColors.accent(context),
                      weight: FontWeight.w500,
                    ),
                  ),
                  content: Column(
                    children: [
                      _labeledField(
                        context,
                        label: l10n.studioInternalMonologueLabel,
                        controller: _internalMonologueCtrl,
                        placeholder: l10n.studioInternalMonologuePlaceholder,
                        minLines: 2,
                        maxLines: 6,
                      ),
                      _labeledField(
                        context,
                        label: l10n.studioEmotionalDepthLabel,
                        controller: _emotionalDepthCtrl,
                        placeholder: l10n.studioEmotionalDepthPlaceholder,
                        minLines: 2,
                        maxLines: 6,
                      ),
                      _labeledField(
                        context,
                        label: l10n.studioKnowledgeFilterLabel,
                        controller: _knowledgeFilterCtrl,
                        placeholder: l10n.studioKnowledgeFilterPlaceholder,
                        minLines: 2,
                        maxLines: 6,
                      ),
                      _labeledField(
                        context,
                        label: l10n.studioNegativeConstraintsLabel,
                        controller: _negativeConstraintsCtrl,
                        placeholder: l10n.studioNegativeConstraintsPlaceholder,
                        minLines: 2,
                        maxLines: 6,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SettingsSection(
            title: l10n.studioExampleSection,
            children: [
              _labeledField(
                context,
                label: l10n.studioExampleLabel,
                controller: _exampleCtrl,
                placeholder: l10n.studioExamplePlaceholder,
                minLines: 4,
                maxLines: 12,
              ),
            ],
          ),
        ],
      ],
    );
  }
}
