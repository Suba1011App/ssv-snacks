import { initializeApp } from "firebase-admin/app";

initializeApp();

export { setUserRole } from "./setUserRole";
export { onOrderCreated } from "./onOrderCreated";
export { onOrderUpdated } from "./onOrderUpdated";
export { onPriceChange } from "./onPriceChange";
export { syncAvailability } from "./syncAvailability";
