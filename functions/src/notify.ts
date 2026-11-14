import * as functions from "firebase-functions";
import { OrderStatus } from "./types";

const STATUS_MESSAGES: Record<OrderStatus, string> = {
  [OrderStatus.placed]: "has been placed",
  [OrderStatus.confirmed]: "has been confirmed",
  [OrderStatus.packed]: "has been packed",
  [OrderStatus.dispatched]: "has been dispatched",
  [OrderStatus.delivered]: "has been delivered",
  [OrderStatus.cancelled]: "was cancelled",
};

export async function sendOrderNotification(
  orderId: string,
  status: OrderStatus,
  orderData: Record<string, unknown>
): Promise<void> {
  const orderNo = (orderData.orderNo as string) ?? orderId;
  const message = STATUS_MESSAGES[status] ?? "was updated";
  const invoiceId = orderData.invoiceId as string | undefined;

  let body = `Order ${orderNo} ${message}.`;
  if (status === OrderStatus.dispatched && invoiceId) {
    body += ` Invoice ${invoiceId}.`;
  }
  if (status === OrderStatus.cancelled && orderData.cancelReason) {
    body += ` Reason: ${orderData.cancelReason}.`;
  }

  // TODO: Implement FCM push notifications
  // 1. Look up retailer's FCM token from users/{uid}
  // 2. Look up rep's FCM token if order was booked by a rep
  // 3. Send via admin.messaging().send({ token, notification: { title, body } })

  functions.logger.info("Notification", {
    orderId,
    orderNo,
    status,
    retailerId: orderData.retailerId,
    body,
  });
}
