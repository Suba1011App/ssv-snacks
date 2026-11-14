import { onCall, HttpsError } from "firebase-functions/v2/https";
import { getAuth } from "firebase-admin/auth";

interface SetRoleData {
  uid: string;
  role: "owner" | "rep" | "retailer";
  repId?: string;
  retailerId?: string;
}

export const setUserRole = onCall<SetRoleData>(async (request) => {
  const callerUid = request.auth?.uid;
  if (!callerUid) {
    throw new HttpsError("unauthenticated", "Must be signed in.");
  }

  const callerToken = request.auth?.token;
  if (callerToken?.role !== "owner") {
    throw new HttpsError("permission-denied", "Only the owner can set roles.");
  }

  const { uid, role, repId, retailerId } = request.data;
  if (!uid || !role) {
    throw new HttpsError("invalid-argument", "uid and role are required.");
  }

  if (!["owner", "rep", "retailer"].includes(role)) {
    throw new HttpsError("invalid-argument", "Invalid role.");
  }

  const claims: Record<string, string> = { role };
  if (role === "rep" && repId) {
    claims.repId = repId;
  }
  if (role === "retailer" && retailerId) {
    claims.retailerId = retailerId;
  }

  await getAuth().setCustomUserClaims(uid, claims);

  return { success: true };
});
