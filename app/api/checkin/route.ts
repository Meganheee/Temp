import { requireIdentity } from "../../../cursor/identity";
import { toggleCheckin } from "../../../lib/goals";
import { hkToday } from "../../../lib/hk-date";
import { ownerKey } from "../../../lib/owner";

export const dynamic = "force-dynamic";

export async function POST(request: Request) {
  const identity = await requireIdentity(request);
  if (identity instanceof Response) return identity;
  if (identity.kind === "key") {
    return Response.json({ error: "person_only" }, { status: 403 });
  }

  const body = (await request.json().catch(() => null)) as { goalId?: string } | null;
  if (!body?.goalId) {
    return Response.json({ error: "goalId_required" }, { status: 400 });
  }

  try {
    const done = await toggleCheckin(ownerKey(identity), body.goalId, hkToday());
    return Response.json(
      { done, date: hkToday() },
      { headers: { "cache-control": "private, no-store" } },
    );
  } catch {
    return Response.json({ error: "habit_not_found" }, { status: 404 });
  }
}
