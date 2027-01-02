import Foundation

enum Tier: String, CaseIterable {
    case basic = "基本", complete = "完整", ultimate = "至尊完整"

    // Prices in US cents. Values match the annual and monthly reference screens.
    var prices: (intro: Int, renewal: Int, monthly: Int, discount: Int) {
        switch self {
        case .basic: (5990, 9999, 1399, 40)
        case .complete: (6199, 12499, 1899, 50)
        case .ultimate: (8390, 16999, 2099, 50)
        }
    }

    var benefits: [String] {
        switch self {
        case .basic:
            ["快速、安全的 VPN", "一个账号可连接 10 台设备", "实时保护", "电邮地址监控"]
        case .complete:
            Tier.basic.benefits + ["手机、信用卡、国民身份证/社会安全号码监控", "来电和短信保护",
                                   "减少广告和跟踪器", "密码管理器", "1 TB 云存储"]
        case .ultimate:
            Tier.complete.benefits + ["专用 IP"]
        }
    }
}

enum Billing: String, CaseIterable {
    case annual = "1 年套餐", monthly = "1 个月套餐"
}

struct Subscription: Equatable {
    var tier: Tier = .basic
    var billing: Billing = .annual

    var summary: String { "\(tier.rawValue) · \(billing.rawValue)（模拟）" }
    var annual: Bool { billing == .annual }
    var discount: Int { annual ? tier.prices.discount : 0 }
    var total: String { dollars(annual ? tier.prices.intro : tier.prices.monthly) }
    var renewal: String { annual ? dollars(tier.prices.renewal) : total }
    var perMonth: String { annual ? dollars((tier.prices.intro + 6) / 12) : total }
    var terms: String {
        annual ? "仅限新用户。首年 \(total)，之后每年自动续费 \(renewal)。"
               : "每月按 \(total) 续订，直到取消为止。"
    }

    private func dollars(_ cents: Int) -> String {
        String(format: "$%d.%02d", cents / 100, cents % 100)
    }
}
