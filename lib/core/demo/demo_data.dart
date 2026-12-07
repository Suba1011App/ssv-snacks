import 'package:flutter/material.dart';
import '../../shared/models/product_model.dart';
import '../../shared/models/category_model.dart';
import '../../shared/models/order_model.dart';
import '../../shared/models/user_model.dart';
import '../../shared/models/retailer_model.dart';
import '../../shared/models/rep_model.dart';
import '../../shared/models/stock_model.dart';
import '../../shared/models/stock_movement_model.dart';
import '../../shared/models/invoice_model.dart';
import '../../shared/models/price_history_model.dart';
import '../../shared/models/business_settings_model.dart';
import '../../shared/models/user_group_model.dart';
import '../../shared/models/catalog_item_model.dart';
import '../../shared/models/request_model.dart';
import '../../shared/models/approval_model.dart';
import '../../shared/models/notification_model.dart';
import '../../shared/models/registration_request_model.dart';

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
      availability: Availability.lowStock,
      variants: [
        Variant(variantId: 'v_pnt200', packLabel: '200g', packetsPerCarton: 30, mrp: 40, sku: 'PNT200', price: 35),
      ],
    ),
    Product(
      id: 'prod_salted_chips',
      name: 'Salted Chips',
      categoryId: 'cat_chips',
      availability: Availability.inStock,
      variants: [
        Variant(variantId: 'v_sc100', packLabel: '100g', packetsPerCarton: 48, mrp: 25, sku: 'SC100', price: 22),
      ],
    ),
    Product(
      id: 'prod_co_chips',
      name: 'Cream & Onion Chips',
      categoryId: 'cat_chips',
      availability: Availability.inStock,
      variants: [
        Variant(variantId: 'v_co100', packLabel: '100g', packetsPerCarton: 48, mrp: 28, sku: 'CO100', price: 24),
      ],
    ),
    Product(
      id: 'prod_cashew',
      name: 'Cashew Nuts',
      categoryId: 'cat_nuts',
      availability: Availability.inStock,
      variants: [
        Variant(variantId: 'v_csh200', packLabel: '200g', packetsPerCarton: 12, mrp: 220, sku: 'CSH200', price: 180),
      ],
    ),
    Product(
      id: 'prod_kaju_katli',
      name: 'Kaju Katli',
      categoryId: 'cat_sweets',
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
      phone: '+919876500001',
      address: '12 Main Road, RS Puram', area: 'RS Puram', state: 'Tamil Nadu',
      repId: 'rep_ravi', status: RetailerStatus.active,
      createdAt: now.subtract(const Duration(days: 60)), updatedAt: now.subtract(const Duration(days: 10)),
    ),
    Retailer(
      id: 'ret_krishna', shopName: 'Krishna Supermarket', ownerName: 'Krishna R',
      phone: '+919876500002',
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
  static const repUser2 = AppUser(uid: 'uid_suresh', role: UserRole.rep, name: 'Suresh M', phone: '+919876543211', repId: 'rep_suresh');
  static const retailerUser = AppUser(uid: 'uid_lakshmi', role: UserRole.retailer, name: 'Lakshmi V', phone: '+919876500001', retailerId: 'ret_lakshmi');
  static const retailerUser2 = AppUser(uid: 'uid_krishna', role: UserRole.retailer, name: 'Krishna R', phone: '+919876500002', retailerId: 'ret_krishna');
  static const retailerUser3 = AppUser(uid: 'uid_ganesh', role: UserRole.retailer, name: 'Ganesh S', phone: '+919876500003', retailerId: 'ret_ganesh');

  static const allUsers = [ownerUser, repUser, repUser2, retailerUser, retailerUser2, retailerUser3];

  // ── User Groups (ServiceNow-style sys_user_group) ──
  static const groups = [
    UserGroup(id: 'grp_owner', name: 'Owner', description: 'Business owner with full admin access', type: 'role'),
    UserGroup(id: 'grp_sales_rep', name: 'Sales Rep', description: 'Field sales representatives managing retailers', type: 'role'),
    UserGroup(id: 'grp_retailer', name: 'Retailer', description: 'Shop owners who place wholesale orders', type: 'role'),
    UserGroup(id: 'grp_dispatch', name: 'Dispatch', description: 'Warehouse staff handling packing and dispatch', type: 'department'),
  ];

  // ── Group Memberships (ServiceNow-style sys_user_grmember) ──
  static const userGroupMembers = [
    UserGroupMember(id: 'ugm_1', userId: 'uid_owner', groupId: 'grp_owner'),
    UserGroupMember(id: 'ugm_2', userId: 'uid_owner', groupId: 'grp_dispatch'),
    UserGroupMember(id: 'ugm_3', userId: 'uid_ravi', groupId: 'grp_sales_rep'),
    UserGroupMember(id: 'ugm_4', userId: 'uid_suresh', groupId: 'grp_sales_rep'),
    UserGroupMember(id: 'ugm_5', userId: 'uid_lakshmi', groupId: 'grp_retailer'),
    UserGroupMember(id: 'ugm_6', userId: 'uid_krishna', groupId: 'grp_retailer'),
    UserGroupMember(id: 'ugm_7', userId: 'uid_ganesh', groupId: 'grp_retailer'),
  ];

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
    legalName: 'SSV Snacks',
    address: '45 Industrial Estate, Coimbatore',
    state: 'Tamil Nadu',
    invoicePrefix: 'SSV',
    minOrderValue: 500,
  );

  // ── Invoices ──
  static final invoices = [
    Invoice(
      id: 'inv_1', invoiceNo: 'SBS-2024-001', orderId: 'ord_1',
      financialYear: '2024-25', pdfUrl: '',
      issuedAt: now.subtract(const Duration(days: 6)),
      totals: const OrderTotals(subtotal: 4620, grandTotal: 4620),
    ),
    Invoice(
      id: 'inv_2', invoiceNo: 'SBS-2024-002', orderId: 'ord_2',
      financialYear: '2024-25', pdfUrl: '',
      issuedAt: now.subtract(const Duration(days: 2)),
      totals: const OrderTotals(subtotal: 3216, grandTotal: 3216),
    ),
  ];

  // ── Stock Movements ──
  static final stockMovements = [
    StockMovement(id: 'sm_1', stockKey: 'prod_mixture_v_mix200', type: MovementType.stockIn, qty: 300, reason: 'Factory batch #42', byUid: 'uid_owner', at: now.subtract(const Duration(days: 14))),
    StockMovement(id: 'sm_2', stockKey: 'prod_mixture_v_mix200', type: MovementType.reserve, qty: 60, refOrderId: 'ord_1', reason: 'Order SO-000124', byUid: 'uid_owner', at: now.subtract(const Duration(days: 7))),
    StockMovement(id: 'sm_3', stockKey: 'prod_mixture_v_mix200', type: MovementType.dispatch, qty: 60, refOrderId: 'ord_1', reason: 'Dispatched SO-000124', byUid: 'uid_owner', at: now.subtract(const Duration(days: 6, hours: 12))),
    StockMovement(id: 'sm_4', stockKey: 'prod_bhujia_v_bhu200', type: MovementType.stockIn, qty: 200, reason: 'Factory batch #43', byUid: 'uid_owner', at: now.subtract(const Duration(days: 10))),
    StockMovement(id: 'sm_5', stockKey: 'prod_peanuts_v_pnt200', type: MovementType.adjust, qty: -5, reason: 'Damaged packets removed', byUid: 'uid_owner', at: now.subtract(const Duration(days: 4))),
    StockMovement(id: 'sm_6', stockKey: 'prod_cashew_v_csh200', type: MovementType.reserve, qty: 12, refOrderId: 'ord_2', reason: 'Order SO-000125', byUid: 'uid_owner', at: now.subtract(const Duration(days: 3))),
  ];

  // ── Price History ──
  static final priceHistory = [
    PriceHistory(id: 'ph_1', productId: 'prod_mixture', variantId: 'v_mix200', oldPrice: 35, newPrice: 38, byUid: 'uid_owner', at: now.subtract(const Duration(days: 30))),
    PriceHistory(id: 'ph_2', productId: 'prod_bhujia', variantId: 'v_bhu200', oldPrice: 40, newPrice: 42, byUid: 'uid_owner', at: now.subtract(const Duration(days: 25))),
    PriceHistory(id: 'ph_3', productId: 'prod_cashew', variantId: 'v_csh200', oldPrice: 170, newPrice: 180, byUid: 'uid_owner', at: now.subtract(const Duration(days: 15))),
    PriceHistory(id: 'ph_4', productId: 'prod_salted_chips', variantId: 'v_sc100', oldPrice: 20, newPrice: 22, byUid: 'uid_owner', at: now.subtract(const Duration(days: 10))),
  ];

  // ── Orders ──
  static final orders = [
    Order(
      id: 'ord_1', orderNo: 'SO-000124', retailerId: 'ret_lakshmi',
      retailerSnapshot: const {'shopName': 'Lakshmi Stores', 'ownerName': 'Lakshmi V', 'phone': '+919876500001', 'address': '12 Main Road, RS Puram'},
      bookedBy: 'uid_lakshmi', status: OrderStatus.delivered,
      statusHistory: [
        StatusChange(status: OrderStatus.placed, at: now.subtract(const Duration(days: 7)), byUid: 'uid_lakshmi'),
        StatusChange(status: OrderStatus.confirmed, at: now.subtract(const Duration(days: 7, hours: -2)), byUid: 'uid_owner'),
        StatusChange(status: OrderStatus.packed, at: now.subtract(const Duration(days: 6, hours: 18)), byUid: 'uid_owner'),
        StatusChange(status: OrderStatus.dispatched, at: now.subtract(const Duration(days: 6, hours: 12)), byUid: 'uid_owner'),
        StatusChange(status: OrderStatus.delivered, at: now.subtract(const Duration(days: 6)), byUid: 'uid_owner'),
      ],
      items: const [
        OrderItem(productId: 'prod_mixture', variantId: 'v_mix200', name: 'Classic Mixture 200g', cartons: 2, packets: 0, qty: 60, unitPrice: 38, lineTotal: 2280),
        OrderItem(productId: 'prod_bhujia', variantId: 'v_bhu400', name: 'Aloo Bhujia 400g', cartons: 1, packets: 10, qty: 30, unitPrice: 78, lineTotal: 2340),
      ],
      totals: const OrderTotals(subtotal: 4620, grandTotal: 4620),
      createdAt: now.subtract(const Duration(days: 7)),
      updatedAt: now.subtract(const Duration(days: 6)),
    ),
    Order(
      id: 'ord_2', orderNo: 'SO-000125', retailerId: 'ret_krishna',
      retailerSnapshot: const {'shopName': 'Krishna Supermarket', 'ownerName': 'Krishna R', 'phone': '+919876500002', 'address': '45 Avinashi Road, Peelamedu'},
      bookedBy: 'uid_ravi', status: OrderStatus.dispatched,
      statusHistory: [
        StatusChange(status: OrderStatus.placed, at: now.subtract(const Duration(days: 3)), byUid: 'uid_ravi'),
        StatusChange(status: OrderStatus.confirmed, at: now.subtract(const Duration(days: 3, hours: -1)), byUid: 'uid_owner'),
        StatusChange(status: OrderStatus.packed, at: now.subtract(const Duration(days: 2, hours: 18)), byUid: 'uid_owner'),
        StatusChange(status: OrderStatus.dispatched, at: now.subtract(const Duration(days: 2, hours: 12)), byUid: 'uid_owner'),
      ],
      items: const [
        OrderItem(productId: 'prod_salted_chips', variantId: 'v_sc100', name: 'Salted Chips 100g', cartons: 1, packets: 0, qty: 48, unitPrice: 22, lineTotal: 1056),
        OrderItem(productId: 'prod_cashew', variantId: 'v_csh200', name: 'Cashew Nuts 200g', cartons: 1, packets: 0, qty: 12, unitPrice: 180, lineTotal: 2160),
      ],
      totals: const OrderTotals(subtotal: 3216, grandTotal: 3216),
      createdAt: now.subtract(const Duration(days: 3)),
      updatedAt: now.subtract(const Duration(days: 2)),
    ),
    Order(
      id: 'ord_3', orderNo: 'SO-000126', retailerId: 'ret_lakshmi',
      retailerSnapshot: const {'shopName': 'Lakshmi Stores', 'ownerName': 'Lakshmi V', 'phone': '+919876500001', 'address': '12 Main Road, RS Puram'},
      bookedBy: 'uid_lakshmi', status: OrderStatus.confirmed,
      statusHistory: [
        StatusChange(status: OrderStatus.placed, at: now.subtract(const Duration(days: 1, hours: 6)), byUid: 'uid_lakshmi'),
        StatusChange(status: OrderStatus.confirmed, at: now.subtract(const Duration(days: 1, hours: 4)), byUid: 'uid_owner'),
      ],
      items: const [
        OrderItem(productId: 'prod_co_chips', variantId: 'v_co100', name: 'Cream & Onion Chips 100g', cartons: 2, packets: 0, qty: 96, unitPrice: 24, lineTotal: 2304),
        OrderItem(productId: 'prod_peanuts', variantId: 'v_pnt200', name: 'Masala Peanuts 200g', cartons: 1, packets: 0, qty: 30, unitPrice: 35, lineTotal: 1050, shortQty: 15),
      ],
      totals: const OrderTotals(subtotal: 3354, grandTotal: 3354),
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
        OrderItem(productId: 'prod_mixture', variantId: 'v_mix200', name: 'Classic Mixture 200g', cartons: 3, packets: 0, qty: 90, unitPrice: 38, lineTotal: 3420),
      ],
      totals: const OrderTotals(subtotal: 3420, grandTotal: 3420),
      createdAt: now.subtract(const Duration(hours: 3)),
      updatedAt: now.subtract(const Duration(hours: 3)),
    ),
    Order(
      id: 'ord_5', orderNo: 'SO-000128', retailerId: 'ret_krishna',
      retailerSnapshot: const {'shopName': 'Krishna Supermarket', 'ownerName': 'Krishna R', 'phone': '+919876500002', 'address': '45 Avinashi Road, Peelamedu'},
      bookedBy: 'uid_ravi', status: OrderStatus.packed,
      statusHistory: [
        StatusChange(status: OrderStatus.placed, at: now.subtract(const Duration(days: 2)), byUid: 'uid_ravi'),
        StatusChange(status: OrderStatus.confirmed, at: now.subtract(const Duration(days: 2, hours: -2)), byUid: 'uid_owner'),
        StatusChange(status: OrderStatus.packed, at: now.subtract(const Duration(days: 1, hours: 18)), byUid: 'uid_owner'),
      ],
      items: const [
        OrderItem(productId: 'prod_bhujia', variantId: 'v_bhu200', name: 'Aloo Bhujia 200g', cartons: 2, packets: 15, qty: 75, unitPrice: 42, lineTotal: 3150),
      ],
      totals: const OrderTotals(subtotal: 3150, grandTotal: 3150),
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
        OrderItem(productId: 'prod_mixture', variantId: 'v_mix400', name: 'Classic Mixture 400g', cartons: 1, packets: 0, qty: 20, unitPrice: 72, lineTotal: 1440),
      ],
      totals: const OrderTotals(subtotal: 1440, grandTotal: 1440),
      createdAt: now.subtract(const Duration(days: 10)),
      updatedAt: now.subtract(const Duration(days: 9)),
    ),
  ];

  // ── Service Catalog Items ──
  static const catalogItems = [
    CatalogItem(
      id: 'sc_new_user',
      name: 'New User Account',
      category: 'User Management',
      description: 'Request a new user account for the system. Specify the role and details of the person who needs access.',
      icon: Icons.person_add_outlined,
      fulfillmentGroup: 'grp_owner',
      variables: [
        CatalogVariable(name: 'user_name', label: 'Full Name', type: 'text', mandatory: true),
        CatalogVariable(name: 'phone', label: 'Phone Number', type: 'text', mandatory: true),
        CatalogVariable(name: 'role', label: 'Role', type: 'dropdown', mandatory: true, choices: ['Owner', 'Sales Rep', 'Retailer']),
        CatalogVariable(name: 'justification', label: 'Justification', type: 'text'),
      ],
    ),
    CatalogItem(
      id: 'sc_new_order',
      name: 'New Order',
      category: 'Order Management',
      description: 'Submit a new wholesale order on behalf of a retailer. Order will be reviewed and confirmed by the owner.',
      icon: Icons.shopping_cart_outlined,
      fulfillmentGroup: 'grp_owner',
      variables: [
        CatalogVariable(name: 'retailer', label: 'Retailer', type: 'text', mandatory: true),
        CatalogVariable(name: 'products', label: 'Products & Quantities', type: 'text', mandatory: true),
        CatalogVariable(name: 'delivery_date', label: 'Requested Delivery Date', type: 'text'),
        CatalogVariable(name: 'notes', label: 'Special Instructions', type: 'text'),
      ],
    ),
    CatalogItem(
      id: 'sc_new_product',
      name: 'New Product',
      category: 'Catalog Management',
      description: 'Request to add a new snack product to the catalog. Include product details, pricing and variants.',
      icon: Icons.add_box_outlined,
      fulfillmentGroup: 'grp_owner',
      variables: [
        CatalogVariable(name: 'product_name', label: 'Product Name', type: 'text', mandatory: true),
        CatalogVariable(name: 'category', label: 'Category', type: 'dropdown', mandatory: true, choices: ['Namkeen', 'Chips', 'Nuts', 'Sweets']),
        CatalogVariable(name: 'variants', label: 'Variants (pack sizes)', type: 'text', mandatory: true),
        CatalogVariable(name: 'mrp', label: 'MRP per unit', type: 'text', mandatory: true),
        CatalogVariable(name: 'wholesale_price', label: 'Wholesale Price', type: 'text', mandatory: true),
      ],
    ),
    CatalogItem(
      id: 'sc_new_category',
      name: 'New Category',
      category: 'Catalog Management',
      description: 'Request to add a new product category for organizing the snack catalog.',
      icon: Icons.create_new_folder_outlined,
      fulfillmentGroup: 'grp_owner',
      approvalRequired: false,
      variables: [
        CatalogVariable(name: 'category_name', label: 'Category Name', type: 'text', mandatory: true),
        CatalogVariable(name: 'description', label: 'Description', type: 'text'),
      ],
    ),
    CatalogItem(
      id: 'sc_new_sweet',
      name: 'New Sweet Item',
      category: 'Catalog Management',
      description: 'Request to add a new sweet item such as Badusha, Laddu, Mysore Pak, Halwa, etc. to the catalog.',
      icon: Icons.cake_outlined,
      fulfillmentGroup: 'grp_owner',
      variables: [
        CatalogVariable(name: 'sweet_name', label: 'Sweet Name', type: 'text', mandatory: true),
        CatalogVariable(name: 'sweet_type', label: 'Sweet Type', type: 'dropdown', mandatory: true, choices: ['Badusha', 'Laddu', 'Mysore Pak', 'Halwa', 'Jangiri', 'Peda', 'Other']),
        CatalogVariable(name: 'variants', label: 'Pack Sizes (e.g. 250g, 500g, 1kg)', type: 'text', mandatory: true),
        CatalogVariable(name: 'mrp', label: 'MRP per pack', type: 'text', mandatory: true),
        CatalogVariable(name: 'wholesale_price', label: 'Wholesale Price per pack', type: 'text', mandatory: true),
        CatalogVariable(name: 'shelf_life', label: 'Shelf Life', type: 'text'),
        CatalogVariable(name: 'notes', label: 'Additional Notes', type: 'text'),
      ],
    ),
    CatalogItem(
      id: 'sc_new_snack',
      name: 'New Snack Item',
      category: 'Catalog Management',
      description: 'Request to add a new snack item such as Chips, Mixture, Murukku, Thattai, etc. to the catalog.',
      icon: Icons.fastfood_outlined,
      fulfillmentGroup: 'grp_owner',
      variables: [
        CatalogVariable(name: 'snack_name', label: 'Snack Name', type: 'text', mandatory: true),
        CatalogVariable(name: 'snack_type', label: 'Snack Type', type: 'dropdown', mandatory: true, choices: ['Chips', 'Mixture', 'Murukku', 'Thattai', 'Ribbon Pakoda', 'Sev', 'Other']),
        CatalogVariable(name: 'variants', label: 'Pack Sizes (e.g. 100g, 200g, 400g)', type: 'text', mandatory: true),
        CatalogVariable(name: 'mrp', label: 'MRP per pack', type: 'text', mandatory: true),
        CatalogVariable(name: 'wholesale_price', label: 'Wholesale Price per pack', type: 'text', mandatory: true),
        CatalogVariable(name: 'shelf_life', label: 'Shelf Life', type: 'text'),
        CatalogVariable(name: 'notes', label: 'Additional Notes', type: 'text'),
      ],
    ),
    CatalogItem(
      id: 'sc_new_retailer',
      name: 'New Retailer',
      category: 'People',
      description: 'Register a new retailer (shop) in the system. The sales rep will be assigned and the retailer can start placing orders.',
      icon: Icons.store_outlined,
      fulfillmentGroup: 'grp_sales_rep',
      variables: [
        CatalogVariable(name: 'shop_name', label: 'Shop Name', type: 'text', mandatory: true),
        CatalogVariable(name: 'owner_name', label: 'Owner Name', type: 'text', mandatory: true),
        CatalogVariable(name: 'phone', label: 'Phone Number', type: 'text', mandatory: true),
        CatalogVariable(name: 'address', label: 'Full Address', type: 'text', mandatory: true),
        CatalogVariable(name: 'area', label: 'Area', type: 'text', mandatory: true),
        CatalogVariable(name: 'assigned_rep', label: 'Assigned Sales Rep', type: 'dropdown', choices: ['Ravi Kumar', 'Suresh M']),
      ],
    ),
  ];

  // ── Catalog Category labels (for grouping in the catalog view) ──
  static const catalogCategories = ['User Management', 'Order Management', 'Catalog Management', 'People'];

  // ── Service Requests (REQ) ──
  static final requests = [
    ServiceRequest(
      id: 'req_1', number: 'REQ0001001',
      requestedBy: 'uid_ravi',
      description: 'New Retailer registration — Radha General Store',
      state: RequestState.closed,
      openedAt: now.subtract(const Duration(days: 5)),
      closedAt: now.subtract(const Duration(days: 3)),
    ),
    ServiceRequest(
      id: 'req_2', number: 'REQ0001002',
      requestedBy: 'uid_suresh',
      description: 'New Product — Spicy Banana Chips',
      state: RequestState.approved,
      openedAt: now.subtract(const Duration(days: 2)),
    ),
    ServiceRequest(
      id: 'req_3', number: 'REQ0001003',
      requestedBy: 'uid_lakshmi',
      description: 'New Order — 5 cartons Mixture + 3 cartons Bhujia',
      state: RequestState.open,
      openedAt: now.subtract(const Duration(hours: 6)),
    ),
    ServiceRequest(
      id: 'req_4', number: 'REQ0001004',
      requestedBy: 'uid_owner',
      description: 'New User Account — Priya S as Sales Rep',
      state: RequestState.open,
      openedAt: now.subtract(const Duration(hours: 2)),
    ),
  ];

  // ── Requested Items (RITM) ──
  static final ritms = [
    RequestedItem(
      id: 'ritm_1', number: 'RITM0001001',
      requestId: 'req_1', catalogItemId: 'sc_new_retailer',
      catalogItemName: 'New Retailer',
      state: RitmState.closedComplete,
      assignmentGroup: 'grp_sales_rep', assignedTo: 'uid_ravi',
      variables: const {
        'shop_name': 'Radha General Store',
        'owner_name': 'Radha P',
        'phone': '+919876500004',
        'address': '23 Trichy Road, Singanallur',
        'area': 'Singanallur',
        'assigned_rep': 'Suresh M',
      },
      openedAt: now.subtract(const Duration(days: 5)),
      closedAt: now.subtract(const Duration(days: 3)),
    ),
    RequestedItem(
      id: 'ritm_2', number: 'RITM0001002',
      requestId: 'req_2', catalogItemId: 'sc_new_product',
      catalogItemName: 'New Product',
      state: RitmState.workInProgress,
      assignmentGroup: 'grp_owner', assignedTo: 'uid_owner',
      variables: const {
        'product_name': 'Spicy Banana Chips',
        'category': 'Chips',
        'variants': '100g, 200g',
        'mrp': '30, 55',
        'wholesale_price': '25, 45',
      },
      openedAt: now.subtract(const Duration(days: 2)),
    ),
    RequestedItem(
      id: 'ritm_3', number: 'RITM0001003',
      requestId: 'req_3', catalogItemId: 'sc_new_order',
      catalogItemName: 'New Order',
      state: RitmState.open,
      assignmentGroup: 'grp_owner',
      variables: const {
        'retailer': 'Lakshmi Stores',
        'products': '5 cartons Classic Mixture 200g, 3 cartons Aloo Bhujia 400g',
        'delivery_date': '2024-12-20',
        'notes': 'Please deliver before 10 AM',
      },
      openedAt: now.subtract(const Duration(hours: 6)),
    ),
    RequestedItem(
      id: 'ritm_4', number: 'RITM0001004',
      requestId: 'req_4', catalogItemId: 'sc_new_user',
      catalogItemName: 'New User Account',
      state: RitmState.open,
      assignmentGroup: 'grp_owner',
      variables: const {
        'user_name': 'Priya S',
        'phone': '+919876500010',
        'role': 'Sales Rep',
        'justification': 'New hire to cover Saravanampatti area',
      },
      openedAt: now.subtract(const Duration(hours: 2)),
    ),
  ];

  // ── Service Catalog Tasks (SCTASK) ──
  static final sctasks = [
    SCTask(
      id: 'sctask_1', number: 'SCTASK0001001',
      ritmId: 'ritm_1',
      shortDescription: 'Verify retailer details and create account',
      state: SCTaskState.closedComplete,
      assignmentGroup: 'grp_sales_rep', assignedTo: 'uid_ravi',
      openedAt: now.subtract(const Duration(days: 5)),
      closedAt: now.subtract(const Duration(days: 4)),
    ),
    SCTask(
      id: 'sctask_2', number: 'SCTASK0001002',
      ritmId: 'ritm_1',
      shortDescription: 'Assign sales rep and activate retailer',
      state: SCTaskState.closedComplete,
      assignmentGroup: 'grp_owner', assignedTo: 'uid_owner',
      openedAt: now.subtract(const Duration(days: 4)),
      closedAt: now.subtract(const Duration(days: 3)),
    ),
    SCTask(
      id: 'sctask_3', number: 'SCTASK0001003',
      ritmId: 'ritm_2',
      shortDescription: 'Review product details and pricing',
      state: SCTaskState.workInProgress,
      assignmentGroup: 'grp_owner', assignedTo: 'uid_owner',
      openedAt: now.subtract(const Duration(days: 2)),
    ),
    SCTask(
      id: 'sctask_4', number: 'SCTASK0001004',
      ritmId: 'ritm_2',
      shortDescription: 'Create product variants and set initial stock',
      state: SCTaskState.open,
      assignmentGroup: 'grp_dispatch',
      openedAt: now.subtract(const Duration(days: 2)),
    ),
    SCTask(
      id: 'sctask_5', number: 'SCTASK0001005',
      ritmId: 'ritm_3',
      shortDescription: 'Review and confirm order',
      state: SCTaskState.open,
      assignmentGroup: 'grp_owner',
      openedAt: now.subtract(const Duration(hours: 6)),
    ),
    SCTask(
      id: 'sctask_6', number: 'SCTASK0001006',
      ritmId: 'ritm_4',
      shortDescription: 'Create user account and assign role',
      state: SCTaskState.open,
      assignmentGroup: 'grp_owner',
      openedAt: now.subtract(const Duration(hours: 2)),
    ),
  ];

  // ── Approvals ──
  static final approvals = [
    Approval(
      id: 'appr_1', ritmId: 'ritm_1', approver: 'uid_owner',
      state: ApprovalState.approved, comments: 'Verified. Retailer area needs coverage.',
      createdAt: now.subtract(const Duration(days: 5)),
      decidedAt: now.subtract(const Duration(days: 5, hours: -1)),
    ),
    Approval(
      id: 'appr_2', ritmId: 'ritm_2', approver: 'uid_owner',
      state: ApprovalState.approved, comments: 'Good addition to chips range.',
      createdAt: now.subtract(const Duration(days: 2)),
      decidedAt: now.subtract(const Duration(days: 2, hours: -2)),
    ),
    Approval(
      id: 'appr_3', ritmId: 'ritm_3', approver: 'uid_owner',
      state: ApprovalState.requested,
      createdAt: now.subtract(const Duration(hours: 6)),
    ),
    Approval(
      id: 'appr_4', ritmId: 'ritm_4', approver: 'uid_owner',
      state: ApprovalState.requested,
      createdAt: now.subtract(const Duration(hours: 2)),
    ),
  ];

  // ── Notifications ──
  // Retailer notifications: order lifecycle updates
  // Rep notifications: new orders from assigned retailers, delivery updates
  // Owner notifications: new orders, registration requests, low stock, daily summary
  static final notifications = [
    // ── Retailer: uid_lakshmi ──
    AppNotification(
      id: 'notif_r1',
      userId: 'uid_lakshmi',
      title: 'Welcome to SSV Snacks!',
      body: 'Your account has been approved. You can now browse our catalog and place orders.',
      type: NotificationType.welcome,
      read: true,
      createdAt: now.subtract(const Duration(days: 10)),
    ),
    AppNotification(
      id: 'notif_r2',
      userId: 'uid_lakshmi',
      title: 'Order Confirmed — ORD1001',
      body: 'Your order ORD1001 worth ₹4,620 has been confirmed by SSV Snacks. Expected delivery: 2–3 business days.',
      type: NotificationType.orderStatus,
      read: true,
      createdAt: now.subtract(const Duration(days: 4)),
      metadata: {'orderId': 'ord_1', 'orderNo': 'ORD1001', 'status': 'confirmed'},
    ),
    AppNotification(
      id: 'notif_r3',
      userId: 'uid_lakshmi',
      title: 'Order Dispatched — ORD1001',
      body: 'Your order ORD1001 has been dispatched and is on its way. Delivery expected today.',
      type: NotificationType.orderStatus,
      read: true,
      createdAt: now.subtract(const Duration(days: 3)),
      metadata: {'orderId': 'ord_1', 'orderNo': 'ORD1001', 'status': 'dispatched'},
    ),
    AppNotification(
      id: 'notif_r4',
      userId: 'uid_lakshmi',
      title: 'Order Delivered — ORD1001',
      body: 'Your order ORD1001 has been delivered successfully. Invoice SBS-2024-001 generated. Thank you for your order!',
      type: NotificationType.orderStatus,
      createdAt: now.subtract(const Duration(days: 2)),
      metadata: {'orderId': 'ord_1', 'orderNo': 'ORD1001', 'status': 'delivered'},
    ),
    // ── Retailer: uid_krishna ──
    AppNotification(
      id: 'notif_r5',
      userId: 'uid_krishna',
      title: 'Order Placed — ORD1003',
      body: 'Your order ORD1003 worth ₹2,340 has been placed successfully. We will confirm it shortly.',
      type: NotificationType.orderStatus,
      createdAt: now.subtract(const Duration(hours: 1)),
      metadata: {'orderId': 'ord_3', 'orderNo': 'ORD1003', 'status': 'placed'},
    ),
    AppNotification(
      id: 'notif_r6',
      userId: 'uid_krishna',
      title: 'Welcome to SSV Snacks!',
      body: 'Your account has been approved. You can now browse our catalog and place orders.',
      type: NotificationType.welcome,
      read: true,
      createdAt: now.subtract(const Duration(days: 7)),
    ),
    // ── Sales Rep: uid_ravi ──
    AppNotification(
      id: 'notif_rep1',
      userId: 'uid_ravi',
      title: 'New Order from Lakshmi Stores',
      body: 'Lakshmi Stores placed order ORD1001 worth ₹4,620. Review and process the order.',
      type: NotificationType.newOrder,
      read: true,
      createdAt: now.subtract(const Duration(days: 5)),
      metadata: {'orderId': 'ord_1', 'orderNo': 'ORD1001'},
    ),
    AppNotification(
      id: 'notif_rep2',
      userId: 'uid_ravi',
      title: 'Order Delivered — ORD1001',
      body: 'Order ORD1001 for Lakshmi Stores has been marked as delivered.',
      type: NotificationType.orderStatus,
      read: true,
      createdAt: now.subtract(const Duration(days: 2)),
      metadata: {'orderId': 'ord_1', 'orderNo': 'ORD1001', 'status': 'delivered'},
    ),
    AppNotification(
      id: 'notif_rep3',
      userId: 'uid_ravi',
      title: 'New Order from Krishna Traders',
      body: 'Krishna Traders placed order ORD1003 worth ₹2,340. Review and process the order.',
      type: NotificationType.newOrder,
      createdAt: now.subtract(const Duration(hours: 1)),
      metadata: {'orderId': 'ord_3', 'orderNo': 'ORD1003'},
    ),
    AppNotification(
      id: 'notif_rep4',
      userId: 'uid_ravi',
      title: 'Task Assigned — SCTASK0001001',
      body: 'You have been assigned catalog task SCTASK0001001: "Verify stock and pack order". Please start work.',
      type: NotificationType.general,
      createdAt: now.subtract(const Duration(hours: 4)),
    ),
    // ── Owner: uid_owner ──
    AppNotification(
      id: 'notif_o1',
      userId: 'uid_owner',
      title: 'New Order — ORD1001',
      body: 'Lakshmi Stores placed a new order ORD1001 worth ₹4,620. 3 items ordered.',
      type: NotificationType.newOrder,
      read: true,
      createdAt: now.subtract(const Duration(days: 5)),
      metadata: {'orderId': 'ord_1', 'orderNo': 'ORD1001'},
    ),
    AppNotification(
      id: 'notif_o2',
      userId: 'uid_owner',
      title: 'New Order — ORD1002',
      body: 'Murugan Stores placed a new order ORD1002 worth ₹3,216. 2 items ordered.',
      type: NotificationType.newOrder,
      read: true,
      createdAt: now.subtract(const Duration(days: 3)),
      metadata: {'orderId': 'ord_2', 'orderNo': 'ORD1002'},
    ),
    AppNotification(
      id: 'notif_o3',
      userId: 'uid_owner',
      title: 'New Order — ORD1003',
      body: 'Krishna Traders placed a new order ORD1003 worth ₹2,340. 2 items ordered.',
      type: NotificationType.newOrder,
      createdAt: now.subtract(const Duration(hours: 1)),
      metadata: {'orderId': 'ord_3', 'orderNo': 'ORD1003'},
    ),
    AppNotification(
      id: 'notif_o4',
      userId: 'uid_owner',
      title: 'New Registration Request',
      body: 'A new retailer "Priya Textiles & Snacks" (Priya M, T. Nagar) has requested access. Please review and approve/reject.',
      type: NotificationType.registrationRequest,
      createdAt: now.subtract(const Duration(hours: 3)),
      metadata: {'registrationId': 'reg_1'},
    ),
    AppNotification(
      id: 'notif_o5',
      userId: 'uid_owner',
      title: 'Low Stock Alert — Masala Peanuts',
      body: 'Masala Peanuts (200g) stock is running low. Current level: 50 packets. Consider restocking.',
      type: NotificationType.general,
      createdAt: now.subtract(const Duration(hours: 6)),
    ),
    AppNotification(
      id: 'notif_o6',
      userId: 'uid_owner',
      title: 'Invoice Generated — SBS-2024-001',
      body: 'Invoice SBS-2024-001 generated for order ORD1001 (Lakshmi Stores). Grand total: ₹4,620.',
      type: NotificationType.general,
      read: true,
      createdAt: now.subtract(const Duration(days: 2)),
    ),
    AppNotification(
      id: 'notif_o7',
      userId: 'uid_owner',
      title: 'Approval Pending — RITM0001003',
      body: 'Request RITM0001003 "New Product Request — Pepper Cashew" needs your approval.',
      type: NotificationType.general,
      createdAt: now.subtract(const Duration(hours: 2)),
    ),
  ];

  // ── Registration Requests ──
  static final registrationRequests = [
    RegistrationRequest(
      id: 'reg_1',
      name: 'Priya M',
      phone: '+919876500010',
      shopName: 'Priya Textiles & Snacks',
      address: '45, Main Bazaar Road',
      area: 'T. Nagar',
      state: 'Tamil Nadu',
      status: RegistrationStatus.pending,
      createdAt: now.subtract(const Duration(hours: 3)),
    ),
    RegistrationRequest(
      id: 'reg_2',
      name: 'Suresh K',
      phone: '+919876500011',
      shopName: 'Suresh Supermart',
      address: '12, Station Road',
      area: 'Anna Nagar',
      state: 'Tamil Nadu',
      status: RegistrationStatus.approved,
      createdAt: now.subtract(const Duration(days: 7)),
      decidedAt: now.subtract(const Duration(days: 6)),
      decisionNote: 'Area coverage needed.',
    ),
  ];
}
