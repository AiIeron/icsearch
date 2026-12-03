import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/search_filter_bar.dart';
import '../../viewmodels/report_viewmodel.dart';

// Found item report submission form matching the Figma prototype.
class ReportSubmissionView extends StatefulWidget {
  final ReportViewModel viewModel;
  final VoidCallback? onBackToHome;
  final VoidCallback? onSubmitted;

  const ReportSubmissionView({
    super.key,
    required this.viewModel,
    this.onBackToHome,
    this.onSubmitted,
  });

  @override
  State<ReportSubmissionView> createState() => _ReportSubmissionViewState();
}

class _ReportSubmissionViewState extends State<ReportSubmissionView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  bool _showFieldErrors = false;

  @override
  void initState() {
    super.initState();
    widget.viewModel.ensureLocationsLoaded();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.viewModel.selectedDateFound ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
    );
    if (picked != null) {
      widget.viewModel.setDateFound(picked);
    }
  }

  Future<void> _pickLocation() async {
    widget.viewModel.ensureLocationsLoaded();
    final chosen = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _LocationPickerSheet(viewModel: widget.viewModel),
    );
    if (chosen != null) {
      widget.viewModel.setLocation(chosen);
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _showFieldErrors = true);

    final nameValid = _formKey.currentState?.validate() ?? false;
    final vm = widget.viewModel;
    if (!nameValid ||
        vm.selectedCategory == null ||
        vm.selectedDateFound == null ||
        vm.selectedLocation == null ||
        vm.selectedStatusLabel == null) {
      return;
    }

    try {
      final created = await vm.submitReport(_nameController.text);
      if (!mounted) return;
      if (created) {
        _nameController.clear();
        setState(() => _showFieldErrors = false);
        await AppPrompt.showSuccess(
          context,
          title: 'Report Submitted',
          message: 'Your found item post has been published to ICSearch.',
        );
        widget.onSubmitted?.call();
      }
    } catch (e) {
      if (!mounted) return;
      await AppPrompt.showError(
        context,
        title: 'Submission Failed',
        message: 'Could not publish your report. Please try again. ($e)',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          key: const ValueKey('report_back_button'),
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: widget.onBackToHome,
        ),
        title: const Text('Report a Found Item'),
      ),
      body: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          final vm = widget.viewModel;
          final dateLabel = vm.selectedDateFound == null
              ? 'Select Date'
              : DateFormat('MMM d, y').format(vm.selectedDateFound!);

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 120),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Report it as Found',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 20,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Help us find its rightful owner.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 18),
                  const _FieldLabel('Item Name'),
                  const SizedBox(height: 8),
                  TextFormField(
                    key: const ValueKey('report_item_name_input'),
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      hintText: 'e.g. Black Wallet',
                      fillColor: Theme.of(context).scaffoldBackgroundColor,
                    ),
                    validator: (value) {
                      if ((value ?? '').trim().isEmpty) {
                        return 'Please enter the item name.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  const _FieldLabel('Category'),
                  const SizedBox(height: 8),
                  CategoryPillWrap(
                    key: const ValueKey('report_category_selector'),
                    selectedCategory: vm.selectedCategory,
                    onCategorySelected: vm.setCategory,
                    errorText: _showFieldErrors && vm.selectedCategory == null
                        ? 'Please select a category.'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  const _FieldLabel('Date Found'),
                  const SizedBox(height: 8),
                  _PickerBox(
                    key: const ValueKey('report_date_picker'),
                    label: dateLabel,
                    isPlaceholder: vm.selectedDateFound == null,
                    trailingIcon: Icons.calendar_today_outlined,
                    errorText: _showFieldErrors && vm.selectedDateFound == null
                        ? 'Please select the date found.'
                        : null,
                    onTap: _pickDate,
                  ),
                  const SizedBox(height: 16),
                  const _FieldLabel('Last Seen Location'),
                  const SizedBox(height: 8),
                  _PickerBox(
                    key: const ValueKey('report_location_picker'),
                    label: vm.selectedLocation ?? 'Select Room',
                    isPlaceholder: vm.selectedLocation == null,
                    trailingIcon: Icons.map_outlined,
                    errorText: _showFieldErrors && vm.selectedLocation == null
                        ? 'Please select the room or location.'
                        : null,
                    onTap: _pickLocation,
                  ),
                  const SizedBox(height: 16),
                  const _FieldLabel('Status'),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    key: ValueKey('report_status_${vm.selectedStatusLabel}'),
                    initialValue: vm.selectedStatusLabel,
                    decoration: InputDecoration(
                      hintText: 'Select Status',
                      fillColor: Theme.of(context).scaffoldBackgroundColor,
                    ),
                    items: kReportStatusOptions
                        .map(
                          (status) => DropdownMenuItem<String>(
                            value: status,
                            child: Text(status),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: vm.setStatusLabel,
                    validator: (value) =>
                        value == null ? 'Please select a status.' : null,
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      key: const ValueKey('report_submit_button'),
                      onPressed: vm.isSubmitting ? null : _submit,
                      child: vm.isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Submit',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
        children: [
          TextSpan(text: '$text '),
          const TextSpan(
            text: '*',
            style: TextStyle(color: AppColors.mainRed),
          ),
        ],
      ),
    );
  }
}

class _PickerBox extends StatelessWidget {
  final String label;
  final bool isPlaceholder;
  final IconData trailingIcon;
  final String? errorText;
  final VoidCallback onTap;

  const _PickerBox({
    super.key,
    required this.label,
    required this.isPlaceholder,
    required this.trailingIcon,
    this.errorText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = errorText != null
        ? Theme.of(context).colorScheme.error
        : (isDark ? AppColors.darkBorder : AppColors.borderLight);
    final textColor = Theme.of(context).colorScheme.onSurface;
    final hintColor = isDark ? AppColors.darkTextSecondary : AppColors.subText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: InputDecorator(
            decoration: InputDecoration(
              fillColor: Theme.of(context).scaffoldBackgroundColor,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: borderColor),
              ),
              suffixIcon: Icon(
                trailingIcon,
                color: textColor,
                size: 21,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                color: isPlaceholder ? hintColor : textColor,
              ),
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              errorText!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _LocationPickerSheet extends StatefulWidget {
  final ReportViewModel viewModel;

  const _LocationPickerSheet({required this.viewModel});

  @override
  State<_LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<_LocationPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.65,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
          child: ListenableBuilder(
            listenable: widget.viewModel,
            builder: (context, _) {
              final vm = widget.viewModel;
              final q = _query.trim().toLowerCase();
              final filtered = vm.locations.where((room) {
                if (q.isEmpty) return true;
                final haystack =
                    '${room.displayName} ${room.roomId} ${room.roomType} floor ${room.floorNo}'
                        .toLowerCase();
                return haystack.contains(q);
              }).toList(growable: false);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Select Room',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search room, type, or floor (e.g. 1706A, Lab)',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                    onChanged: (v) => setState(() => _query = v),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: vm.isLoadingLocations
                        ? const Center(child: CircularProgressIndicator())
                        : vm.locationsError != null
                            ? Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      vm.locationsError!,
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                    const SizedBox(height: 12),
                                    OutlinedButton(
                                      onPressed: vm.reloadLocations,
                                      child: const Text('Retry'),
                                    ),
                                  ],
                                ),
                              )
                            : filtered.isEmpty
                                ? Center(
                                    child: Text(
                                      vm.locations.isEmpty
                                          ? 'No rooms found in Firestore.'
                                          : 'No matching rooms found.',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  )
                                : ListView.separated(
                                    itemCount: filtered.length,
                                    separatorBuilder: (_, _) =>
                                        const Divider(height: 1),
                                    itemBuilder: (context, index) {
                                      final room = filtered[index];
                                      final isSelected =
                                          room.displayName == vm.selectedLocation;
                                      final subtitle = room.roomType.isEmpty
                                          ? 'Floor ${room.floorNo}'
                                          : 'Floor ${room.floorNo} • ${room.roomType}';

                                      return ListTile(
                                        dense: true,
                                        title: Text(room.displayName),
                                        subtitle: Text(subtitle),
                                        trailing: isSelected
                                            ? const Icon(
                                                Icons.check_rounded,
                                                color: AppColors.mainRed,
                                              )
                                            : null,
                                        onTap: () => Navigator.of(context)
                                            .pop(room.displayName),
                                      );
                                    },
                                  ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

