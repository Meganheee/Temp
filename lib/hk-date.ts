const HK = "Asia/Hong_Kong";

export function hkToday(): string {
  return new Intl.DateTimeFormat("en-CA", {
    timeZone: HK,
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).format(new Date());
}

export function hkDateLabel(isoDate = hkToday()): string {
  const [y, m, d] = isoDate.split("-").map(Number);
  const utc = new Date(Date.UTC(y, m - 1, d, 4));
  return new Intl.DateTimeFormat("zh-HK", {
    timeZone: HK,
    year: "numeric",
    month: "long",
    day: "numeric",
    weekday: "short",
  }).format(utc);
}

export function recentDates(days: number, end = hkToday()): string[] {
  const [y, m, d] = end.split("-").map(Number);
  const base = Date.UTC(y, m - 1, d);
  const out: string[] = [];
  for (let i = days - 1; i >= 0; i -= 1) {
    const dt = new Date(base - i * 86400000);
    out.push(dt.toISOString().slice(0, 10));
  }
  return out;
}
