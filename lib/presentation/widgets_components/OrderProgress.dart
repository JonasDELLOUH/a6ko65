import 'package:flutter/material.dart';

enum OrderProcessStatus {
  pending,       // Default status when no other status is confirmed
  confirmed,     // For confirmation
  processing,    // Order is being processed
  enRoute,       // For when the order is on its way
  delivered,     // For delivered status
  prepared,      // When the order is prepared
  error,         // Error status
  canceled,      // Canceled order
  notDoneYet,    // For status when something is not yet done
  done,          // For status when something is completed
}

class OrderProgress extends StatelessWidget {
  const OrderProgress({
    super.key,
    required this.orderStatus,
    required this.processingStatus,
    required this.packedStatus,
    required this.shippedStatus,
    required this.deliveredStatus,
    this.isCanceled = false,
  });

  final OrderProcessStatus orderStatus,
      processingStatus,
      packedStatus,
      shippedStatus,
      deliveredStatus;
  final bool isCanceled;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ProcessDotWithLine(
            isShowLeftLine: false,
            title: "En attente",
            status: orderStatus,
            nextStatus: processingStatus,
            isActive: orderStatus == OrderProcessStatus.processing, // Show as active if pending
          ),
        ),
        Expanded(
          child: ProcessDotWithLine(
            isActive: processingStatus == OrderProcessStatus.processing,
            title: "Confirmée",
            status: processingStatus,
            nextStatus: packedStatus,
          ),
        ),
        Expanded(
          child: ProcessDotWithLine(
            title: "En route",
            status: shippedStatus,
            nextStatus: isCanceled ? OrderProcessStatus.error : deliveredStatus,
            isActive: shippedStatus == OrderProcessStatus.enRoute,
          ),
        ),
        isCanceled
            ? const Expanded(
          child: ProcessDotWithLine(
            title: "Terminer",
            status: OrderProcessStatus.canceled,
            isShowRightLine: false,
            isActive: true,
          ),
        )
            : Expanded(
          child: ProcessDotWithLine(
            title: "Livrée",
            status: deliveredStatus,
            isShowRightLine: false,
            isActive: deliveredStatus == OrderProcessStatus.delivered,
          ),
        ),
      ],
    );
  }
}


class ProcessDotWithLine extends StatelessWidget {
  const ProcessDotWithLine({
    super.key,
    this.isShowLeftLine = true,
    this.isShowRightLine = true,
    required this.status,
    required this.title,
    this.nextStatus,
    this.isActive = false,
  });

  final bool isShowLeftLine, isShowRightLine;
  final OrderProcessStatus status;
  final OrderProcessStatus? nextStatus;
  final String title;
  final bool isActive;
  static const double defaultPadding = 16.0;
  static const double defaultBorderRadious = 12.0;
  static const Duration defaultDuration = Duration(milliseconds: 300);
  static const Color purpleColor = Color(0xFF7B61FF);
  static const Color successColor = Color(0xFF2ED573);
  static const Color warningColor = Color(0xFFFFBE21);
  static const Color errorColor = Color(0xFFEA5B5B);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall!.copyWith(
            fontWeight: FontWeight.w500,
            color: isActive
                ? Theme.of(context).textTheme.bodyLarge!.color
                : Theme.of(context).textTheme.bodyMedium!.color,
          ),
        ),
        const SizedBox(height: defaultPadding / 2),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isShowLeftLine)
              Expanded(
                child: Container(
                  height: 2,
                  color: lineColor(context, status),
                ),
              ),
            if (!isShowLeftLine) const Spacer(),
            statusWidget(context, status),
            if (isShowRightLine)
              Expanded(
                child: Container(
                  height: 2,
                  color: nextStatus != null
                      ? lineColor(context, nextStatus!)
                      : successColor,
                ),
              ),
            if (!isShowRightLine) const Spacer(),
          ],
        ),
      ],
    );
  }
}

Widget statusWidget(BuildContext context, OrderProcessStatus status) {
  switch (status) {
    case OrderProcessStatus.pending:
      return CircleAvatar(
        radius: 12,
        backgroundColor: Theme.of(context).dividerColor,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          ),
        ),
      );
    case OrderProcessStatus.confirmed:
      return CircleAvatar(
        radius: 12,
        backgroundColor: ProcessDotWithLine.successColor,
        child: Icon(
          Icons.check,
          size: 12,
          color: Theme.of(context).scaffoldBackgroundColor,
        ),
      );
    case OrderProcessStatus.processing:
      return CircleAvatar(
        radius: 12,
        backgroundColor: ProcessDotWithLine.warningColor,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircularProgressIndicator(
            color: Theme.of(context).scaffoldBackgroundColor,
            strokeWidth: 2,
          ),
        ),
      );
    case OrderProcessStatus.enRoute:
      return CircleAvatar(
        radius: 12,
        backgroundColor: ProcessDotWithLine.warningColor,
        child: Icon(
          Icons.directions_car,
          size: 12,
          color: Theme.of(context).scaffoldBackgroundColor,
        ),
      );
    case OrderProcessStatus.delivered:
      return CircleAvatar(
        radius: 12,
        backgroundColor: ProcessDotWithLine.successColor,
        child: Icon(
          Icons.done,
          size: 12,
          color: Theme.of(context).scaffoldBackgroundColor,
        ),
      );
    case OrderProcessStatus.error:
      return CircleAvatar(
        radius: 12,
        backgroundColor: ProcessDotWithLine.errorColor,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          ),
        ),
      );
    case OrderProcessStatus.canceled:
      return CircleAvatar(
        radius: 12,
        backgroundColor: ProcessDotWithLine.errorColor,
        child: Icon(
          Icons.close,
          size: 12,
          color: Theme.of(context).scaffoldBackgroundColor,
        ),
      );
    case OrderProcessStatus.notDoneYet:
      return CircleAvatar(
        radius: 12,
        backgroundColor: Theme.of(context).dividerColor,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          ),
        ),
      );
    case OrderProcessStatus.done:
      return CircleAvatar(
        radius: 12,
        backgroundColor: ProcessDotWithLine.successColor,
        child: Icon(
          Icons.check_circle,
          size: 12,
          color: Theme.of(context).scaffoldBackgroundColor,
        ),
      );
    default:
      return CircleAvatar(
        radius: 12,
        backgroundColor: ProcessDotWithLine.successColor,
        child: Icon(
          Icons.done,
          size: 12,
          color: Theme.of(context).scaffoldBackgroundColor,
        ),
      );
  }
}

Color lineColor(BuildContext context, OrderProcessStatus status) {
  switch (status) {
    case OrderProcessStatus.pending:
      return Theme.of(context).dividerColor;

    case OrderProcessStatus.error:
      return ProcessDotWithLine.errorColor;

    case OrderProcessStatus.canceled:
      return ProcessDotWithLine.errorColor;

    case OrderProcessStatus.notDoneYet:
      return Theme.of(context).dividerColor;

    default:
      return ProcessDotWithLine.successColor;
  }
}
