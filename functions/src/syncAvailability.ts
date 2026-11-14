import { onDocumentWritten } from "firebase-functions/v2/firestore";
import { getFirestore } from "firebase-admin/firestore";
import { Availability, Variant } from "./types";

const db = getFirestore();

export const syncAvailability = onDocumentWritten(
  "stock/{stockKey}",
  async (event) => {
    const after = event.data?.after.data();
    if (!after) return;

    const stockKey = event.params.stockKey;
    const onHand = (after.onHand as number) ?? 0;
    const reserved = (after.reserved as number) ?? 0;
    const lowStockLevel = (after.lowStockLevel as number) ?? 0;
    const available = onHand - reserved;

    let badge: Availability;
    if (available <= 0) {
      badge = Availability.outOfStock;
    } else if (available <= lowStockLevel) {
      badge = Availability.lowStock;
    } else {
      badge = Availability.inStock;
    }

    const parts = stockKey.split("_");
    if (parts.length < 2) return;
    const productId = parts[0];
    const variantId = parts.slice(1).join("_");

    const productRef = db.doc(`products/${productId}`);
    const productSnap = await productRef.get();
    if (!productSnap.exists) return;

    const product = productSnap.data()!;
    const variants = (product.variants ?? []) as Variant[];
    let worstBadge = Availability.inStock;

    const updatedVariants = variants.map((v) => {
      if (v.variantId === variantId) {
        return { ...v, availability: badge };
      }
      return v;
    });

    for (const v of updatedVariants) {
      const vAvail = (v as Record<string, unknown>).availability as
        | Availability
        | undefined;
      if (vAvail === Availability.outOfStock) {
        worstBadge = Availability.outOfStock;
      } else if (
        vAvail === Availability.lowStock &&
        worstBadge !== Availability.outOfStock
      ) {
        worstBadge = Availability.lowStock;
      }
    }

    await productRef.update({
      variants: updatedVariants,
      availability: worstBadge,
    });
  }
);
