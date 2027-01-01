import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'beside.dart';
import 'button.dart';
import 'editing.dart';
import 'icons.dart';
import 'message.dart';
import 'scope.dart';
import 'tokens.dart';

export 'package:flutter/services.dart'
    show TextCapitalization, TextInputAction, TextInputFormatter, TextInputType;

/// When an [LField] first says that something is wrong.
enum LValidate {
  /// After the form is submitted, the default.
  ///
  /// In two studies with 77 and 90 people, messages that appeared while
  /// filling in gave the worst results (Bargas-Avila et al. 2007,
  /// https://doi.org/10.1016/j.intcom.2007.01.003).
  submit,

  /// Right after leaving the field. A test with 22 people supports this one
  /// (Wroblewski 2009, "Inline Validation in Web Forms").
  blur,
}

/// A text field that stays quiet while it is filled in and helps while it is
/// fixed.
///
/// The label sits above the field and stays visible. After an error shows, the
/// message follows the typing until the field is right.
///
/// It is a [FormField], so it works inside an [LForm] or a plain [Form].
class LField extends FormField<String> {
  /// Creates a field.
  LField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.focusNode,
    String initialValue = '',
    String? Function(String value)? validate,
    LValidate validateOn = LValidate.submit,
    super.onSaved,
    super.enabled,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.before,
    this.after,
    this.secret = false,
    this.lines = 1,
    this.readOnly = false,
    this.autofocus = false,
  }) : assert(!secret || lines == 1, 'A secret field has one line.'),
       super(
         initialValue: controller?.text ?? initialValue,
         validator: validate == null ? null : (value) => validate(value ?? ''),
         autovalidateMode: validateOn == LValidate.submit
             ? AutovalidateMode.onUserInteractionIfError
             : AutovalidateMode.onUnfocus,
         builder: (state) => (state as _LFieldState)._build(),
       );

  /// Names what goes in the field.
  final String label;

  /// The expected format, shown before people type: "At least 10 digits".
  final String? hint;

  /// Holds the text. The field makes its own when this is null.
  final TextEditingController? controller;

  /// Controls focus. The field makes its own when this is null.
  final FocusNode? focusNode;

  /// Called with every change.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard's action key is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Which keyboard appears.
  final TextInputType? keyboardType;

  /// The action key of the keyboard.
  final TextInputAction? textInputAction;

  /// What the keyboard writes in capitals.
  final TextCapitalization textCapitalization;

  /// What the system may fill in, such as [AutofillHints.email].
  final Iterable<String>? autofillHints;

  /// Changes text as it is typed.
  final List<TextInputFormatter>? inputFormatters;

  /// A fixed text at the start, such as a currency sign.
  final String? before;

  /// A fixed text at the end, such as a unit.
  final String? after;

  /// Hides the text, with a button to show it.
  final bool secret;

  /// How many lines are visible. Above 1, it grows with the text.
  final int lines;

  /// Whether the text can be read and copied but not changed.
  final bool readOnly;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  @override
  FormFieldState<String> createState() => _LFieldState();
}

class _LFieldState extends FormFieldState<String>
    implements TextSelectionGestureDetectorBuilderDelegate {
  late final _gestures = TextSelectionGestureDetectorBuilder(delegate: this);
  TextEditingController? _ownController;
  FocusNode? _ownFocus;
  bool _handles = false, _shown = false, _wasWrong = false;

  @override
  final GlobalKey<EditableTextState> editableTextKey = GlobalKey();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => widget.enabled;

  @override
  LField get widget => super.widget as LField;

  TextEditingController get _text => widget.controller ?? _ownController!;
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _ownController = TextEditingController(text: widget.initialValue);
    }
    _text.addListener(_copyText);
    _focus.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(LField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      final before = old.controller ?? _ownController!;
      before.removeListener(_copyText);
      if (widget.controller == null) {
        _ownController = TextEditingController.fromValue(before.value);
      } else {
        _ownController?.dispose();
        _ownController = null;
        setValue(widget.controller!.text);
      }
      _text.addListener(_copyText);
    }
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocus)?.removeListener(_rebuild);
      _focus.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    _text.removeListener(_copyText);
    _focus.removeListener(_rebuild);
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  void _rebuild() => setState(() {});

  /// Focuses the field and brings up the keyboard.
  void _open() => editableTextKey.currentState?.requestKeyboard();

  /// Keeps the form's value equal to the text, however the text changed.
  void _copyText() {
    if (_text.text != value) didChange(_text.text);
  }

  @override
  void didChange(String? value) {
    super.didChange(value);
    if (_text.text != value) {
      _text.value = TextEditingValue(
        text: value ?? '',
        selection: TextSelection.collapsed(offset: (value ?? '').length),
      );
    }
  }

  @override
  void reset() {
    _wasWrong = false;
    _text.text = widget.initialValue ?? '';
    super.reset();
  }

  void _selected(TextSelection selection, SelectionChangedCause? cause) {
    final show =
        _gestures.shouldShowSelectionToolbar &&
        cause != SelectionChangedCause.keyboard &&
        (cause == SelectionChangedCause.longPress ||
            cause == SelectionChangedCause.stylusHandwriting ||
            _text.text.isNotEmpty);
    if (show != _handles) setState(() => _handles = show);
  }

  Widget _build() {
    final theme = Luwes.of(context);
    final colors = theme.colors;
    final strings = Luwes.stringsOf(context);
    final error = errorText;
    if (error != null) _wasWrong = true;
    final fixed = error == null && _wasWrong;
    final corners = BorderRadius.circular(LRadius.regular);
    final style = theme.type.reading.copyWith(
      color: widget.enabled ? colors.ink : colors.inkMuted,
      fontWeight: FontWeight.w500,
      height: 26 / 18,
    );
    final many = widget.lines > 1;

    Widget? unit(String? text) => text == null
        ? null
        : ExcludeSemantics(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style.copyWith(color: colors.inkMuted),
            ),
          );

    final editable = EditableText(
      key: editableTextKey,
      controller: _text,
      focusNode: _focus,
      style: style,
      cursorColor: colors.focus,
      backgroundCursorColor: colors.line,
      cursorRadius: const Radius.circular(2),
      selectionColor: colors.focus.withValues(alpha: 0.28),
      selectionControls: LSelectionHandles(colors.focus),
      showSelectionHandles: _handles && _focus.hasFocus,
      onSelectionChanged: _selected,
      contextMenuBuilder: buildTextMenu,
      magnifierConfiguration: fieldMagnifier,
      rendererIgnoresPointer: true,
      obscureText: widget.secret && !_shown,
      autocorrect: !widget.secret,
      enableSuggestions: !widget.secret,
      minLines: many ? widget.lines : 1,
      maxLines: many ? null : 1,
      readOnly: widget.readOnly || !widget.enabled,
      autofocus: widget.autofocus,
      keyboardType:
          widget.keyboardType ??
          (many ? TextInputType.multiline : TextInputType.text),
      textInputAction:
          widget.textInputAction ?? (many ? TextInputAction.newline : null),
      textCapitalization: widget.textCapitalization,
      autofillHints: widget.enabled ? widget.autofillHints : null,
      inputFormatters: widget.inputFormatters,
      keyboardAppearance: colors.surface.computeLuminance() < 0.5
          ? Brightness.dark
          : Brightness.light,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      scrollPadding: const EdgeInsets.all(LSpace.s6),
      mouseCursor: MouseCursor.defer,
    );

    final box = MouseRegion(
      cursor: widget.enabled
          ? SystemMouseCursors.text
          : SystemMouseCursors.forbidden,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: widget.enabled ? colors.surfaceRaised : colors.surfaceSunken,
          borderRadius: corners,
          border: Border.all(
            width: _focus.hasFocus || error != null ? 3 : 2,
            color: error != null
                ? colors.danger
                : _focus.hasFocus
                ? colors.focus
                : colors.lineStrong,
          ),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: Luwes.targetOf(context)),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  container: true,
                  label: widget.label,
                  hint: widget.hint,
                  enabled: widget.enabled,
                  onTap: widget.enabled ? _open : null,
                  validationResult: error != null
                      ? SemanticsValidationResult.invalid
                      : fixed
                      ? SemanticsValidationResult.valid
                      : SemanticsValidationResult.none,
                  child: _gestures.buildGestureDetector(
                    behavior: HitTestBehavior.translucent,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: LSpace.s4,
                        vertical: LSpace.s4,
                      ),
                      child: Beside(
                        gap: LSpace.s2,
                        top: true,
                        before: unit(widget.before),
                        after: unit(widget.after),
                        child: editable,
                      ),
                    ),
                  ),
                ),
              ),
              if (widget.secret)
                LIconButton(
                  icon: _shown ? LIcons.eyeOff : LIcons.eye,
                  label: _shown ? strings.hide : strings.show,
                  onPressed: () => setState(() => _shown = !_shown),
                ),
            ],
          ),
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        ExcludeSemantics(
          child: GestureDetector(
            onTap: widget.enabled ? _open : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.label,
                  style: theme.type.label.copyWith(color: colors.ink),
                ),
                if (widget.hint != null)
                  Text(
                    widget.hint!,
                    style: theme.type.caption.copyWith(color: colors.inkMuted),
                  ),
              ],
            ),
          ),
        ),
        box,
        if (error != null || fixed)
          Semantics(
            liveRegion: true,
            child: Row(
              spacing: LSpace.s2,
              children: [
                IconTheme.merge(
                  data: IconThemeData(
                    color: error != null ? colors.danger : colors.success,
                    size: 20,
                  ),
                  child: (error != null ? LTone.danger : LTone.success).icon,
                ),
                Expanded(
                  child: Text(
                    error ?? strings.looksRight,
                    style: theme.type.caption.copyWith(
                      color: error != null ? colors.danger : colors.success,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Fields that are sent together.
///
/// On submit every field is checked. If something is wrong, nothing is sent,
/// and focus moves to the first wrong field, so people start fixing at once.
///
/// ```dart
/// LForm(
///   onSubmit: () => clients.save(name.text),
///   builder: (context, submit) => LScreen(
///     title: 'New client',
///     primary: LButton(label: 'Save client', onPressed: submit),
///     body: SingleChildScrollView(child: Column(children: fields)),
///   ),
/// )
/// ```
///
/// Put the fields in a [Column], not in a lazy list: a field that was scrolled
/// out of a lazy list no longer exists and is not checked.
class LForm extends StatefulWidget {
  /// Creates a form.
  const LForm({super.key, required this.onSubmit, required this.builder});

  /// Called when every field is right. An [LButton] shows the progress of the
  /// future it returns.
  final FutureOr<void> Function() onSubmit;

  /// Builds the fields and whatever calls `submit`.
  final Widget Function(BuildContext context, FutureOr<void> Function() submit)
  builder;

  @override
  State<LForm> createState() => _LFormState();
}

class _LFormState extends State<LForm> {
  final GlobalKey<FormState> _form = GlobalKey();

  FutureOr<void> _submit() {
    final form = _form.currentState!;
    final wrong = form.validateGranularly();
    if (wrong.isEmpty) {
      form.save();
      return widget.onSubmit();
    }
    final first = wrong.reduce((a, b) {
      final x = _place(a), y = _place(b);
      return x.dy < y.dy || (x.dy == y.dy && x.dx <= y.dx) ? a : b;
    });
    if (first is _LFieldState) first._open();
    Scrollable.ensureVisible(
      first.context,
      alignment: 0.2,
      duration: LTiming.enter,
    );
    if (Luwes.of(context).haptics) HapticFeedback.errorNotification();
  }

  static Offset _place(FormFieldState<Object?> field) {
    final box = field.context.findRenderObject()! as RenderBox;
    return box.localToGlobal(Offset.zero);
  }

  @override
  Widget build(BuildContext context) {
    return AutofillGroup(
      child: Form(
        key: _form,
        child: Builder(builder: (context) => widget.builder(context, _submit)),
      ),
    );
  }
}
