import { requireIdentity } from "../../../cursor/identity";
import { addGoal, setGoalStatus, type Goal } from "../../../lib/goals";
import { ownerKey } from "../../../lib/owner";

export const dynamic = "force-dynamic";

export async function POST(request: Request) {
  const identity = await requireIdentity(request);
  if (identity instanceof Response) return identity;
  if (identity.kind === "key") {
    return Response.json({ error: "person_only" }, { status: 403 });
  }

  const body = (await request.json().catch(() => null)) as {
    title?: string;
    kind?: Goal["kind"];
    parent_id?: string | null;
    notes?: string;
    due_label?: string;
  } | null;

  if (!body?.title?.trim() || !body.kind) {
    return Response.json({ error: "invalid_body" }, { status: 400 });
  }
  if (!["phase", "milestone", "task", "habit"].includes(body.kind)) {
    return Response.json({ error: "invalid_kind" }, { status: 400 });
  }

  try {
    const goal = await addGoal(ownerKey(identity), {
      title: body.title,
      kind: body.kind,
      parent_id: body.parent_id ?? null,
      notes: body.notes,
      due_label: body.due_label,
    });
    return Response.json(goal, {
      status: 201,
      headers: { "cache-control": "private, no-store" },
    });
  } catch (error) {
    const message = error instanceof Error ? error.message : "error";
    const status = message === "parent_not_found" ? 404 : 400;
    return Response.json({ error: message }, { status });
  }
}

export async function PATCH(request: Request) {
  const identity = await requireIdentity(request);
  if (identity instanceof Response) return identity;
  if (identity.kind === "key") {
    return Response.json({ error: "person_only" }, { status: 403 });
  }

  const body = (await request.json().catch(() => null)) as {
    id?: string;
    status?: "active" | "done" | "archived";
  } | null;

  if (!body?.id || !body.status || !["active", "done", "archived"].includes(body.status)) {
    return Response.json({ error: "invalid_body" }, { status: 400 });
  }

  try {
    await setGoalStatus(ownerKey(identity), body.id, body.status);
    return Response.json(
      { ok: true },
      { headers: { "cache-control": "private, no-store" } },
    );
  } catch {
    return Response.json({ error: "goal_not_found" }, { status: 404 });
  }
}
