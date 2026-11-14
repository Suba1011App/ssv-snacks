import {
  onDocumentUpdated,
} from "firebase-functions/v2/firestore";
import { getFirestore, FieldValue, Timestamp } from "firebase-admin/firestore";
import { OrderStatus, StockMovementType } from "./types";
import { issueInvoice } from "./issueInvoice";
import { sendOrderNotification } from "./notify";

const db = getFirestore();

const VALID_TRANSITIONS: Record<string, string[]> = {
  [OrderStatus.placed]: [OrderStatus.confirmed, OrderStatus.cancelled],
  [OrderStatus.confirmed]: [OrderStatus.packed, OrderStatus.cancelled],
  [OrderStatus.packed]: [OrderStatus.dispatched, OrderStatus.cancelled],
  [OrderStatus.dispatched]: [OrderStatus.delivered],
};

export const onOrderUpdated = onDocumentUpdated(
  "orders/{orderId}",
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!before || !after) return;

    const oldStatus = before.status as OrderStatus;
    const newStatus = after.status as OrderStatus;
    if (oldStatus === newStatus) return;

    const orderId = event.params.orderId;
    const allowed = VALID_TRANSITIONS[oldStatus] ?? [];
    if (!allowed.includes(newStatus)) {
      await db.doc(`orders/${orderId}`).update({
        status: oldStatus,
      });
      return;
    }

    const changedBy = after._changedBy as string ?? "system";

    switch (newStatus) {
      case OrderStatus.confirmed:
        await handleConfirm(orderId, before, after, changedBy);
        break;
      case OrderStatus.packed:
        await handlePacked(orderId, changedBy);
        break;
      case OrderStatus.dispatched:
        await handleDispatch(orderId, after, changedBy);
        break;
      case OrderStatus.delivered:
        await handleDelivered(orderId, changedBy);
        break;
      case OrderStatus.cancelled:
        await handleCancel(orderId, before, after, changedBy);
        break;
    }

    await sendOrderNotification(orderId, newStatus, after);
  }
);

async function handleConfirm(
  orderId: string,
  before: Record<string, unknown>,
  after: Record<string, unknown>,
  changedBy: string
): Promise<void> {
  const oldItems = (before.items ?? []) as Array<Record<string, unknown>>;
  const newItems = (after.items ?? []) as Array<Record<string, unknown>>;

  for (let i = 0; i < newItems.length; i++) {
    const oldQty = (oldItems[i]?.qty as number) ?? 0;
    const newQty = (newItems[i]?.qty as number) ?? 0;
    const diff = oldQty - newQty;

    if (diff > 0) {
      const stockKey = `${newItems[i].productId}_${newItems[i].variantId}`;
      await db.runTransaction(async (txn) => {
        const stockRef = db.doc(`stock/${stockKey}`);
        const stockSnap = await txn.get(stockRef);
        if (!stockSnap.exists) return;

        const reserved = stockSnap.data()!.reserved as number;
        txn.update(stockRef, { reserved: Math.max(0, reserved - diff) });

        txn.set(db.collection("stockMovements").doc(), {
          stockKey,
          type: StockMovementType.release,
          qty: diff,
          refOrderId: orderId,
          reason: "Quantity reduced on confirm",
          byUid: changedBy,
          at: FieldValue.serverTimestamp(),
        });
      });
    }
  }

  await pushStatusHistory(orderId, OrderStatus.confirmed, changedBy);
}

async function handlePacked(
  orderId: string,
  changedBy: string
): Promise<void> {
  await pushStatusHistory(orderId, OrderStatus.packed, changedBy);
}

async function handleDispatch(
  orderId: string,
  orderData: Record<string, unknown>,
  changedBy: string
): Promise<void> {
  const items = (orderData.items ?? []) as Array<Record<string, unknown>>;

  for (const item of items) {
    const stockKey = `${item.productId}_${item.variantId}`;
    const qty = item.qty as number;

    await db.runTransaction(async (txn) => {
      const stockRef = db.doc(`stock/${stockKey}`);
      const stockSnap = await txn.get(stockRef);
      if (!stockSnap.exists) return;

      const data = stockSnap.data()!;
      const onHand = data.onHand as number;
      const reserved = data.reserved as number;

      if (onHand < qty) {
        throw new Error(
          `Insufficient stock for ${stockKey}: need ${qty}, have ${onHand}`
        );
      }

      txn.update(stockRef, {
        onHand: onHand - qty,
        reserved: Math.max(0, reserved - qty),
      });

      txn.set(db.collection("stockMovements").doc(), {
        stockKey,
        type: StockMovementType.dispatch,
        qty,
        refOrderId: orderId,
        reason: "Order dispatched",
        byUid: changedBy,
        at: FieldValue.serverTimestamp(),
      });
    });
  }

  const invoiceResult = await issueInvoice(orderId, orderData);

  await db.doc(`orders/${orderId}`).update({
    invoiceId: invoiceResult.invoiceId,
    _changedBy: FieldValue.delete(),
  });

  await pushStatusHistory(orderId, OrderStatus.dispatched, changedBy);
}

async function handleDelivered(
  orderId: string,
  changedBy: string
): Promise<void> {
  await pushStatusHistory(orderId, OrderStatus.delivered, changedBy);
}

async function handleCancel(
  orderId: string,
  before: Record<string, unknown>,
  after: Record<string, unknown>,
  changedBy: string
): Promise<void> {
  const items = (before.items ?? []) as Array<Record<string, unknown>>;

  for (const item of items) {
    const stockKey = `${item.productId}_${item.variantId}`;
    const qty = item.qty as number;

    await db.runTransaction(async (txn) => {
      const stockRef = db.doc(`stock/${stockKey}`);
      const stockSnap = await txn.get(stockRef);
      if (!stockSnap.exists) return;

      const reserved = stockSnap.data()!.reserved as number;
      txn.update(stockRef, { reserved: Math.max(0, reserved - qty) });

      txn.set(db.collection("stockMovements").doc(), {
        stockKey,
        type: StockMovementType.release,
        qty,
        refOrderId: orderId,
        reason: `Order cancelled: ${(after.cancelReason as string) ?? "no reason"}`,
        byUid: changedBy,
        at: FieldValue.serverTimestamp(),
      });
    });
  }

  await pushStatusHistory(
    orderId,
    OrderStatus.cancelled,
    changedBy,
    (after.cancelReason as string) ?? undefined
  );
}

async function pushStatusHistory(
  orderId: string,
  status: OrderStatus,
  byUid: string,
  note?: string
): Promise<void> {
  const entry: Record<string, unknown> = {
    status,
    at: Timestamp.now(),
    byUid,
  };
  if (note) entry.note = note;

  await db.doc(`orders/${orderId}`).update({
    statusHistory: FieldValue.arrayUnion(entry),
    updatedAt: FieldValue.serverTimestamp(),
    _changedBy: FieldValue.delete(),
  });
}
