import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/search_filter_bar.dart';
import '../../viewmodels/report_viewmodel.dart';
import '../map/cics_map_view.dart';

// Found item report submission form, with fields for item name, category, date found, last seen location, and status.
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
    final chosen = await showLocationMapPickerSheet(
      context,
      selectedLocation: widget.viewModel.selectedLocation,
      firestoreRooms: widget.viewModel.locations,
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

