import { demoDate, seed, type Lease, type Property, type Unit, type Workspace } from "./data";
import { workspaceStorageKey } from "./onboarding";

import { assertProperty } from "./verification-data";

export const tenantInvitesKey = "rentwealth-tenant-invites-v1";
export const activeTenantKey = "rentwealth-active-tenant-v1";
export type DemoInvite = { token: string; workspaceId: string; leaseId: string; status: "pending" | "accepted" | "revoked"; expiresAt: string; acceptedAt?: string };
export type InviteResult = { ok: true; invite: DemoInvite; workspace: Workspace; lease: Lease; unit: Unit; property: Property } | { ok: false; message: string };

export function demoWorkspaces(): Workspace[] {
  const saved = localStorage.getItem(workspaceStorageKey);
  const parsed = saved ? JSON.parse(saved) : seed();
  return Array.isArray(parsed) && parsed.length && parsed.every(w => w && Array.isArray(w.leases) && Array.isArray(w.units) && Array.isArray(w.properties)) ? parsed : seed();
}
function invites(): Record<string, DemoInvite> {
  const parsed = JSON.parse(localStorage.getItem(tenantInvitesKey) || "{}");
  return parsed && typeof parsed === "object" && !Array.isArray(parsed) ? parsed : {};
}
export function createDemoInvitation(workspace: Workspace, lease: Lease): string {
  const propertyId = workspace.units.find(u=>u.id===lease.unit)?.property || "";
  assertProperty(workspace, propertyId);
  const token = `rw-invite-${crypto.randomUUID()}`;
  const record: DemoInvite = { token, workspaceId: workspace.id, leaseId: lease.id, status: "pending", expiresAt: new Date(Date.now() + 7 * 86400000).toISOString() };
  localStorage.setItem(tenantInvitesKey, JSON.stringify({ ...invites(), [token]: record }));
  return `${location.origin}/invite/?token=${encodeURIComponent(token)}`;
}

// Known synthetic invitation fixtures for the screen library. These are not real access tokens.
export function resolveDemoInvitation(token: string, workspaces = demoWorkspaces()): InviteResult {
  if (!token) return { ok: false, message: "This invitation link is incomplete. Ask your landlord for a new invitation." };
  const records = invites();
  if (!records[token] && ["demo-b04", "demo-a02", "demo-expired", "demo-revoked"].includes(token)) {
    records[token] = { token, workspaceId: "urban", leaseId: token === "demo-a02" ? "RF-1002" : "RF-1001", status: token === "demo-revoked" ? "revoked" : "pending", expiresAt: new Date(Date.now() + (token === "demo-expired" ? -1 : 7) * 86400000).toISOString() };
    localStorage.setItem(tenantInvitesKey, JSON.stringify(records));
  }
  const invite = records[token];
  if (!invite) return { ok: false, message: "This invitation is unavailable. Ask your landlord to check the link or send a new one." };
  if (invite.status === "revoked") return { ok: false, message: "Your landlord has withdrawn this invitation. Contact them for a new link." };
  if (invite.status !== "accepted" && (!Number.isFinite(Date.parse(invite.expiresAt)) || Date.parse(invite.expiresAt) <= Date.now())) return { ok: false, message: "This invitation has expired. Ask your landlord for a fresh invitation." };
  const workspace = workspaces.find(w => w.id === invite.workspaceId);
  const lease = workspace?.leases.find(l => l.id === invite.leaseId);
  const unit = workspace?.units.find(u => u.id === lease?.unit);
  const property = workspace?.properties.find(p => p.id === unit?.property);
  if (!workspace || !lease || !unit || !property || (lease.end && lease.end < demoDate)) return { ok: false, message: "This home is no longer available through this invitation. Contact your landlord." };
  return { ok: true, invite, workspace, lease, unit, property };
}
export function acceptDemoInvitation(token: string): string {
  const result = resolveDemoInvitation(token);
  if (!result.ok) throw new Error(result.message);
  if (result.invite.status !== "accepted") assertProperty(result.workspace, result.property.id);
  const records = invites();
  records[token] = { ...result.invite, status: "accepted", acceptedAt: result.invite.acceptedAt || new Date().toISOString() };
  localStorage.setItem(tenantInvitesKey, JSON.stringify(records));
  localStorage.setItem(activeTenantKey, token);
  return `/?portal=${encodeURIComponent(token)}`;
}
