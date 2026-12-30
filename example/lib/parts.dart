import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:luwes/luwes.dart';

/// Every component by itself.
class PartsScreen extends StatefulWidget {
  const PartsScreen({super.key, required this.bar});

  final LBar bar;

  @override
  State<PartsScreen> createState() => _PartsScreenState();
}

class _PartsScreenState extends State<PartsScreen> {
  final Set<String> _chips = {'Unpaid'};
  double _deposit = 0.4;
  bool _copy = true;
  double? _upload;
  Timer? _timer;

  void _startUpload() {
    setState(() => _upload = 0);
    _timer = Timer.periodic(const Duration(milliseconds: 150), (timer) {
      setState(() => _upload = _upload! + 0.01);
      if (_upload! >= 1) _stopUpload();
    });
  }

  void _stopUpload() {
    _timer?.cancel();
    setState(() => _upload = null);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    Widget part(String title, List<Widget> children) => Padding(
      padding: const EdgeInsets.only(bottom: LSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: LSpace.s3,
        children: [
          Text(
            title,
            style: theme.type.heading.copyWith(color: theme.colors.ink),
          ),
          ...children,
        ],
      ),
    );
    Widget wrap(List<Widget> children) => Wrap(
      spacing: LSpace.s2,
      runSpacing: LSpace.s2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    );
    final upload = _upload;
    return LScreen(
      title: 'Parts',
      bar: widget.bar,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(LSpace.s4, 0, LSpace.s4, LSpace.s4),
        children: [
          part('Buttons', [
            wrap([
              LButton(
                label: 'Send',
                icon: LIcons.send,
                busyLabel: 'Sending',
                doneLabel: 'Sent',
                onPressed: () =>
                    Future<void>.delayed(const Duration(milliseconds: 2500)),
              ),
              LButton.quiet(label: 'Save draft', onPressed: () {}),
              LButton.danger(label: 'Delete', onPressed: () {}),
              const LButton(label: 'Not yet', onPressed: null),
              LIconButton(icon: LIcons.edit, label: 'Edit', onPressed: () {}),
            ]),
          ]),
          part('Chips and badges', [
            wrap([
              for (final name in ['Unpaid', 'Paid', 'Drafts'])
                LChip(
                  label: name,
                  selected: _chips.contains(name),
                  onChanged: (on) => setState(
                    () => on ? _chips.add(name) : _chips.remove(name),
                  ),
                ),
            ]),
            wrap(const [
              LBadge('Draft'),
              LBadge('Paid', tone: LTone.success),
              LBadge('Due tomorrow', tone: LTone.warning),
              LBadge('Overdue', tone: LTone.danger),
            ]),
          ]),
          part('Choices', [
            LSlider(
              label: 'Deposit',
              value: _deposit,
              steps: 20,
              format: (value) => '${(value * 100).round()}%',
              onChanged: (value) => setState(() => _deposit = value),
            ),
            LGroup(
              children: [
                LCheck(
                  label: 'Send me a copy',
                  value: _copy,
                  onChanged: (value) => setState(() => _copy = value),
                ),
              ],
            ),
          ]),
          part('Waiting', [
            if (upload == null)
              LButton.quiet(
                label: 'Upload 12 photos',
                icon: LIcons.upload,
                onPressed: _startUpload,
              )
            else
              LProgress(
                label: 'Uploading 12 photos',
                value: upload,
                onCancel: _stopUpload,
              ),
            const LSkeleton(label: 'Loading invoices', rows: 2),
          ]),
          part('Messages', [
            for (final (tone, title, message) in const [
              (LTone.success, 'Backup done', 'Everything is on this phone.'),
              (LTone.warning, 'No connection', 'Changes are saved here first.'),
              (LTone.danger, 'Not sent', 'Check the phone number, then retry.'),
            ])
              LNotice(tone: tone, title: title, message: message),
          ]),
          part('Icons', [
            wrap([
              for (final icon in LIcons.all.entries)
                SizedBox(
                  width: 80,
                  child: Column(
                    spacing: LSpace.s1,
                    children: [
                      icon.value,
                      Text(
                        icon.key,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.type.tab.copyWith(
                          color: theme.colors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
            ]),
          ]),
        ],
      ),
    );
  }
}
