// ════════════════════════════════════════════════════════════
//  APP LABELS — Edit this file to rename any field in the app
// ════════════════════════════════════════════════════════════
//
//  Every user-visible text in the app comes from this file.
//  To change a field name, simply edit the string value here
//  and hot-reload — the change shows everywhere instantly.
//

abstract final class AppLabels {
  // ── App Identity ──
  static const appName = 'Snacks Wholesale';
  static const appTagline = 'Wholesale Ordering Platform';
  static const businessName = 'Sri Balaji Snacks';

  // ── Role Names ──
  static const roleOwner = 'Owner';
  static const roleRep = 'Sales Rep';
  static const roleRetailer = 'Retailer';

  // ── Navigation / Tab Names ──
  static const navHome = 'Home';
  static const navCatalog = 'Catalog';
  static const navCart = 'Cart';
  static const navOrders = 'Orders';
  static const navProfile = 'Profile';
  static const navRetailers = 'Retailers';
  static const navDashboard = 'Dashboard';
  static const navProducts = 'Products';
  static const navPrices = 'Prices';
  static const navStock = 'Stock';
  static const navReps = 'Reps';
  static const navDispatch = 'Dispatch';
  static const navReports = 'Reports';
  static const navSettings = 'Settings';

  // ── Auth Screens ──
  static const loginTitle = 'Sign In';
  static const signupTitle = 'Create Account';
  static const phoneLabel = 'Phone Number';
  static const nameLabel = 'Full Name';
  static const passwordLabel = 'Password';
  static const loginButton = 'Sign In';
  static const signupButton = 'Create Account';
  static const signOutButton = 'Sign Out';
  static const waitingApprovalTitle = 'Waiting for Approval';
  static const waitingApprovalMessage = 'Your account is pending approval from the admin.';

  // ── Retailer / Shop Fields ──
  static const shopName = 'Shop Name';
  static const ownerName = 'Owner Name';
  static const phone = 'Phone';
  static const address = 'Address';
  static const area = 'Area';
  static const state = 'State';
  static const retailerStatus = 'Status';

  // ── Product Fields ──
  static const productName = 'Product Name';
  static const category = 'Category';
  static const variant = 'Variant';
  static const packLabel = 'Pack Size';
  static const price = 'Price';
  static const mrp = 'MRP';
  static const sku = 'SKU';
  static const packetsPerCarton = 'Packets per Carton';
  static const availability = 'Availability';
  static const inStock = 'In Stock';
  static const lowStock = 'Low Stock';
  static const outOfStock = 'Out of Stock';

  // ── Quantity / Cart ──
  static const cartons = 'Cartons';
  static const packets = 'Packets';
  static const totalQuantity = 'Total';
  static const addToCart = 'Add';
  static const cartEmpty = 'Your cart is empty';
  static const cartEmptyHint = 'Browse the catalog to add products';
  static const placeOrder = 'Place Order';
  static const minOrderMessage = 'Minimum order value';

  // ── Order Fields ──
  static const orderNo = 'Order No';
  static const orderDate = 'Order Date';
  static const orderItems = 'Items';
  static const orderTotal = 'Total';
  static const subtotal = 'Subtotal';
  static const roundOff = 'Round Off';
  static const grandTotal = 'Grand Total';
  static const shortQuantity = 'Short Quantity';
  static const cancelReason = 'Cancel Reason';

  // ── Order Statuses ──
  static const statusPlaced = 'Placed';
  static const statusConfirmed = 'Confirmed';
  static const statusPacked = 'Packed';
  static const statusDispatched = 'Dispatched';
  static const statusDelivered = 'Delivered';
  static const statusCancelled = 'Cancelled';

  // ── Stock Fields ──
  static const onHand = 'On Hand';
  static const reserved = 'Reserved';
  static const available = 'Available';
  static const lowStockLevel = 'Low Stock Level';
  static const stockStatus = 'Status';

  // ── Admin Dashboard ──
  static const dashboardTitle = 'Dashboard';
  static const totalOrders = 'Total Orders';
  static const totalRevenue = 'Revenue';
  static const pendingOrders = 'Pending';
  static const activeRetailers = 'Retailers';
  static const recentOrders = 'Recent Orders';
  static const todayOrders = "Today's Orders";
  static const todayValue = "Today's Value";
  static const lowStockCount = 'Low Stock';
  static const needsAttention = 'Needs Attention';
  static const ordersToConfirm = 'Orders to confirm';
  static const retailerSignups = 'Retailer sign-ups';

  // ── Rep Fields ──
  static const repName = 'Rep Name';
  static const assignedRetailers = 'Assigned Retailers';
  static const myRetailers = 'My Retailers';

  // ── Dispatch ──
  static const markPacked = 'Mark Packed';
  static const markDispatched = 'Mark Dispatched';
  static const noDispatchOrders = 'No orders ready for dispatch';

  // ── Settings ──
  static const businessDetails = 'Business Details';
  static const legalName = 'Legal Name';
  static const invoicePrefix = 'Invoice Prefix';
  static const minOrderValue = 'Min Order Value';
  static const appSettings = 'App Settings';
  static const allowSelfRegistration = 'Allow self-registration';
  static const selfRegistrationHint = 'Let retailers sign up without approval';
  static const autoConfirmOrders = 'Auto-confirm orders';
  static const autoConfirmHint = 'Skip manual confirmation step';
  static const lowStockAlerts = 'Low stock alerts';
  static const lowStockAlertsHint = 'Send notifications when stock is low';

  // ── Profile ──
  static const language = 'Language';
  static const darkMode = 'Dark Mode';
  static const appVersion = 'App Version';
  static const versionNumber = '1.0.0';

  // ── Search ──
  static const searchProducts = 'Search products...';
  static const noProductsFound = 'No products found';
  static const noOrders = 'No orders';
  static const noRetailers = 'No retailers';

  // ── Actions ──
  static const approve = 'Approve';
  static const reject = 'Reject';
  static const reorderLastOrder = 'Reorder Last Order';
  static const reorderHint = "Copy your last order into the cart at today's prices";
  static const switchRole = 'Switch Role';
  static const timeline = 'Timeline';

  // ── Currency ──
  static const currencySymbol = '₹';
  static const pricePerPacket = '/pkt';
  static const pricePerCarton = '/ctn';

  // ── Misc ──
  static const allCategories = 'All';
  static const active = 'ACTIVE';
  static const inactive = 'INACTIVE';
  static const pending = 'PENDING';
  static const english = 'English';
  static const adminPanel = 'Admin Panel';
  static const welcomePrefix = 'Welcome';
  static const helloPrefix = 'Hello';

  // ── Order Status Map (used by status badge widget) ──
  static const orderStatusLabels = {
    'placed': statusPlaced,
    'confirmed': statusConfirmed,
    'packed': statusPacked,
    'dispatched': statusDispatched,
    'delivered': statusDelivered,
    'cancelled': statusCancelled,
  };
}
