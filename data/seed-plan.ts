export type SeedNode = {
  title: string;
  notes?: string;
  kind: "phase" | "milestone" | "task" | "habit";
  due_label?: string;
  children?: SeedNode[];
};

/** 五年金融罪案转行计划种子：可无限继续拆小目标 */
export const SEED_PLAN: SeedNode[] = [
  {
    title: "第 1 年 · 打底",
    kind: "phase",
    due_label: "Y1",
    notes: "HKICPA + 英文 + CFE + 开始投银行 AML",
    children: [
      {
        title: "Q1 · M14 与英文开工",
        kind: "milestone",
        due_label: "Y1-Q1",
        children: [
          { title: "完成 HKICPA M14 备考计划表", kind: "task" },
          { title: "排定 / 报考 M14", kind: "task" },
          { title: "建立每晚英文写作习惯", kind: "task" },
          { title: "合并报表里主动写异常／关联方解释备忘", kind: "task" },
        ],
      },
      {
        title: "Q2 · Capstone + CFE 启动",
        kind: "milestone",
        due_label: "Y1-Q2",
        children: [
          { title: "完成 Capstone", kind: "task" },
          { title: "报名 ACFE / CFE", kind: "task" },
          { title: "写出第一页英文 findings memo", kind: "task" },
          { title: "找英文导师开始改稿（每月 2–4 次）", kind: "task" },
        ],
      },
      {
        title: "Q3 · CFE 与简历",
        kind: "milestone",
        due_label: "Y1-Q3",
        children: [
          { title: "CFE 系统刷题", kind: "task" },
          { title: "按 AML JD 重写中英简历", kind: "task" },
          { title: "学会 TM / STR / CDD / 制裁基本概念", kind: "task" },
          { title: "本月至少访谈 1 位 AML 从业者", kind: "task" },
        ],
      },
      {
        title: "Q4 · 正式投递",
        kind: "milestone",
        due_label: "Y1-Q4",
        children: [
          { title: "本周投出首批 3–5 个银行／券商 AML 岗", kind: "task" },
          { title: "准备 6 个 STAR 故事", kind: "task" },
          { title: "完成一次英文面试情景演练", kind: "task" },
        ],
      },
    ],
  },
  {
    title: "第 2 年 · 转行落地",
    kind: "phase",
    due_label: "Y2",
    notes: "入职银行／券商 AML 或 TM；CAMS；签证换妥",
    children: [
      {
        title: "入职与签证",
        kind: "milestone",
        due_label: "Y2-H1",
        children: [
          { title: "拿到并接受 AML／TM offer", kind: "task" },
          { title: "新雇主签证变更完成", kind: "task" },
          { title: "三个月内吃透本行案例流程", kind: "task" },
          { title: "启动 CAMS 备考", kind: "task" },
        ],
      },
      {
        title: "站稳与内转铺垫",
        kind: "milestone",
        due_label: "Y2-H2",
        children: [
          { title: "CAMS 考完", kind: "task" },
          { title: "主动认领 difficult case", kind: "task" },
          { title: "向主管表达 Complex Investigations 意向", kind: "task" },
          { title: "若内转无望：整理他行调查组目标清单", kind: "task" },
        ],
      },
    ],
  },
  {
    title: "第 3 年 · 调查化 + 永居",
    kind: "phase",
    due_label: "Y3",
    notes: "复杂案例职责加重；永居材料与申请",
    children: [
      {
        title: "调查职责升级",
        kind: "milestone",
        due_label: "Y3-H1",
        children: [
          { title: "竞聘／跳槽至 Investigation／Complex Case", kind: "task" },
          { title: "完成一份完整英文调查报告结构模板", kind: "task" },
          { title: "练习资金链路重建案例笔记", kind: "task" },
        ],
      },
      {
        title: "永居冲刺",
        kind: "milestone",
        due_label: "Y3-H2",
        children: [
          { title: "整理出入境与雇佣证明", kind: "task" },
          { title: "核对转工未断连续居留", kind: "task" },
          { title: "提交永居申请", kind: "task" },
          { title: "开始调研政府／监管相关岗要求（只调研）", kind: "task" },
        ],
      },
    ],
  },
  {
    title: "第 4 年 · 调查骨干",
    kind: "phase",
    due_label: "Y4",
    notes: "正式调查岗站稳；永居后可试政府轨",
    children: [
      {
        title: "银行调查深耕",
        kind: "milestone",
        due_label: "Y4",
        children: [
          { title: "稳定承担复杂案例", kind: "task" },
          { title: "选定专长方向（洗钱／内部舞弊／贸易洗钱等）", kind: "task" },
          { title: "保持 CFE／CAMS 继续教育", kind: "task" },
        ],
      },
      {
        title: "政府／监管期权",
        kind: "milestone",
        due_label: "Y4",
        children: [
          { title: "永居到手后建立目标部门清单", kind: "task" },
          { title: "按公告投递至少一轮合适岗位", kind: "task" },
        ],
      },
    ],
  },
  {
    title: "第 5 年 · 定型",
    kind: "phase",
    due_label: "Y5",
    notes: "银行调查骨干，或进入政府相关岗",
    children: [
      {
        title: "路径定型",
        kind: "milestone",
        due_label: "Y5",
        children: [
          { title: "确认主结局：银行调查 / 政府 / 双轨", kind: "task" },
          { title: "写下下一个五年专业方向一页纸", kind: "task" },
          { title: "职业标签不再依赖合并报表履历", kind: "task" },
        ],
      },
    ],
  },
  {
    title: "每日习惯（打卡）",
    kind: "phase",
    due_label: "每日",
    notes: "平日 1–1.5 小时 + 周末一天；可随时加减",
    children: [
      {
        title: "平日习惯",
        kind: "milestone",
        due_label: "平日",
        children: [
          {
            title: "考证／CFE／CAMS 学习 ≥45 分钟",
            kind: "habit",
            notes: "第 1 年偏 HKICPA／CFE；入银行后偏 CAMS／法规",
          },
          {
            title: "英文写作 15–30 分钟",
            kind: "habit",
            notes: "邮件、findings memo 或 case note",
          },
          {
            title: "英文跟读／口语 10–15 分钟",
            kind: "habit",
            notes: "敢开口；情景：解释可疑交易",
          },
        ],
      },
      {
        title: "周末习惯",
        kind: "milestone",
        due_label: "周末",
        children: [
          {
            title: "周末大块学习 ≥3 小时",
            kind: "habit",
            notes: "考证刷题、改稿、面试演练或投递",
          },
          {
            title: "本周复盘：勾 1 个小目标进度",
            kind: "habit",
            notes: "在目标树里推进或拆更小任务",
          },
        ],
      },
    ],
  },
];
