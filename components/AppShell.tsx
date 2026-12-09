"use client";

import { FormEvent, useCallback, useEffect, useMemo, useState } from "react";

type GoalKind = "phase" | "milestone" | "task" | "habit";

type GoalNode = {
  id: string;
  title: string;
  notes: string;
  kind: GoalKind;
  status: "active" | "done" | "archived";
  due_label: string;
  children: GoalNode[];
  checked_today?: boolean;
};

type Habit = GoalNode & { checked_today: boolean };

type Bootstrap = {
  viewer: { name: string; simulated: boolean };
  today: string;
  todayLabel: string;
  habits: Habit[];
  tree: GoalNode[];
  stats: {
    streak: number;
    totalHabits: number;
    checkedToday: number;
    doneTasks: number;
    openTasks: number;
    heat: { date: string; count: number }[];
  };
};

const kindLabel: Record<GoalKind, string> = {
  phase: "阶段",
  milestone: "里程碑",
  task: "小目标",
  habit: "习惯",
};

export function AppShell() {
  const [data, setData] = useState<Bootstrap | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);
  const [tab, setTab] = useState<"today" | "goals">("today");
  const [busyId, setBusyId] = useState<string | null>(null);
  const [parentId, setParentId] = useState<string>("");
  const [title, setTitle] = useState("");
  const [kind, setKind] = useState<GoalKind>("task");
  const [notes, setNotes] = useState("");
  const [expanded, setExpanded] = useState<Record<string, boolean>>({});

  const reload = useCallback(async () => {
    setError(null);
    const res = await fetch("/api/bootstrap", { cache: "no-store" });
    if (!res.ok) {
      setError(res.status === 401 ? "需要登录后使用（发布为私密应用）" : "加载失败");
      setLoading(false);
      return;
    }
    const json = (await res.json()) as Bootstrap;
    setData(json);
    setLoading(false);
    setExpanded((prev) => {
      const next = { ...prev };
      for (const phase of json.tree) {
        if (next[phase.id] === undefined) next[phase.id] = phase.due_label === "Y1" || phase.due_label === "每日";
      }
      return next;
    });
  }, []);

  useEffect(() => {
    void reload();
  }, [reload]);

  const habitProgress = useMemo(() => {
    if (!data || data.habits.length === 0) return 0;
    const done = data.habits.filter((h) => h.checked_today).length;
    return Math.round((done / data.habits.length) * 100);
  }, [data]);

  async function onToggle(goalId: string) {
    setBusyId(goalId);
    const res = await fetch("/api/checkin", {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: JSON.stringify({ goalId }),
    });
    setBusyId(null);
    if (!res.ok) {
      setError("打卡失败，请重试");
      return;
    }
    await reload();
  }

  async function onToggleStatus(id: string, status: "active" | "done") {
    setBusyId(id);
    const res = await fetch("/api/goals", {
      method: "PATCH",
      headers: { "content-type": "application/json" },
      body: JSON.stringify({ id, status }),
    });
    setBusyId(null);
    if (!res.ok) {
      setError("更新目标失败");
      return;
    }
    await reload();
  }

  async function onAdd(e: FormEvent) {
    e.preventDefault();
    if (!title.trim()) return;
    const res = await fetch("/api/goals", {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: JSON.stringify({
        title,
        kind,
        parent_id: parentId || null,
        notes,
      }),
    });
    if (!res.ok) {
      setError("添加小目标失败");
      return;
    }
    setTitle("");
    setNotes("");
    await reload();
    setTab("goals");
  }

  const flatParents = useMemo(() => {
    if (!data) return [] as { id: string; label: string }[];
    const out: { id: string; label: string }[] = [];
    const walk = (nodes: GoalNode[], depth: number) => {
      for (const n of nodes) {
        if (n.kind !== "habit") {
          out.push({
            id: n.id,
            label: `${"—".repeat(depth)} ${n.title}`.trim(),
          });
        }
        walk(n.children, depth + 1);
      }
    };
    walk(data.tree, 0);
    return out;
  }, [data]);

  if (loading) {
    return (
      <main className="mx-auto flex min-h-screen max-w-5xl items-center justify-center px-6">
        <p className="text-[var(--muted)]">正在载入你的跃径…</p>
      </main>
    );
  }

  if (!data) {
    return (
      <main className="mx-auto flex min-h-screen max-w-lg flex-col justify-center gap-4 px-6">
        <h1 className="font-[family-name:var(--font-display)] text-4xl">跃径</h1>
        <p className="text-[var(--muted)]">{error ?? "无法加载"}</p>
      </main>
    );
  }

  return (
    <main className="relative mx-auto min-h-screen max-w-5xl px-4 pb-16 pt-8 sm:px-6">
      <header className="fade-up mb-8 flex flex-col gap-5 sm:flex-row sm:items-end sm:justify-between">
        <div>
          <p className="brand-mark mb-2 text-xs uppercase text-[var(--jade)]">Leap Path</p>
          <h1 className="font-[family-name:var(--font-display)] text-5xl leading-none tracking-tight sm:text-6xl">
            跃径
          </h1>
          <p className="mt-3 max-w-xl text-[var(--muted)]">
            把五年金融罪案转行计划拆成无数小目标，每天打卡推进。
          </p>
        </div>
        <div className="panel rounded-2xl px-4 py-3 text-sm">
          <div className="text-[var(--muted)]">{data.todayLabel}</div>
          <div className="mt-1 font-medium">
            {data.viewer.name}
            {data.viewer.simulated ? (
              <span className="ml-2 text-xs text-[var(--warn)]">本地模拟身份</span>
            ) : null}
          </div>
        </div>
      </header>

      <section className="fade-up mb-6 grid gap-3 sm:grid-cols-4">
        <Stat label="连续打卡" value={`${data.stats.streak} 天`} />
        <Stat label="今日习惯" value={`${data.stats.checkedToday}/${data.stats.totalHabits}`} />
        <Stat label="已完成小目标" value={`${data.stats.doneTasks}`} />
        <Stat label="待推进" value={`${data.stats.openTasks}`} />
      </section>

      <div className="mb-6 flex gap-2">
        <TabButton active={tab === "today"} onClick={() => setTab("today")}>
          今日打卡
        </TabButton>
        <TabButton active={tab === "goals"} onClick={() => setTab("goals")}>
          目标树
        </TabButton>
      </div>

      {error ? (
        <p className="mb-4 rounded-xl border border-[var(--danger)]/40 bg-[var(--danger)]/10 px-3 py-2 text-sm text-[var(--danger)]">
          {error}
        </p>
      ) : null}

      {tab === "today" ? (
        <section className="fade-up space-y-4">
          <div className="panel overflow-hidden rounded-3xl p-5">
            <div className="mb-4 flex items-center justify-between gap-3">
              <div>
                <h2 className="font-[family-name:var(--font-display)] text-2xl">今日习惯</h2>
                <p className="text-sm text-[var(--muted)]">点一下即可打卡／取消</p>
              </div>
              <div className="text-right">
                <div className="font-[family-name:var(--font-display)] text-3xl text-[var(--jade)]">
                  {habitProgress}%
                </div>
                <div className="text-xs text-[var(--muted)]">完成度</div>
              </div>
            </div>
            <div className="mb-5 h-2 overflow-hidden rounded-full bg-black/30">
              <div
                className="h-full rounded-full bg-[var(--jade)] transition-all duration-500"
                style={{ width: `${habitProgress}%` }}
              />
            </div>
            <ul className="space-y-3">
              {data.habits.map((habit) => (
                <li key={habit.id}>
                  <button
                    type="button"
                    disabled={busyId === habit.id}
                    onClick={() => void onToggle(habit.id)}
                    className={`check-pop panel flex w-full items-start gap-3 rounded-2xl px-4 py-4 text-left ${
                      habit.checked_today ? "habit-done border-[var(--jade)]/50" : ""
                    }`}
                  >
                    <span
                      className={`mt-0.5 flex h-7 w-7 shrink-0 items-center justify-center rounded-full border ${
                        habit.checked_today
                          ? "border-[var(--jade)] bg-[var(--jade)] text-[var(--ink)]"
                          : "border-[var(--line)] text-transparent"
                      }`}
                    >
                      ✓
                    </span>
                    <span>
                      <span className="block font-medium">{habit.title}</span>
                      {habit.notes ? (
                        <span className="mt-1 block text-sm text-[var(--muted)]">{habit.notes}</span>
                      ) : null}
                    </span>
                  </button>
                </li>
              ))}
            </ul>
          </div>

          <div className="panel rounded-3xl p-5">
            <h3 className="mb-3 font-[family-name:var(--font-display)] text-xl">近 28 日热力</h3>
            <div
              className="grid gap-1.5"
              style={{ gridTemplateColumns: "repeat(14, minmax(0, 1fr))" }}
            >
              {data.stats.heat.map((d) => (
                <div
                  key={d.date}
                  title={`${d.date}: ${d.count}`}
                  className="aspect-square rounded-md"
                  style={{
                    background:
                      d.count <= 0
                        ? "rgba(0,0,0,0.25)"
                        : `rgba(62, 207, 159, ${Math.min(0.25 + d.count * 0.15, 0.95)})`,
                  }}
                />
              ))}
            </div>
          </div>
        </section>
      ) : (
        <section className="fade-up space-y-4">
          <form onSubmit={(e) => void onAdd(e)} className="panel space-y-3 rounded-3xl p-5">
            <h2 className="font-[family-name:var(--font-display)] text-2xl">添加小目标</h2>
            <p className="text-sm text-[var(--muted)]">可挂在任意阶段／里程碑下，种类不限数量。</p>
            <input
              value={title}
              onChange={(e) => setTitle(e.target.value)}
              placeholder="写下下一个小目标"
              className="w-full rounded-xl border border-[var(--line)] bg-black/25 px-3 py-3 outline-none ring-[var(--jade)] focus:ring-1"
            />
            <div className="grid gap-3 sm:grid-cols-2">
              <select
                value={kind}
                onChange={(e) => setKind(e.target.value as GoalKind)}
                className="rounded-xl border border-[var(--line)] bg-black/25 px-3 py-3 outline-none"
              >
                <option value="task">小目标 task</option>
                <option value="habit">每日习惯 habit</option>
                <option value="milestone">里程碑 milestone</option>
                <option value="phase">阶段 phase</option>
              </select>
              <select
                value={parentId}
                onChange={(e) => setParentId(e.target.value)}
                className="rounded-xl border border-[var(--line)] bg-black/25 px-3 py-3 outline-none"
              >
                <option value="">挂在根节点</option>
                {flatParents.map((p) => (
                  <option key={p.id} value={p.id}>
                    {p.label}
                  </option>
                ))}
              </select>
            </div>
            <textarea
              value={notes}
              onChange={(e) => setNotes(e.target.value)}
              placeholder="备注（可选）"
              rows={2}
              className="w-full rounded-xl border border-[var(--line)] bg-black/25 px-3 py-3 outline-none"
            />
            <button
              type="submit"
              className="rounded-xl bg-[var(--jade)] px-4 py-3 font-medium text-[var(--ink)] transition hover:bg-[var(--jade-deep)] hover:text-white"
            >
              加入目标树
            </button>
          </form>

          <div className="space-y-3">
            {data.tree.map((node) => (
              <GoalBlock
                key={node.id}
                node={node}
                expanded={expanded}
                setExpanded={setExpanded}
                busyId={busyId}
                onToggleStatus={onToggleStatus}
              />
            ))}
          </div>
        </section>
      )}
    </main>
  );
}

function Stat({ label, value }: { label: string; value: string }) {
  return (
    <div className="panel rounded-2xl px-4 py-3">
      <div className="text-xs text-[var(--muted)]">{label}</div>
      <div className="mt-1 font-[family-name:var(--font-display)] text-2xl">{value}</div>
    </div>
  );
}

function TabButton({
  active,
  onClick,
  children,
}: {
  active: boolean;
  onClick: () => void;
  children: React.ReactNode;
}) {
  return (
    <button
      type="button"
      onClick={onClick}
      className={`rounded-full px-4 py-2 text-sm transition ${
        active
          ? "bg-[var(--jade)] text-[var(--ink)]"
          : "panel text-[var(--muted)] hover:text-[var(--sand)]"
      }`}
    >
      {children}
    </button>
  );
}

function GoalBlock({
  node,
  depth = 0,
  expanded,
  setExpanded,
  busyId,
  onToggleStatus,
}: {
  node: GoalNode;
  depth?: number;
  expanded: Record<string, boolean>;
  setExpanded: React.Dispatch<React.SetStateAction<Record<string, boolean>>>;
  busyId: string | null;
  onToggleStatus: (id: string, status: "active" | "done") => Promise<void>;
}) {
  const open = expanded[node.id] ?? depth < 1;
  const hasChildren = node.children.length > 0;
  const done = node.status === "done";

  return (
    <div className={depth === 0 ? "panel rounded-3xl p-4" : "mt-2"}>
      <div className="flex items-start gap-3">
        {hasChildren ? (
          <button
            type="button"
            className="mt-1 text-[var(--muted)]"
            onClick={() => setExpanded((s) => ({ ...s, [node.id]: !open }))}
            aria-label="展开"
          >
            {open ? "▾" : "▸"}
          </button>
        ) : (
          <span className="mt-1 w-4" />
        )}
        <div className="min-w-0 flex-1">
          <div className="flex flex-wrap items-center gap-2">
            <span className="rounded-full border border-[var(--line)] px-2 py-0.5 text-[10px] uppercase tracking-wide text-[var(--muted)]">
              {kindLabel[node.kind]}
            </span>
            {node.due_label ? (
              <span className="text-[10px] text-[var(--jade)]">{node.due_label}</span>
            ) : null}
          </div>
          <div className={`mt-1 font-medium ${done ? "text-[var(--muted)] line-through" : ""}`}>
            {node.title}
          </div>
          {node.notes ? <p className="mt-1 text-sm text-[var(--muted)]">{node.notes}</p> : null}
        </div>
        {node.kind === "task" || node.kind === "milestone" ? (
          <button
            type="button"
            disabled={busyId === node.id}
            onClick={() => void onToggleStatus(node.id, done ? "active" : "done")}
            className={`check-pop shrink-0 rounded-full border px-3 py-1 text-xs ${
              done
                ? "border-[var(--jade)]/40 text-[var(--jade)]"
                : "border-[var(--line)] text-[var(--muted)] hover:border-[var(--jade)] hover:text-[var(--jade)]"
            }`}
          >
            {done ? "已完成" : "完成"}
          </button>
        ) : null}
      </div>
      {open && hasChildren ? (
        <div className="ml-4 border-l border-[var(--line)] pl-3">
          {node.children.map((child) => (
            <GoalBlock
              key={child.id}
              node={child}
              depth={depth + 1}
              expanded={expanded}
              setExpanded={setExpanded}
              busyId={busyId}
              onToggleStatus={onToggleStatus}
            />
          ))}
        </div>
      ) : null}
    </div>
  );
}
