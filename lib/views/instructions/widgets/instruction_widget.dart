import 'package:flutter/material.dart';
import 'package:my_project/utils/resources/global/app_colors.dart';
import 'package:my_project/utils/resources/instructions/instructions_strings.dart';
import 'package:my_project/widgets/custom_text_field.dart';

import '../../../utils/responsive_utils.dart';

class InstructionWidget extends StatefulWidget {
  final String label;
  final String title;
  final Function onEdit;
  final Function(String motif) onValidate;
  final List<Widget> buttons;
  final bool isDisplayOnly;

  const InstructionWidget({
    super.key,
    required this.title,
    required this.label,
    required this.buttons,
    required this.onEdit,
    required this.onValidate,
    this.isDisplayOnly = false,
  });

  @override
  State<InstructionWidget> createState() => _InstructionWidgetState();
}

class _InstructionWidgetState extends State<InstructionWidget> {
  late final TextEditingController textEditingController;

  @override
  void initState() {
    super.initState();
    textEditingController = TextEditingController();
  }

  @override
  void dispose() {
    textEditingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(left: 8),
              child: Text(
                '⚠️ ${widget.title}',
                style: TextStyle(
                    fontSize: getResponsiveFontSize(context, 12),
                    fontWeight: FontWeight.bold),
              ),
            ),
            if (!widget.isDisplayOnly)
              IconButton(
                  onPressed: () => widget.onEdit(),
                  icon: const Icon(Icons.edit))
          ],
        ),
        Container(
            margin: const EdgeInsets.only(left: 8, bottom: 16),
            child: Text(
              '━ ${widget.label}',
              style: TextStyle(fontSize: getResponsiveFontSize(context, 11)),
            )),

        // buttons ------------------------------------------
        if (!widget.isDisplayOnly)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: widget.buttons,
            ),
          ),
        if (!widget.isDisplayOnly)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                flex: 1,
                child: Container(
                  margin: const EdgeInsets.only(left: 8, bottom: 4),
                  child: CustomTextField(
                    controller: textEditingController,
                    icon: Icons.info_outline,
                    color: Colors.grey,
                    hintText: InstructionsStrings.motif,
                    showText: false,
                  ),
                ),
              ),
              Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                      color: AppColors.greyLite,
                      borderRadius: BorderRadius.circular(8)),
                  child: IconButton(
                      onPressed: () =>
                          widget.onValidate(textEditingController.text),
                      icon: const Icon(Icons.send)))
            ],
          ),
      ],
    );
  }
}
