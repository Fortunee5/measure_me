import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:measure_me/core/theme/app_theme.dart';
import 'package:measure_me/features/gigs/data/gig_repository.dart';
import 'package:measure_me/features/home/presentation/home_screen.dart';
import 'package:measure_me/features/interactions/presentation/my_gigs_screen.dart';

class GigFormDialog extends ConsumerStatefulWidget {
  final MeasurementModel? gigToEdit;

  const GigFormDialog({super.key, this.gigToEdit});

  @override
  ConsumerState<GigFormDialog> createState() => _GigFormDialogState();
}

class _GigFormDialogState extends ConsumerState<GigFormDialog> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _addrCtrl = TextEditingController();
  final _landCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.gigToEdit != null) {
      _titleCtrl.text = widget.gigToEdit!.title;
      _descCtrl.text = widget.gigToEdit!.description;
      _addrCtrl.text = widget.gigToEdit!.address;
      _landCtrl.text = widget.gigToEdit!.landmark ?? '';
      _priceCtrl.text = widget.gigToEdit!.budget.toString();
    }
  }

  void _submit(bool isLive) async {
    if (_titleCtrl.text.isEmpty || _priceCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Title and Price are required")));
      return;
    }

    setState(() => _isLoading = true);
    final double price = double.tryParse(_priceCtrl.text) ?? 0.0;

    try {
      if (widget.gigToEdit == null) {
        // Create
        await ref.read(gigRepositoryProvider).createMeasurement(
          title: _titleCtrl.text,
          description: _descCtrl.text,
          budget: price,
          address: _addrCtrl.text,
          landmark: _landCtrl.text,
          isLive: isLive, // True = 1 (Live), False = 2 (Archive)
        );
      } else {
        // Update
        await ref.read(gigRepositoryProvider).updateMeasurement(
          id: widget.gigToEdit!.id,
          title: _titleCtrl.text,
          description: _descCtrl.text,
          budget: price,
          address: _addrCtrl.text,
          statusInt: isLive ? 1 : 2,
        );
      }

      // Force Refresh
      ref.invalidate(gigsProvider);
      ref.invalidate(myPostedGigsProvider);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(isLive ? "Gig Posted Live!" : "Gig Archived"),
          backgroundColor: AppTheme.secondaryGreen,
        ));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color darkTeal = Color(0xFF00695C);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Theme.of(context).cardColor,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
               Icon(widget.gigToEdit != null ? Icons.edit : Icons.add_circle, size: 50, color: darkTeal),
               const SizedBox(height: 10),
               Text(widget.gigToEdit != null ? 'Edit Gig' : 'Post New Gig', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: darkTeal)),
               const SizedBox(height: 20),
               
               TextField(controller: _titleCtrl, decoration: InputDecoration(labelText: 'Title', prefixIcon: const Icon(Icons.title, color: darkTeal), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)))),
               const SizedBox(height: 15),
               TextField(controller: _descCtrl, maxLines: 3, decoration: InputDecoration(labelText: 'Description', prefixIcon: const Icon(Icons.description, color: darkTeal), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)))),
               const SizedBox(height: 15),
               TextField(controller: _addrCtrl, decoration: InputDecoration(labelText: 'Location', prefixIcon: const Icon(Icons.location_on, color: Colors.red), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)))),
               const SizedBox(height: 15),
               TextField(controller: _landCtrl, decoration: InputDecoration(labelText: 'Landmark', prefixIcon: const Icon(Icons.flag, color: Colors.orange), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)))),
               const SizedBox(height: 15),
               TextField(controller: _priceCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Price', prefixIcon: const Icon(Icons.money, color: Colors.green), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)))),
               
               const SizedBox(height: 20),
               
               if (_isLoading) 
                 const CircularProgressIndicator()
               else
                 Row(
                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                   children: [
                     TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
                     // Archive Button (isLive = false)
                     OutlinedButton(
                       onPressed: () => _submit(false), 
                       child: const Text("Archive"),
                     ),
                     // Live Button (isLive = true)
                     ElevatedButton(
                       onPressed: () => _submit(true),
                       style: ElevatedButton.styleFrom(backgroundColor: AppTheme.secondaryGreen, foregroundColor: Colors.black),
                       child: const Text("Post Live"),
                     ),
                   ],
                 )
            ],
          ),
        ),
      ),
    );
  }
}