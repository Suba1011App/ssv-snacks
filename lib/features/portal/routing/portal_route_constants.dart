abstract final class PortalRoutes {
  static const portal = '/portal';
  static const dashboard = '/portal/dashboard';

  // Order Management
  static const orders = '/portal/orders';
  static const orderDetail = '/portal/orders/:id';
  static const dispatch = '/portal/dispatch';
  static const invoices = '/portal/invoices';
  static const invoiceDetail = '/portal/invoices/:id';

  // Catalog
  static const products = '/portal/products';
  static const productDetail = '/portal/products/:id';
  static const categories = '/portal/categories';
  static const categoryDetail = '/portal/categories/:id';
  static const priceHistory = '/portal/price-history';
  static const priceHistoryDetail = '/portal/price-history/:id';

  // Inventory
  static const stock = '/portal/stock';
  static const stockDetail = '/portal/stock/:id';
  static const stockMovements = '/portal/stock-movements';
  static const stockMovementDetail = '/portal/stock-movements/:id';

  // People
  static const retailers = '/portal/retailers';
  static const retailerDetail = '/portal/retailers/:id';
  static const reps = '/portal/reps';
  static const repDetail = '/portal/reps/:id';

  // User Administration
  static const users = '/portal/users';
  static const userDetail = '/portal/users/:id';
  static const groups = '/portal/groups';
  static const groupDetail = '/portal/groups/:id';

  // Service Catalog
  static const catalog = '/portal/catalog';
  static const catalogItemSubmit = '/portal/catalog/:id';

  // Request Management
  static const requests = '/portal/requests';
  static const requestDetail = '/portal/requests/:id';
  static const ritms = '/portal/ritms';
  static const ritmDetail = '/portal/ritms/:id';
  static const sctasks = '/portal/sctasks';
  static const sctaskDetail = '/portal/sctasks/:id';
  static const approvals = '/portal/approvals';
  static const approvalDetail = '/portal/approvals/:id';

  // Registration
  static const registrations = '/portal/registrations';

  // Notifications (portal)
  static const notifications = '/portal/notifications';

  // System
  static const settings = '/portal/settings';
  static const reports = '/portal/reports';
}
