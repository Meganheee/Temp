import { randomUUID } from "node:crypto";
import { SEED_PLAN, type SeedNode } from "../data/seed-plan";
import { sql } from "./db";
import { hkToday, recentDates } from "./hk-date";

export type Goal = {
  id: string;
  owner_key: string;
  parent_id: string | null;
  title: string;
  notes: string;
  kind: "phase" | "milestone" | "task" | "habit";
  status: "active" | "done" | "archived";
  sort_order: number;
  due_label: string;
  created_at: string;
};

export type GoalTree = Goal & {
  children: GoalTree[];
  checked_today?: boolean;
};

async function insertSeedNode(
  ownerKey: string,
  node: SeedNode,
  parentId: string | null,
  sortOrder: number,
): Promise<void> {
  const id = randomUUID();
  await sql(
    `insert into goals (id, owner_key, parent_id, title, notes, kind, sort_order, due_label)
     values ($1, $2, $3, $4, $5, $6, $7, $8)`,
    [
      id,
      ownerKey,
      parentId,
      node.title,
      node.notes ?? "",
      node.kind,
      sortOrder,
      node.due_label ?? "",
    ],
  );
  const kids = node.children ?? [];
  for (let i = 0; i < kids.length; i += 1) {
    await insertSeedNode(ownerKey, kids[i], id, i);
  }
}

export async function ensureSeeded(ownerKey: string): Promise<void> {
  const existing = await sql<{ seeded: boolean }>(
    "select seeded from profiles where owner_key = $1",
    [ownerKey],
  );
  if (existing[0]?.seeded) return;

  const count = await sql<{ c: number }>(
    "select count(*)::int as c from goals where owner_key = $1",
    [ownerKey],
  );
  if ((count[0]?.c ?? 0) === 0) {
    for (let i = 0; i < SEED_PLAN.length; i += 1) {
      await insertSeedNode(ownerKey, SEED_PLAN[i], null, i);
    }
  }
  await sql(
    `insert into profiles (owner_key, seeded) values ($1, true)
     on conflict (owner_key) do update set seeded = true`,
    [ownerKey],
  );
}

export async function listGoals(ownerKey: string): Promise<Goal[]> {
  return sql<Goal>(
    `select id, owner_key, parent_id, title, notes, kind, status, sort_order, due_label,
            created_at::text
     from goals
     where owner_key = $1 and status <> 'archived'
     order by sort_order asc, created_at asc`,
    [ownerKey],
  );
}

export function buildTree(goals: Goal[]): GoalTree[] {
  const map = new Map<string, GoalTree>();
  for (const g of goals) {
    map.set(g.id, { ...g, children: [] });
  }
  const roots: GoalTree[] = [];
  for (const g of goals) {
    const node = map.get(g.id)!;
    if (g.parent_id && map.has(g.parent_id)) {
      map.get(g.parent_id)!.children.push(node);
    } else {
      roots.push(node);
    }
  }
  return roots;
}

export async function todayHabits(ownerKey: string, date = hkToday()) {
  const habits = await sql<Goal>(
    `select id, owner_key, parent_id, title, notes, kind, status, sort_order, due_label,
            created_at::text
     from goals
     where owner_key = $1 and kind = 'habit' and status = 'active'
     order by sort_order asc, created_at asc`,
    [ownerKey],
  );
  const checks = await sql<{ goal_id: string; done: boolean }>(
    `select goal_id, done from checkins
     where owner_key = $1 and check_date = $2::date`,
    [ownerKey, date],
  );
  const map = new Map(checks.map((c) => [c.goal_id, c.done]));
  return habits.map((h) => ({ ...h, checked_today: map.get(h.id) === true }));
}

export async function toggleCheckin(
  ownerKey: string,
  goalId: string,
  date = hkToday(),
): Promise<boolean> {
  const owned = await sql<{ id: string }>(
    `select id from goals where id = $1 and owner_key = $2 and kind = 'habit'`,
    [goalId, ownerKey],
  );
  if (!owned[0]) throw new Error("habit_not_found");

  const existing = await sql<{ id: string; done: boolean }>(
    `select id, done from checkins
     where owner_key = $1 and goal_id = $2 and check_date = $3::date`,
    [ownerKey, goalId, date],
  );
  if (!existing[0]) {
    await sql(
      `insert into checkins (id, owner_key, goal_id, check_date, done)
       values ($1, $2, $3, $4::date, true)`,
      [randomUUID(), ownerKey, goalId, date],
    );
    return true;
  }
  const next = !existing[0].done;
  await sql(`update checkins set done = $1 where id = $2 and owner_key = $3`, [
    next,
    existing[0].id,
    ownerKey,
  ]);
  return next;
}

export async function setGoalStatus(
  ownerKey: string,
  goalId: string,
  status: "active" | "done" | "archived",
): Promise<void> {
  const result = await sql(
    `update goals set status = $1 where id = $2 and owner_key = $3 returning id`,
    [status, goalId, ownerKey],
  );
  if (!result[0]) throw new Error("goal_not_found");
}

export async function addGoal(
  ownerKey: string,
  input: {
    title: string;
    kind: Goal["kind"];
    parent_id?: string | null;
    notes?: string;
    due_label?: string;
  },
): Promise<Goal> {
  const title = input.title.trim();
  if (!title) throw new Error("title_required");
  if (input.parent_id) {
    const parent = await sql<{ id: string }>(
      `select id from goals where id = $1 and owner_key = $2`,
      [input.parent_id, ownerKey],
    );
    if (!parent[0]) throw new Error("parent_not_found");
  }
  const sortRows = await sql<{ m: number }>(
    `select coalesce(max(sort_order), -1)::int + 1 as m
     from goals where owner_key = $1 and parent_id is not distinct from $2`,
    [ownerKey, input.parent_id ?? null],
  );
  const id = randomUUID();
  await sql(
    `insert into goals (id, owner_key, parent_id, title, notes, kind, sort_order, due_label)
     values ($1, $2, $3, $4, $5, $6, $7, $8)`,
    [
      id,
      ownerKey,
      input.parent_id ?? null,
      title,
      input.notes?.trim() ?? "",
      input.kind,
      sortRows[0]?.m ?? 0,
      input.due_label?.trim() ?? "",
    ],
  );
  const rows = await sql<Goal>(
    `select id, owner_key, parent_id, title, notes, kind, status, sort_order, due_label,
            created_at::text
     from goals where id = $1 and owner_key = $2`,
    [id, ownerKey],
  );
  return rows[0];
}

export async function streakStats(ownerKey: string) {
  const dates = recentDates(28);
  const rows = await sql<{ check_date: string; c: number }>(
    `select check_date::text as check_date, count(*)::int as c
     from checkins
     where owner_key = $1 and done = true and check_date >= $2::date
     group by check_date
     order by check_date asc`,
    [ownerKey, dates[0]],
  );
  const byDate = new Map(rows.map((r) => [r.check_date.slice(0, 10), r.c]));
  const habitCount = await sql<{ c: number }>(
    `select count(*)::int as c from goals
     where owner_key = $1 and kind = 'habit' and status = 'active'`,
    [ownerKey],
  );
  const totalHabits = habitCount[0]?.c ?? 0;
  const today = hkToday();
  let streak = 0;
  for (let i = dates.length - 1; i >= 0; i -= 1) {
    const d = dates[i];
    const c = byDate.get(d) ?? 0;
    if (totalHabits === 0) break;
    if (c > 0) streak += 1;
    else if (d !== today) break;
    else break;
  }
  // streak: consecutive days ending today or yesterday with at least 1 checkin
  streak = 0;
  const ordered = [...dates].reverse();
  for (const d of ordered) {
    const c = byDate.get(d) ?? 0;
    if (c > 0) streak += 1;
    else if (d === today) continue;
    else break;
  }
  const doneTasks = await sql<{ c: number }>(
    `select count(*)::int as c from goals
     where owner_key = $1 and kind in ('task','milestone') and status = 'done'`,
    [ownerKey],
  );
  const openTasks = await sql<{ c: number }>(
    `select count(*)::int as c from goals
     where owner_key = $1 and kind in ('task','milestone') and status = 'active'`,
    [ownerKey],
  );
  return {
    streak,
    totalHabits,
    checkedToday: byDate.get(today) ?? 0,
    doneTasks: doneTasks[0]?.c ?? 0,
    openTasks: openTasks[0]?.c ?? 0,
    heat: dates.map((d) => ({ date: d, count: byDate.get(d) ?? 0 })),
  };
}
