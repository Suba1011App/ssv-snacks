import { getFirestore, FieldValue } from "firebase-admin/firestore";

const db = getFirestore();

function getFinancialYear(date: Date): string {
  const month = date.getMonth();
  const year = date.getFullYear();
  const startYear = month >= 3 ? year : year - 1;
  const endYear = startYear + 1;
  const sy = String(startYear).slice(2);
  const ey = String(endYear).slice(2);
  return `${sy}-${ey}`;
}

export async function issueInvoice(
  orderId: string,
  orderData: Record<string, unknown>
): Promise<{ invoiceId: string; invoiceNo: string }> {
  const settingsSnap = await db.doc("settings/business").get();
  const prefix = settingsSnap.exists
    ? (settingsSnap.data()?.invoicePrefix as string) ?? "INV"
    : "INV";

  const now = new Date();
  const fy = getFinancialYear(now);
  const counterKey = `invoiceNo_${fy}`;

  const invoiceNo = await db.runTransaction(async (txn) => {
    const counterRef = db.doc(`counters/${counterKey}`);
    const counterSnap = await txn.get(counterRef);
    let next = 1;
    if (counterSnap.exists) {
      next = (counterSnap.data()!.next as number) ?? 1;
    }
    txn.set(counterRef, { next: next + 1 }, { merge: true });
    return `${prefix}/${fy}/${String(next).padStart(6, "0")}`;
  });

  const invoiceRef = db.collection("invoices").doc();
  await invoiceRef.set({
    invoiceNo,
    orderId,
    financialYear: fy,
    pdfUrl: "",
    issuedAt: FieldValue.serverTimestamp(),
    totals: orderData.totals,
  });

  // TODO: Generate PDF using a PDF library (e.g. pdfkit or pdfmake),
  // upload to Cloud Storage under invoices/{invoiceId}.pdf,
  // then update pdfUrl on the invoice doc.

  return { invoiceId: invoiceRef.id, invoiceNo };
}
