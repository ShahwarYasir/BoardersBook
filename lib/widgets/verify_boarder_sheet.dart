import 'package:flutter/material.dart';
import '../data/review_store.dart';
import '../models/hostel.dart';
import '../services/boarder_service.dart';
import '../theme/app_colors.dart';
import 'auth_widgets.dart';

/// Bottom sheet where a user enters their hostel's code.
/// Pass [hostel] to lock the hostel, or leave it null to let them pick one.
/// Returns true when verification succeeded.
Future<bool> showVerifyBoarderSheet(
  BuildContext context, {
  Hostel? hostel,
}) async {
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _VerifySheet(hostel: hostel),
  );
  return ok == true;
}

class _VerifySheet extends StatefulWidget {
  final Hostel? hostel;
  const _VerifySheet({this.hostel});

  @override
  State<_VerifySheet> createState() => _VerifySheetState();
}

class _VerifySheetState extends State<_VerifySheet> {
  final _codeC = TextEditingController();
  String? _hostelId;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _hostelId = widget.hostel?.id;
  }

  @override
  void dispose() {
    _codeC.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_hostelId == null) {
      setState(() => _error = 'Please choose your hostel.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await BoarderService.instance.verify(_hostelId!, _codeC.text);
    if (!mounted) return;
    if (err == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _busy = false;
        _error = err;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hostels = ReviewStore.instance.hostels;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        16,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Verify as a boarder',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Ask your hostel warden for the hostel code. It confirms you live '
            'there, so your reviews get a verified badge and you can add photos.',
            style: TextStyle(fontSize: 13.5, height: 1.45, color: AppColors.textSub),
          ),
          const SizedBox(height: 18),
          if (widget.hostel != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.beige,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Text(
                widget.hostel!.name,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: AppColors.beige,
                borderRadius: BorderRadius.circular(28),
              ),
              child: DropdownButton<String>(
                value: _hostelId,
                isExpanded: true,
                underline: const SizedBox.shrink(),
                hint: const Text('Choose your hostel'),
                borderRadius: BorderRadius.circular(16),
                items: [
                  for (final h in hostels)
                    DropdownMenuItem(
                      value: h.id,
                      child: Text(h.name, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (v) => setState(() => _hostelId = v),
              ),
            ),
          const SizedBox(height: 12),
          AuthField(
            controller: _codeC,
            hint: 'Hostel code',
            icon: Icons.vpn_key_outlined,
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(
              _error!,
              style: const TextStyle(fontSize: 13, color: AppColors.error),
            ),
          ],
          const SizedBox(height: 18),
          AuthButton(label: 'Verify', loading: _busy, onPressed: _submit),
        ],
      ),
    );
  }
}
