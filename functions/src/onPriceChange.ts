import { onDocumentUpdated } from "firebase-functions/v2/firestore";
import { getFirestore, FieldValue } from "firebase-admin/firestore";
import { Variant } from "./types";

const db = getFirestore();

export const onPriceChange = onDocumentUpdated(
  "products/{productId}",
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!before || !after) return;

    const productId = event.params.productId;
    const oldVariants = (before.variants ?? []) as Variant[];
    const newVariants = (after.variants ?? []) as Variant[];

    const oldPriceMap = new Map<string, number>();
    for (const v of oldVariants) {
      oldPriceMap.set(v.variantId, v.price);
    }

    const batch = db.batch();
    let hasChanges = false;

    for (const v of newVariants) {
      const oldPrice = oldPriceMap.get(v.variantId);
      if (oldPrice !== undefined && oldPrice !== v.price) {
        const ref = db.collection("priceHistory").doc();
        batch.set(ref, {
          productId,
          variantId: v.variantId,
          oldPrice,
          newPrice: v.price,
          byUid: (after._changedBy as string) ?? "unknown",
          at: FieldValue.serverTimestamp(),
        });
        hasChanges = true;
      }
    }

    if (hasChanges) {
      await batch.commit();
    }
  }
);
