import Foundation

enum SeedResources {
    static let all: [LearningResource] = rap + writing + aml + hkicpa + jobs

    // MARK: - Rap / speaking

    private static let rap: [LearningResource] = [
        LearningResource(
            id: "rap-lose-yourself",
            category: .rap,
            title: "Eminem – Lose Yourself（跟唱）",
            detail: "官方 MV。先听1遍，再开0.75倍速跟唱副歌+第1段。",
            urlString: "https://www.youtube.com/watch?v=xFYQQPAOz7Y",
            minutesHint: "10–15分"
        ),
        LearningResource(
            id: "rap-lose-yourself-lyrics",
            category: .rap,
            title: "Lose Yourself 歌词版",
            detail: "对着字幕跟读，练清晰度与节奏。",
            urlString: "https://www.youtube.com/watch?v=tR1ECf4sEpw",
            minutesHint: "10分"
        ),
        LearningResource(
            id: "rap-till-i-collapse",
            category: .rap,
            title: "Eminem – Till I Collapse（歌词）",
            detail: "语速更快；只练副歌+挑8句跟唱即可。",
            urlString: "https://www.youtube.com/watch?v=SVO2AxK9GlE",
            minutesHint: "10–15分"
        ),
        LearningResource(
            id: "rap-nf-search",
            category: .rap,
            title: "NF – The Search",
            detail: "咬字清楚，适合练开口与情绪表达。",
            urlString: "https://www.youtube.com/watch?v=fnlJw9H0xAM",
            minutesHint: "10–15分"
        ),
        LearningResource(
            id: "rap-nf-let-you-down",
            category: .rap,
            title: "NF – Let You Down",
            detail: "稍慢；适合练连贯长句。",
            urlString: "https://www.youtube.com/watch?v=fbHbTBP_u7U",
            minutesHint: "10分"
        ),
        LearningResource(
            id: "rap-drake-gods-plan",
            category: .rap,
            title: "Drake – God’s Plan",
            detail: "节奏稳；跟唱副歌练自然连读。",
            urlString: "https://www.youtube.com/watch?v=XUqRem0W8L8",
            minutesHint: "8–12分"
        ),
        LearningResource(
            id: "rap-method",
            category: .rap,
            title: "跟唱方法（自检，无外链）",
            detail: "听→跟读慢速→正常速→录自己30秒对比。不必整首背完。",
            urlString: nil,
            minutesHint: "方法卡"
        ),
    ]

    // MARK: - Formal writing prompts

    private static let writing: [LearningResource] = [
        LearningResource(
            id: "write-template",
            category: .writing,
            title: "短写模板：Fact → Analysis → Next",
            detail: "每篇 120–180 词。事实一句、分析两句、下一步一句。",
            urlString: nil,
            minutesHint: "模板"
        ),
        LearningResource(
            id: "write-cdd-mismatch",
            category: .writing,
            title: "CDD：资料不一致",
            detail: "客户申报职业与银行流水不符。写 escalation note。",
            urlString: nil,
            minutesHint: "25–30分"
        ),
        LearningResource(
            id: "write-edd-pep",
            category: .writing,
            title: "EDD：PEP 关联",
            detail: "受益人疑似 PEP 亲属。列还需文件与风险结论。",
            urlString: nil,
            minutesHint: "25–30分"
        ),
        LearningResource(
            id: "write-str-trigger",
            category: .writing,
            title: "可疑交易：现金拆分",
            detail: "多笔刚好低于门槛的现金存入。写 Fact/Analysis/Next。",
            urlString: nil,
            minutesHint: "25–30分"
        ),
        LearningResource(
            id: "write-sanctions-hit",
            category: .writing,
            title: "制裁筛查命中（假阳性）",
            detail: "姓名近似命中。说明如何核实与放行／升级。",
            urlString: nil,
            minutesHint: "25–30分"
        ),
        LearningResource(
            id: "write-source-of-wealth",
            category: .writing,
            title: "财富来源不足",
            detail: "高净值开户 SoW 文件不全。写追问清单。",
            urlString: nil,
            minutesHint: "25–30分"
        ),
        LearningResource(
            id: "write-adverse-media",
            category: .writing,
            title: "负面媒体",
            detail: "客户被报道涉商业贿赂。评估是否开户／持续监控。",
            urlString: nil,
            minutesHint: "25–30分"
        ),
        LearningResource(
            id: "write-trade-finance",
            category: .writing,
            title: "贸易背景可疑",
            detail: "发票货值与船运路径异常。写复核要点。",
            urlString: nil,
            minutesHint: "25–30分"
        ),
        LearningResource(
            id: "write-interview-email",
            category: .writing,
            title: "求职：感谢／跟进邮件",
            detail: "面试后英文 thank-you，点出1个可迁移技能。",
            urlString: nil,
            minutesHint: "15分"
        ),
    ]

    // MARK: - AML / KYC reading

    private static let aml: [LearningResource] = [
        LearningResource(
            id: "aml-hkma-hub",
            category: .aml,
            title: "金管局 AML／CFT 专页",
            detail: "香港银行 AML 监管总入口；先浏览结构再点进指引。",
            urlString: "https://www.hkma.gov.hk/eng/key-functions/banking/anti-money-laundering-and-counter-financing-of-terrorism/",
            minutesHint: "20分"
        ),
        LearningResource(
            id: "aml-hkma-guideline",
            category: .aml,
            title: "HKMA AML／CFT Guideline（银行）PDF",
            detail: "核心读：CDD、ongoing monitoring、STR。可分章勾选。",
            urlString: "https://brdr.hkma.gov.hk/eng/doc-ldg/docId/getPdf/20230525-4-EN/AML-2.pdf",
            minutesHint: "分章读"
        ),
        LearningResource(
            id: "aml-hkma-circulars",
            category: .aml,
            title: "HKMA 通告与 Guidance Papers",
            detail: "看近期 circular 标题，熟悉监管用语。",
            urlString: "https://www.hkma.gov.hk/eng/key-functions/banking/anti-money-laundering-and-counter-financing-of-terrorism/guidance-papers-circulars/",
            minutesHint: "15分"
        ),
        LearningResource(
            id: "aml-fatf",
            category: .aml,
            title: "FATF Recommendations",
            detail: "国际标准总览；面试常问 RBA／CDD／STR 概念来源。",
            urlString: "https://www.fatf-gafi.org/en/publications/Fatfrecommendations/Fatf-recommendations.html",
            minutesHint: "20分"
        ),
        LearningResource(
            id: "aml-jfiu",
            category: .aml,
            title: "香港联合财富情报组 JFIU",
            detail: "了解 STR 报送角色与香港执法协作背景。",
            urlString: "https://www.jfiu.gov.hk/",
            minutesHint: "10分"
        ),
        LearningResource(
            id: "aml-glossary",
            category: .aml,
            title: "术语自检：KYC／CDD／EDD／PEP／STR／RBA",
            detail: "各用一句话中英解释；写进你的一页纸术语表。",
            urlString: nil,
            minutesHint: "15分"
        ),
    ]

    // MARK: - HKICPA

    private static let hkicpa: [LearningResource] = [
        LearningResource(
            id: "qp-timetable",
            category: .hkicpa,
            title: "QP 时间表（报名／Workshop／考试）",
            detail: "核对 Jun 2027 Capstone D 组与 M14 成绩日。",
            urlString: "https://www.hkicpa.org.hk/en/Become-a-Hong-Kong-CPA/Qualification-Programme/Timetable",
            minutesHint: "5分"
        ),
        LearningResource(
            id: "qp-capstone",
            category: .hkicpa,
            title: "Capstone 介绍页",
            detail: "三场 Workshop + Final；全勤才能考 Final。",
            urlString: "https://www.hkicpa.org.hk/en/Become-a-Hong-Kong-CPA/The-Capstone",
            minutesHint: "10分"
        ),
        LearningResource(
            id: "qp-cbe",
            category: .hkicpa,
            title: "机考／BYOD 说明",
            detail: "Final 在港自带电脑；考前读设备要求。",
            urlString: "https://www.hkicpa.org.hk/en/Become-a-Hong-Kong-CPA/Qualification-Programme/Professional-accountancy-education/Computer-based-examinations",
            minutesHint: "10分"
        ),
        LearningResource(
            id: "qp-student-centre",
            category: .hkicpa,
            title: "HKICPA 学生中心（报名入口）",
            detail: "抢 D 组：在报名窗内登录缴费。",
            urlString: "https://www.hkicpa.org.hk/",
            minutesHint: "报名用"
        ),
    ]

    // MARK: - Jobs

    private static let jobs: [LearningResource] = [
        LearningResource(
            id: "job-jobsdb",
            category: .jobs,
            title: "JobsDB · KYC／AML 搜索",
            detail: "关键词：KYC, CDD, EDD, AML Operations, Contract。",
            urlString: "https://hk.jobsdb.com/jobs?keywords=KYC%20AML",
            minutesHint: "投递"
        ),
        LearningResource(
            id: "job-linkedin",
            category: .jobs,
            title: "LinkedIn · AML／KYC Hong Kong",
            detail: "关注银行／支付／虚拟银行招聘页；加顾问。",
            urlString: "https://www.linkedin.com/jobs/search/?keywords=KYC%20AML&location=Hong%20Kong",
            minutesHint: "投递"
        ),
        LearningResource(
            id: "job-ctgoodjobs",
            category: .jobs,
            title: "CTGoodJobs 搜索",
            detail: "本地岗补充渠道。",
            urlString: "https://www.ctgoodjobs.hk/job-search/kyc",
            minutesHint: "投递"
        ),
        LearningResource(
            id: "job-hays",
            category: .jobs,
            title: "Hays Hong Kong（合约／合规）",
            detail: "合约 KYC 常从顾问出；登记简历。",
            urlString: "https://www.hays.com.hk/",
            minutesHint: "顾问"
        ),
        LearningResource(
            id: "job-robert-walters",
            category: .jobs,
            title: "Robert Walters HK",
            detail: "合规／风险合约岗常见。",
            urlString: "https://www.robertwalters.com.hk/",
            minutesHint: "顾问"
        ),
    ]
}
