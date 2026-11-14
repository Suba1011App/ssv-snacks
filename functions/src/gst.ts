import { OrderItem, OrderTotals } from "./types";

export interface LineItemResult {
  taxable: number;
  cgst: number;
  sgst: number;
  igst: number;
  lineTotal: number;
}

function roundToPaisa(value: number): number {
  return Math.round(value * 100) / 100;
}

function roundToRupee(value: number): number {
  return Math.round(value);
}

export function calculateLineItem(
  qty: number,
  unitPrice: number,
  gstRate: number
): LineItemResult {
  const taxable = roundToPaisa(qty * unitPrice);
  const halfRate = gstRate / 2;
  const cgst = roundToPaisa(taxable * halfRate / 100);
  const sgst = roundToPaisa(taxable * halfRate / 100);
  const igst = 0;
  const lineTotal = roundToPaisa(taxable + cgst + sgst);
  return { taxable, cgst, sgst, igst, lineTotal };
}

export function calculateOrderTotals(
  items: Pick<OrderItem, "taxable" | "cgst" | "sgst" | "igst" | "lineTotal">[]
): OrderTotals {
  let taxable = 0;
  let cgst = 0;
  let sgst = 0;
  let igst = 0;
  let lineTotalSum = 0;

  for (const item of items) {
    taxable = roundToPaisa(taxable + item.taxable);
    cgst = roundToPaisa(cgst + item.cgst);
    sgst = roundToPaisa(sgst + item.sgst);
    igst = roundToPaisa(igst + item.igst);
    lineTotalSum = roundToPaisa(lineTotalSum + item.lineTotal);
  }

  const exactTotal = taxable + cgst + sgst + igst;
  const grandTotal = roundToRupee(exactTotal);
  const roundOff = roundToPaisa(grandTotal - exactTotal);

  return { taxable, cgst, sgst, igst, roundOff, grandTotal };
}
