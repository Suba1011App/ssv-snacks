import {
  onDocumentCreated,
} from "firebase-functions/v2/firestore";
import { getFirestore, FieldValue, Timestamp } from "firebase-admin/firestore";
import { calculateLineItem, calculateOrderTotals } from "./gst";
import {
  OrderStatus,
  StockMovementType,
  Variant,
} from "./types";

const db = getFirestore();

export const onOrderCreated = onDocumentCreated(
  "orders/{orderId}",
  async (event) => {
    const snap = event.data;
    if (!snap) return;

    const orderId = event.params.orderId;
    const order = snap.data();
    const items: Array<Record<string, unknown>> = order.items ?? [];

    const settingsSnap = await db.doc("settings/business").get();
    const minOrderValue = settingsSnap.exists
      ? (settingsSnap.data()?.minOrderValue as number) ?? 0
      : 0;

    const productIds = [...new Set(items.map((i) => i.productId as string))];
    const productSnaps = await Promise.all(
      productIds.map((pid) => db.doc(`products/${pid}`).get())
    );
    const productMap = new Map<string, Record<string, unknown>>();
    for (const ps of productSnaps) {
      if (ps.exists) productMap.set(ps.id, ps.data()!);
    }

    const pricedItems = [];
    let hasShortStock = false;

    for (const item of items) {
      const product = productMap.get(item.productId as string);
      if (!product) continue;

      const variants = (product.variants ?? []) as Variant[];
      const variant = variants.find(
        (v) => v.variantId === (item.variantId as string)
      );
      if (!variant) continue;

      const currentPrice = variant.price;
      const gstRate = product.gstRate as number;
      const qty = item.qty as number;

      const gst = calculateLineItem(qty, currentPrice, gstRate);

      const stockKey = `${item.productId}_${item.variantId}`;
      let shortQty = 0;

      await db.runTransaction(async (txn) => {
        const stockRef = db.doc(`stock/${stockKey}`);
        const stockSnap = await txn.get(stockRef);

        let onHand = 0;
        let reserved = 0;
        if (stockSnap.exists) {
          const stockData = stockSnap.data()!;
          onHand = stockData.onHand as number;
          reserved = stockData.reserved as number;
        }

        const available = onHand - reserved;
        if (available < qty) {
          shortQty = qty - Math.max(available, 0);
          hasShortStock = true;
        }

        const reserveQty = Math.min(qty, Math.max(available, 0));

        if (stockSnap.exists) {
          txn.update(stockRef, { reserved: reserved + reserveQty });
        } else {
          txn.set(stockRef, {
            stockKey,
            onHand: 0,
            reserved: reserveQty,
            lowStockLevel: 0,
          });
        }

        const movementRef = db.collection("stockMovements").doc();
        txn.set(movementRef, {
          stockKey,
          type: StockMovementType.reserve,
          qty: reserveQty,
          refOrderId: orderId,
          reason: "Order placed",
          byUid: order.bookedBy,
          at: FieldValue.serverTimestamp(),
        });
      });

      pricedItems.push({
        productId: item.productId,
        variantId: item.variantId,
        name: (product.name as string) + " " + variant.packLabel,
        hsn: product.hsn as string,
        cartons: item.cartons as number,
        packets: item.packets as number,
        qty,
        unitPrice: currentPrice,
        gstRate,
        taxable: gst.taxable,
        cgst: gst.cgst,
        sgst: gst.sgst,
        igst: gst.igst,
        lineTotal: gst.lineTotal,
        shortQty,
      });
    }

    const totals = calculateOrderTotals(pricedItems);

    const orderNo = await db.runTransaction(async (txn) => {
      const counterRef = db.doc("counters/orderNo");
      const counterSnap = await txn.get(counterRef);
      let next = 1;
      if (counterSnap.exists) {
        next = (counterSnap.data()!.next as number) ?? 1;
      }
      txn.set(counterRef, { next: next + 1 }, { merge: true });
      return `SO-${String(next).padStart(6, "0")}`;
    });

    const belowMinimum = minOrderValue > 0 && totals.grandTotal < minOrderValue;

    const updateData: Record<string, unknown> = {
      orderNo,
      items: pricedItems,
      totals,
      status: OrderStatus.placed,
      hasShortStock,
      belowMinimum,
      statusHistory: [
        {
          status: OrderStatus.placed,
          at: Timestamp.now(),
          byUid: order.bookedBy,
        },
      ],
      updatedAt: FieldValue.serverTimestamp(),
    };

    await db.doc(`orders/${orderId}`).update(updateData);
  }
);
