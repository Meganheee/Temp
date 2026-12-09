import { requireIdentity } from "../../../cursor/identity";
import { ensureSeeded, listGoals, buildTree, todayHabits, streakStats } from "../../../lib/goals";
import { hkDateLabel, hkToday } from "../../../lib/hk-date";
import { ownerKey } from "../../../lib/owner";

export const dynamic = "force-dynamic";

export async function GET(request: Request) {
  const identity = await requireIdentity(request);
  if (identity instanceof Response) return identity;
  if (identity.kind === "key") {
    return Response.json({ error: "person_only" }, { status: 403 });
  }

  const key = ownerKey(identity);
  await ensureSeeded(key);
  const [goals, habits, stats] = await Promise.all([
    listGoals(key),
    todayHabits(key),
    streakStats(key),
  ]);
  const today = hkToday();

  return Response.json(
    {
      viewer: { name: identity.name || "你", simulated: identity.simulated === true },
      today,
      todayLabel: hkDateLabel(today),
      habits,
      tree: buildTree(goals),
      stats,
    },
    { headers: { "cache-control": "private, no-store" } },
  );
}
