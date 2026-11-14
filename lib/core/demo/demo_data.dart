import '../../shared/models/product_model.dart';
import '../../shared/models/category_model.dart';
import '../../shared/models/order_model.dart';
import '../../shared/models/user_model.dart';
import '../../shared/models/retailer_model.dart';
import '../../shared/models/rep_model.dart';
import '../../shared/models/stock_model.dart';
import '../../shared/models/invoice_model.dart';
import '../../shared/models/business_settings_model.dart';

abstract final class DemoData {
  static final now = DateTime.now();

  // ── Categories ──
  static const categories = [
    Category(id: 'cat_namkeen', name: 'Namkeen', sortOrder: 0),
    Category(id: 'cat_chips', name: 'Chips', sortOrder: 1),
    Category(id: 'cat_nuts', name: 'Nuts', sortOrder: 2),
    Category(id: 'cat_sweets', name: 'Sweets', sortOrder: 3),
  ];

  // ── Products ──
  static const products = [
    Product(
      id: 'prod_mixture',
      name: 'Classic Mixture',
      categoryId: 'cat_namkeen',
      hsn: '21069099',
      gstRate: 5,
      availability: Availability.inStock,
      variants: [
        Variant(variantId: 'v_mix200', packLabel: '200g', packetsPerCarton: 30, mrp: 45, sku: 'MIX200', price: 38),
        Variant(variantId: 'v_mix400', packLabel: '400g', packetsPerCarton: 20, mrp: 85, sku: 'MIX400', price: 72),
      ],
    ),
    Product(
      id: 'prod_bhujia',
      name: 'Aloo Bhujia',
      categoryId: 'cat_namkeen',
      hsn: '21069099',
      gstRate: 5,
      availability: Availability.inStock,
      variants: [
        Variant(variantId: 'v_bhu200', packLabel: '200g', packetsPerCarton: 30, mrp: 50, sku: 'BHU200', price: 42),
        Variant(variantId: 'v_bhu400', packLabel: '400g', packetsPerCarton: 20, mrp: 95, sku: 'BHU400', price: 78),
      ],
    ),
    Product(
      id: 'prod_peanuts',
      name: 'Masala Peanuts',
      categoryId: 'cat_namkeen',
      hsn: '21069099',
      gstRate: 5,
      availability: Availability.lowStock,
      variants: [
        Variant(variantId: 'v_pnt200', packLabel: '200g', packetsPerCarton: 30, mrp: 40, sku: 'PNT200', price: 35),
      ],
    ),
    Product(
      id: 'prod_salted_chips',
      name: 'Salted Chips',
      categoryId: 'cat_chips',
      hsn: '20052000',
      gstRate: 12,
      availability: Availability.inStock,
      variants: [
        Variant(variantId: 'v_sc100', packLabel: '100g', packetsPerCarton: 48, mrp: 25, sku: 'SC100', price: 22),
      ],
    ),
    Product(
      id: 'prod_co_chips',
      name: 'Cream & Onion Chips',
      categoryId: 'cat_chips',
      hsn: '20052000',
      gstRate: 12,
      availability: Availability.inStock,
      variants: [
        Variant(variantId: 'v_co100', packLabel: '100g', packetsPerCarton: 48, mrp: 28, sku: 'CO100', price: 24),
      ],
    ),
    Product(
      id: 'prod_cashew',
      name: 'Cashew Nuts',
      categoryId: 'cat_nuts',
      hsn: '08013200',
      gstRate: 5,
      availability: Availability.inStock,
      variants: [
        Variant(variantId: 'v_csh200', packLabel: '200g', packetsPerCarton: 12, mrp: 220, sku: 'CSH200', price: 180),
      ],
    ),
    Product(
      id: 'prod_kaju_katli',
      name: 'Kaju Katli',
      categoryId: 'cat_sweets',
      hsn: '17049090',
      gstRate: 5,
      availability: Availability.outOfStock,
      variants: [
        Variant(variantId: 'v_kk250', packLabel: '250g', packetsPerCarton: 20, mrp: 150, sku: 'KK250', price: 120),
      ],
    ),
  ];

  // ── Reps ──
  static final reps = [
    Rep(id: 'rep_ravi', name: 'Ravi Kumar', phone: '+919876543210', uid: 'uid_ravi', createdAt: now.subtract(const Duration(days: 90))),
    Rep(id: 'rep_suresh', name: 'Suresh M', phone: '+919876543211', uid: 'uid_suresh', createdAt: now.subtract(const Duration(days: 60))),
  ];

  // ── Retailers ──
  static final retailers = [
    Retailer(
      id: 'ret_lakshmi', shopName: 'Lakshmi Stores', ownerName: 'Lakshmi V',
      phone: '+919876500001', gstin: '33AABCL1234F1Z5',
      address: '12 Main Road, RS Puram', area: 'RS Puram', state: 'Tamil Nadu',
      repId: 'rep_ravi', status: RetailerStatus.active,
      createdAt: now.subtract(const Duration(days: 60)), updatedAt: now.subtract(const Duration(days: 10)),
    ),
    Retailer(
      id: 'ret_krishna', shopName: 'Krishna Supermarket', ownerName: 'Krishna R',
      phone: '+919876500002', gstin: '33AABCK5678G2Z3',
      address: '45 Avinashi Road, Peelamedu', area: 'Peelamedu', state: 'Tamil Nadu',
      repId: 'rep_ravi', status: RetailerStatus.active,
      createdAt: now.subtract(const Duration(days: 45)), updatedAt: now.subtract(const Duration(days: 5)),
    ),
    Retailer(
      id: 'ret_ganesh', shopName: 'Ganesh Provision Store', ownerName: 'Ganesh S',
      phone: '+919876500003',
      address: '78 Sathy Road, Ganapathy', area: 'Ganapathy', state: 'Tamil Nadu',
      repId: 'rep_suresh', status: RetailerStatus.active,
      createdAt: now.subtract(const Duration(days: 30)), updatedAt: now.subtract(const Duration(days: 2)),
    ),
    Retailer(
      id: 'ret_radha', shopName: 'Radha General Store', ownerName: 'Radha P',
      phone: '+919876500004',
      address: '23 Trichy Road, Singanallur', area: 'Singanallur', state: 'Tamil Nadu',
      repId: 'rep_suresh', status: RetailerStatus.pending,
      createdAt: now.subtract(const Duration(days: 2)), updatedAt: now.subtract(const Duration(days: 2)),
    ),
  ];

  // ── Users per role ──
  static const ownerUser = AppUser(uid: 'uid_owner', role: UserRole.owner, name: 'Balaji', phone: '+919876500000');
  static const repUser = AppUser(uid: 'uid_ravi', role: UserRole.rep, name: 'Ravi Kumar', phone: '+919876543210', repId: 'rep_ravi');
  static const retailerUser = AppUser(uid: 'uid_lakshmi', role: UserRole.retailer, name: 'Lakshmi V', phone: '+919876500001', retailerId: 'ret_lakshmi');

  // ── Stock ──
  static const stock = [
    Stock(stockKey: 'prod_mixture_v_mix200', onHand: 500, reserved: 60, lowStockLevel: 50),
    Stock(stockKey: 'prod_mixture_v_mix400', onHand: 200, reserved: 20, lowStockLevel: 30),
    Stock(stockKey: 'prod_bhujia_v_bhu200', onHand: 400, reserved: 30, lowStockLevel: 50),
    Stock(stockKey: 'prod_bhujia_v_bhu400', onHand: 150, reserved: 20, lowStockLevel: 30),
    Stock(stockKey: 'prod_peanuts_v_pnt200', onHand: 45, reserved: 30, lowStockLevel: 40),
    Stock(stockKey: 'prod_salted_chips_v_sc100', onHand: 600, reserved: 48, lowStockLevel: 100),
    Stock(stockKey: 'prod_co_chips_v_co100', onHand: 480, reserved: 0, lowStockLevel: 100),
    Stock(stockKey: 'prod_cashew_v_csh200', onHand: 80, reserved: 12, lowStockLevel: 20),
    Stock(stockKey: 'prod_kaju_katli_v_kk250', onHand: 0, reserved: 0, lowStockLevel: 20),
  ];

  // ── Business Settings ──
  static const settings = BusinessSettings(
    legalName: 'Sri Balaji Snacks',
    gstin: '33AABCS1234F1Z5',
    address: '45 Industrial Estate, Coimbatore',
    state: 'Tamil Nadu',
    invoicePrefix: 'SBS',
    minOrderValue: 500,
  );

  // ── Orders ──
  static final orders = [
    Order(
      id: 'ord_1', orderNo: 'SO-000124', retailerId: 'ret_lakshmi',
      retailerSnapshot: const {'shopName': 'Lakshmi Stores', 'ownerName': 'Lakshmi V', 'phone': '+919876500001', 'gstin': '33AABCL1234F1Z5', 'address': '12 Main Road, RS Puram'},
      bookedBy: 'uid_lakshmi', status: OrderStatus.delivered,
      statusHistory: [
        StatusChange(status: OrderStatus.placed, at: now.subtract(const Duration(days: 7)), byUid: 'uid_lakshmi'),
        StatusChange(status: OrderStatus.confirmed, at: now.subtract(const Duration(days: 7, hours: -2)), byUid: 'uid_owner'),
        StatusChange(status: OrderStatus.packed, at: now.subtract(const Duration(days: 6, hours: 18)), byUid: 'uid_owner'),
        StatusChange(status: OrderStatus.dispatched, at: now.subtract(const Duration(days: 6, hours: 12)), byUid: 'uid_owner'),
        StatusChange(status: OrderStatus.delivered, at: now.subtract(const Duration(days: 6)), byUid: 'uid_owner'),
      ],
      items: const [
        OrderItem(productId: 'prod_mixture', variantId: 'v_mix200', name: 'Classic Mixture 200g', hsn: '21069099', cartons: 2, packets: 0, qty: 60, unitPrice: 38, gstRate: 5, taxable: 2280, cgst: 57, sgst: 57, lineTotal: 2394),
        OrderItem(productId: 'prod_bhujia', variantId: 'v_bhu400', name: 'Aloo Bhujia 400g', hsn: '21069099', cartons: 1, packets: 10, qty: 30, unitPrice: 78, gstRate: 5, taxable: 2340, cgst: 58.50, sgst: 58.50, lineTotal: 2457),
      ],
      totals: const OrderTotals(taxable: 4620, cgst: 115.50, sgst: 115.50, roundOff: 0, grandTotal: 4851),
      invoiceId: 'inv_1',
      createdAt: now.subtract(const Duration(days: 7)),
      updatedAt: now.subtract(const Duration(days: 6)),
    ),
    Order(
      id: 'ord_2', orderNo: 'SO-000125', retailerId: 'ret_krishna',
      retailerSnapshot: const {'shopName': 'Krishna Supermarket', 'ownerName': 'Krishna R', 'phone': '+919876500002', 'gstin': '33AABCK5678G2Z3', 'address': '45 Avinashi Road, Peelamedu'},
      bookedBy: 'uid_ravi', status: OrderStatus.dispatched,
      statusHistory: [
        StatusChange(status: OrderStatus.placed, at: now.subtract(const Duration(days: 3)), byUid: 'uid_ravi'),
        StatusChange(status: OrderStatus.confirmed, at: now.subtract(const Duration(days: 3, hours: -1)), byUid: 'uid_owner'),
        StatusChange(status: OrderStatus.packed, at: now.subtract(const Duration(days: 2, hours: 18)), byUid: 'uid_owner'),
        StatusChange(status: OrderStatus.dispatched, at: now.subtract(const Duration(days: 2, hours: 12)), byUid: 'uid_owner'),
      ],
      items: const [
        OrderItem(productId: 'prod_salted_chips', variantId: 'v_sc100', name: 'Salted Chips 100g', hsn: '20052000', cartons: 1, packets: 0, qty: 48, unitPrice: 22, gstRate: 12, taxable: 1056, cgst: 63.36, sgst: 63.36, lineTotal: 1182.72),
        OrderItem(productId: 'prod_cashew', variantId: 'v_csh200', name: 'Cashew Nuts 200g', hsn: '08013200', cartons: 1, packets: 0, qty: 12, unitPrice: 180, gstRate: 5, taxable: 2160, cgst: 54, sgst: 54, lineTotal: 2268),
      ],
      totals: const OrderTotals(taxable: 3216, cgst: 117.36, sgst: 117.36, roundOff: -0.72, grandTotal: 3450),
      invoiceId: 'inv_2',
      createdAt: now.subtract(const Duration(days: 3)),
      updatedAt: now.subtract(const Duration(days: 2)),
    ),
    Order(
      id: 'ord_3', orderNo: 'SO-000126', retailerId: 'ret_lakshmi',
      retailerSnapshot: const {'shopName': 'Lakshmi Stores', 'ownerName': 'Lakshmi V', 'phone': '+919876500001', 'gstin': '33AABCL1234F1Z5', 'address': '12 Main Road, RS Puram'},
      bookedBy: 'uid_lakshmi', status: OrderStatus.confirmed,
      statusHistory: [
        StatusChange(status: OrderStatus.placed, at: now.subtract(const Duration(days: 1, hours: 6)), byUid: 'uid_lakshmi'),
        StatusChange(status: OrderStatus.confirmed, at: now.subtract(const Duration(days: 1, hours: 4)), byUid: 'uid_owner'),
      ],
      items: const [
        OrderItem(productId: 'prod_co_chips', variantId: 'v_co100', name: 'Cream & Onion Chips 100g', hsn: '20052000', cartons: 2, packets: 0, qty: 96, unitPrice: 24, gstRate: 12, taxable: 2304, cgst: 138.24, sgst: 138.24, lineTotal: 2580.48),
        OrderItem(productId: 'prod_peanuts', variantId: 'v_pnt200', name: 'Masala Peanuts 200g', hsn: '21069099', cartons: 1, packets: 0, qty: 30, unitPrice: 35, gstRate: 5, taxable: 1050, cgst: 26.25, sgst: 26.25, lineTotal: 1102.50, shortQty: 15),
      ],
      totals: const OrderTotals(taxable: 3354, cgst: 164.49, sgst: 164.49, roundOff: -0.98, grandTotal: 3682),
      createdAt: now.subtract(const Duration(days: 1, hours: 6)),
      updatedAt: now.subtract(const Duration(days: 1, hours: 4)),
    ),
    Order(
      id: 'ord_4', orderNo: 'SO-000127', retailerId: 'ret_ganesh',
      retailerSnapshot: const {'shopName': 'Ganesh Provision Store', 'ownerName': 'Ganesh S', 'phone': '+919876500003', 'address': '78 Sathy Road, Ganapathy'},
      bookedBy: 'uid_ravi', status: OrderStatus.placed,
      statusHistory: [
        StatusChange(status: OrderStatus.placed, at: now.subtract(const Duration(hours: 3)), byUid: 'uid_ravi'),
      ],
      items: const [
        OrderItem(productId: 'prod_mixture', variantId: 'v_mix200', name: 'Classic Mixture 200g', hsn: '21069099', cartons: 3, packets: 0, qty: 90, unitPrice: 38, gstRate: 5, taxable: 3420, cgst: 85.50, sgst: 85.50, lineTotal: 3591),
      ],
      totals: const OrderTotals(taxable: 3420, cgst: 85.50, sgst: 85.50, roundOff: 0, grandTotal: 3591),
      createdAt: now.subtract(const Duration(hours: 3)),
      updatedAt: now.subtract(const Duration(hours: 3)),
    ),
    Order(
      id: 'ord_5', orderNo: 'SO-000128', retailerId: 'ret_krishna',
      retailerSnapshot: const {'shopName': 'Krishna Supermarket', 'ownerName': 'Krishna R', 'phone': '+919876500002', 'gstin': '33AABCK5678G2Z3', 'address': '45 Avinashi Road, Peelamedu'},
      bookedBy: 'uid_ravi', status: OrderStatus.packed,
      statusHistory: [
        StatusChange(status: OrderStatus.placed, at: now.subtract(const Duration(days: 2)), byUid: 'uid_ravi'),
        StatusChange(status: OrderStatus.confirmed, at: now.subtract(const Duration(days: 2, hours: -2)), byUid: 'uid_owner'),
        StatusChange(status: OrderStatus.packed, at: now.subtract(const Duration(days: 1, hours: 18)), byUid: 'uid_owner'),
      ],
      items: const [
        OrderItem(productId: 'prod_bhujia', variantId: 'v_bhu200', name: 'Aloo Bhujia 200g', hsn: '21069099', cartons: 2, packets: 15, qty: 75, unitPrice: 42, gstRate: 5, taxable: 3150, cgst: 78.75, sgst: 78.75, lineTotal: 3307.50),
      ],
      totals: const OrderTotals(taxable: 3150, cgst: 78.75, sgst: 78.75, roundOff: -0.50, grandTotal: 3307),
      createdAt: now.subtract(const Duration(days: 2)),
      updatedAt: now.subtract(const Duration(days: 1, hours: 18)),
    ),
    Order(
      id: 'ord_6', orderNo: 'SO-000121', retailerId: 'ret_ganesh',
      retailerSnapshot: const {'shopName': 'Ganesh Provision Store', 'ownerName': 'Ganesh S', 'phone': '+919876500003', 'address': '78 Sathy Road, Ganapathy'},
      bookedBy: 'uid_suresh', status: OrderStatus.cancelled,
      cancelReason: 'Retailer request — shop closed for renovation',
      statusHistory: [
        StatusChange(status: OrderStatus.placed, at: now.subtract(const Duration(days: 10)), byUid: 'uid_suresh'),
        StatusChange(status: OrderStatus.cancelled, at: now.subtract(const Duration(days: 9)), byUid: 'uid_owner', note: 'Retailer request — shop closed for renovation'),
      ],
      items: const [
        OrderItem(productId: 'prod_mixture', variantId: 'v_mix400', name: 'Classic Mixture 400g', hsn: '21069099', cartons: 1, packets: 0, qty: 20, unitPrice: 72, gstRate: 5, taxable: 1440, cgst: 36, sgst: 36, lineTotal: 1512),
      ],
      totals: const OrderTotals(taxable: 1440, cgst: 36, sgst: 36, roundOff: 0, grandTotal: 1512),
      createdAt: now.subtract(const Duration(days: 10)),
      updatedAt: now.subtract(const Duration(days: 9)),
    ),
  ];

  // ── Invoices ──
  static final invoices = [
    Invoice(
      id: 'inv_1', invoiceNo: 'SBS/26-27/000045', orderId: 'ord_1', financialYear: '26-27',
      pdfUrl: '', issuedAt: now.subtract(const Duration(days: 6, hours: 12)),
      totals: const OrderTotals(taxable: 4620, cgst: 115.50, sgst: 115.50, roundOff: 0, grandTotal: 4851),
    ),
    Invoice(
      id: 'inv_2', invoiceNo: 'SBS/26-27/000046', orderId: 'ord_2', financialYear: '26-27',
      pdfUrl: '', issuedAt: now.subtract(const Duration(days: 2, hours: 12)),
      totals: const OrderTotals(taxable: 3216, cgst: 117.36, sgst: 117.36, roundOff: -0.72, grandTotal: 3450),
    ),
  ];
}
