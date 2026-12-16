import { seed, uid, type Workspace } from "./data";

export const workspaceStorageKey = "rentwealth-pilot-screens-v1";
export const activeWorkspaceKey = "rentwealth-active-workspace-v1";
export const workspaceOwnersKey = "rentwealth-workspace-owners-v1";

export function emptyWorkspace(name: string, id = uid("RW-WS")): Workspace {
  const firstName = name.trim().split(/\s+/)[0] || "My";
  return {
    id, name: `${firstName}’s workspace`, properties: [], units: [], leases: [],
    charges: [], payments: [], activity: ["Demo workspace created."],
    settings: { dueDay: 5, method: "M-Pesa", account: "Not configured", allocation: "Selected charge", reminders: false, plan: "Starter" },
  };
}

// Prototype only: persist workspace state and a display name, never credentials.
export function createDemoWorkspace(name: string): string {
  const saved = localStorage.getItem(workspaceStorageKey);
  const parsed = saved ? JSON.parse(saved) : seed();
  const workspaces: Workspace[] = Array.isArray(parsed) && parsed.every(w =>
    w && Array.isArray(w.properties) && Array.isArray(w.units) && Array.isArray(w.leases) && Array.isArray(w.payments),
  ) ? parsed : seed();
  const workspace = emptyWorkspace(name);
  const savedOwners = JSON.parse(localStorage.getItem(workspaceOwnersKey) || "{}");
  const owners = savedOwners && typeof savedOwners === "object" && !Array.isArray(savedOwners) ? savedOwners : {};
  localStorage.setItem(workspaceOwnersKey, JSON.stringify({ ...owners, [workspace.id]: name }));
  localStorage.setItem(workspaceStorageKey, JSON.stringify([...workspaces, workspace]));
  localStorage.setItem(activeWorkspaceKey, workspace.id);
  localStorage.removeItem("rentwealth-active-tenant-v1");
  return workspace.id;
}
