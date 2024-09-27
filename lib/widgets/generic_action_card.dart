import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../theme/theme_colors.dart';

class GenericActionCard extends StatefulWidget {
  final Widget child;
  final void Function()? onEdit;
  final void Function()? onDeleteConfirm;
  final double? marpadSpace;
  const GenericActionCard({
    Key? key,
    required this.child,
    this.onDeleteConfirm,
    this.onEdit,
    this.marpadSpace,
  }) : super(key: key);

  @override
  State<GenericActionCard> createState() => _GenericActionCardState();
}

class _GenericActionCardState extends State<GenericActionCard> {
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.symmetric(
          horizontal: widget.marpadSpace ?? 8,
          vertical: widget.marpadSpace ?? 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
      ),
      child: ClipPath(
        clipper: ShapeBorderClipper(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
        child: Container(
          decoration: const BoxDecoration(
            border: Border(
              right: BorderSide(color: kPrimaryColor, width: 5),
            ),
          ),
          child: Slidable(
            endActionPane: ActionPane(
              extentRatio: 0.4,
              motion: const ScrollMotion(),
              children: [
                if (widget.onEdit != null)
                  SlidableAction(
                    icon: Icons.edit,
                    foregroundColor: Colors.green,
                    onPressed: (_) => widget.onEdit!(),
                  ),
                if (widget.onDeleteConfirm != null)
                  SlidableAction(
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(5),
                      bottomRight: Radius.circular(5),
                    ),
                    icon: Icons.delete,
                    foregroundColor: Colors.red,
                    onPressed: (context) {
                      showDialog(
                        context: context,
                        builder: (context) {
                          return AlertDialog(
                            buttonPadding: EdgeInsets.zero,
                            title: const Text(
                                "Are you sure you to delete record?"),
                            actions: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: OutlinedButton(
                                        style: const ButtonStyle(
                                          backgroundColor:
                                              MaterialStatePropertyAll(
                                                  kPrimaryColor),
                                        ),
                                        onPressed: () {
                                          if (widget.onDeleteConfirm != null) {
                                            widget.onDeleteConfirm!();
                                          }
                                          Navigator.pop(context);
                                        },
                                        child: const Text(
                                          "Confirm",
                                          style: TextStyle(color: white),
                                        ),
                                      ),
                                    ),
                                  ),
                                  // const Gap(10),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: OutlinedButton(
                                          onPressed: () =>
                                              Navigator.pop(context),
                                          child: const Text("Cancel")),
                                    ),
                                  ),
                                ],
                              )
                            ],
                          );
                        },
                      );
                    },
                  ),
              ],
            ),
            direction: Axis.horizontal,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.all(widget.marpadSpace ?? 8.0),
                        child: widget.child,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
