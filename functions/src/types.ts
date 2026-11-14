import { Timestamp } from "firebase-admin/firestore";

export enum OrderStatus {
  placed = "placed",
  confirmed = "confirmed",
  packed = "packed",
  dispatched = "dispatched",
  delivered = "delivered",
  cancelled = "cancelled",
}

export enum StockMovementType {
  stockIn = "stockIn",
  reserve = "reserve",
  release = "release",
  dispatch = "dispatch",
  adjust = "adjust",
}

export enum Availability {
  inStock = "inStock",
  lowStock = "lowStock",
  outOfStock = "outOfStock",
}

export enum UserRole {
  owner = "owner",
  rep = "rep",
  retailer = "retailer",
}

export enum RetailerStatus {
  pending = "pending",
  active = "active",
  inactive = "inactive",
}

export interface Variant {
  variantId: string;
  packLabel: string;
  packetsPerCarton: number;
  mrp: number;
  sku: string;
  price: number;
}

export interface Product {
  id: string;
  name: string;
  categoryId: string;
  hsn: string;
  gstRate: number;
  imageUrl?: string;
  active: boolean;
  availability: Availability;
  variants: Variant[];
}

export interface OrderItem {
  productId: string;
  variantId: string;
  name: string;
  hsn: string;
  cartons: number;
  packets: number;
  qty: number;
  unitPrice: number;
  gstRate: number;
  taxable: number;
  cgst: number;
  sgst: number;
  igst: number;
  lineTotal: number;
  shortQty: number;
}

export interface OrderTotals {
  taxable: number;
  cgst: number;
  sgst: number;
  igst: number;
  roundOff: number;
  grandTotal: number;
}

export interface StatusChange {
  status: OrderStatus;
  at: Timestamp;
  byUid: string;
  note?: string;
}

export interface Order {
  id: string;
  orderNo: string;
  retailerId: string;
  retailerSnapshot: Record<string, unknown>;
  bookedBy: string;
  status: OrderStatus;
  statusHistory: StatusChange[];
  items: OrderItem[];
  totals: OrderTotals;
  cancelReason?: string;
  invoiceId?: string;
  createdAt: Timestamp;
  updatedAt: Timestamp;
}

export interface Stock {
  stockKey: string;
  onHand: number;
  reserved: number;
  lowStockLevel: number;
}

export interface StockMovement {
  id: string;
  stockKey: string;
  type: StockMovementType;
  qty: number;
  refOrderId?: string;
  reason: string;
  byUid: string;
  at: Timestamp;
}

export interface Invoice {
  id: string;
  invoiceNo: string;
  orderId: string;
  financialYear: string;
  pdfUrl: string;
  issuedAt: Timestamp;
  totals: OrderTotals;
}

export interface Retailer {
  id: string;
  shopName: string;
  ownerName: string;
  phone: string;
  gstin?: string;
  address: string;
  area: string;
  state: string;
  repId: string;
  status: RetailerStatus;
  createdAt: Timestamp;
  updatedAt: Timestamp;
}

export interface BusinessSettings {
  legalName: string;
  gstin: string;
  address: string;
  state: string;
  invoicePrefix: string;
  logoUrl?: string;
  minOrderValue: number;
}

export interface PriceHistory {
  id: string;
  productId: string;
  variantId: string;
  oldPrice: number;
  newPrice: number;
  byUid: string;
  at: Timestamp;
}
