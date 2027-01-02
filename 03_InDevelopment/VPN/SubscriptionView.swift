import SwiftUI

struct SubscriptionView: View {
    @Environment(\.dismiss) private var dismiss
    let current: Subscription?
    let apply: (Subscription?) -> Void
    @State private var selection = Subscription()
    @State private var comparing = false
    @State private var expanded = false
    @State private var dialog: Dialog?

    private enum Dialog: String, Identifiable {
        case purchase = "确认模拟订阅", cancel = "恢复免费方案？", info = "订阅和隐私信息"
        var id: String { rawValue }
    }

    private var offer: Subscription { comparing ? selection : Subscription() }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                if !comparing || current != nil { Spacer() }
                Button {
                    if comparing && current == nil {
                        expanded = false
                        comparing = false
                    } else { dismiss() }
                } label: {
                    let back = comparing && current == nil
                    Image(systemName: back ? "chevron.left" : "xmark")
                        .font(.title3.weight(.medium)).frame(width: 44, height: 44)
                        .background(.regularMaterial, in: Circle())
                        .overlay(Circle().stroke(.gray.opacity(0.2)))
                        .accessibilityLabel(back ? "返回" : "关闭")
                }
                if comparing && current == nil { Spacer() }
            }.padding(.horizontal, 16).padding(.vertical, 4)

            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 16) {
                        if comparing {
                            plans
                            Button {
                                expanded = false
                                withAnimation { proxy.scrollTo("benefits", anchor: .top) }
                            } label: {
                                Label("比较套餐", systemImage: "arrow.down")
                                    .foregroundStyle(blue).frame(minHeight: 36)
                            }
                            comparison.id("benefits")
                        } else {
                            introduction
                        }
                    }
                    .padding(.horizontal, 21).padding(.bottom, 16)
                    .frame(maxWidth: 600)
                }.id(comparing)
            }
            checkout
        }
        .background(paper.ignoresSafeArea())
        .foregroundStyle(ink).font(.subheadline).buttonStyle(.plain)
        .onAppear {
            if let current { selection = current; comparing = true }
        }
        .alert(item: $dialog) { dialog in
            let title = Text(dialog.rawValue)
            switch dialog {
            case .purchase:
                return Alert(title: title, message: Text("\(offer.summary)\n\(offer.terms)\n仅体验不限时连接，不会扣费或实际续订。"),
                             primaryButton: .default(Text("确认体验")) { apply(offer) },
                             secondaryButton: .cancel(Text("取消")))
            case .cancel:
                return Alert(title: title, message: Text("结束模拟会员，恢复原有免费剩余时长。"),
                             primaryButton: .destructive(Text("恢复免费")) { apply(nil) },
                             secondaryButton: .cancel(Text("取消")))
            case .info:
                return Alert(title: title, message: Text("套餐及权益仅供演示。本次体验只在内存中保存，重启应用后重置。不会发起 Apple 购买、收集支付信息或提供实际安全保护。"),
                             dismissButton: .default(Text("知道了")))
            }
        }
    }

    @ViewBuilder private var introduction: some View {
        VStack(spacing: 6) {
            Image(systemName: "sailboat.fill").font(.system(size: 32)).foregroundStyle(.white)
                .frame(width: 52, height: 52).background(blue, in: RoundedRectangle(cornerRadius: 15))
            Text("VPN").font(.headline.bold())
        }
        Text("前 12 个月：立减 40%").font(.title2.bold())
        Text("通过基本套餐获得针对在线威胁的先进保护。").multilineTextAlignment(.center)
        VStack(spacing: 10) {
            Text("\(offer.perMonth)/月").foregroundStyle(blue).bold().padding(.top, 15)
            HStack {
                Text(offer.renewal).strikethrough().foregroundStyle(.secondary)
                Text("\(offer.total) /年").bold()
            }
            Text("优惠按首年价格与续订价格的差额计算。")
                .font(.caption).frame(maxWidth: .infinity).padding(.vertical, 13)
                .background(blue.opacity(0.06))
        }
        .font(.body).background(.white).clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(blue, lineWidth: 2))

        VStack(alignment: .leading, spacing: 16) {
            ForEach(Array(Tier.basic.benefits.enumerated()), id: \.offset) { index, name in
                HStack(spacing: 14) {
                    Image(systemName: ["speedometer", "laptopcomputer.and.iphone", "exclamationmark.octagon.fill", "lock.open.fill"][index])
                        .font(.title3).foregroundStyle(blue.gradient).frame(width: 26)
                    Text(name)
                }
            }
        }.frame(maxWidth: .infinity, alignment: .leading).padding(12)
    }

    @ViewBuilder private var plans: some View {
        VStack(spacing: 8) {
            Text("选择您的套餐").font(.title2.bold())
            Text("模拟订阅，可随时恢复免费方案。").foregroundStyle(.secondary)
            if let current { Text("当前方案 · \(current.summary)").font(.footnote).foregroundStyle(blue) }
        }.padding(.bottom, 8)
        cyclePicker.zIndex(1)
        ForEach(Tier.allCases, id: \.self) { tier in
            card(Subscription(tier: tier, billing: selection.billing))
        }
    }

    private var cyclePicker: some View {
        Button { expanded.toggle() } label: {
            HStack {
                Text(selection.billing.rawValue)
                Spacer()
                Image(systemName: expanded ? "chevron.up" : "chevron.down")
            }.padding(.horizontal, 14).frame(minHeight: 44).background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(expanded ? blue : .gray))
        }
        .overlay(alignment: .top) {
            if expanded {
                GeometryReader { bounds in
                    cycleOptions.offset(y: bounds.size.height + 4)
                }
            }
        }
    }

    private var cycleOptions: some View {
        VStack(spacing: 0) {
            ForEach(Billing.allCases, id: \.self) { cycle in
                Button {
                    selection.billing = cycle
                    expanded = false
                } label: {
                    HStack {
                        Text(cycle.rawValue)
                        Text(cycle == .annual ? "最高立省 50%" : "立省 0%")
                            .font(.caption).foregroundStyle(cycle == .annual ? blue : .gray)
                        Spacer()
                        if selection.billing == cycle { Image(systemName: "checkmark").foregroundStyle(.teal) }
                    }.padding(.horizontal, 16).frame(minHeight: 44).contentShape(Rectangle())
                }
            }
        }.padding(.vertical, 4).background(.white, in: RoundedRectangle(cornerRadius: 14))
            .shadow(color: .black.opacity(0.16), radius: 10, y: 6)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func card(_ plan: Subscription) -> some View {
        let selected = plan == selection
        let popular = plan.tier == .complete
        let shape = RoundedRectangle(cornerRadius: 19)
        return Button {
            expanded = false
            selection = plan
        } label: {
            VStack(spacing: 0) {
                if popular {
                    Label("热门选项", systemImage: "sparkles").font(.caption.bold())
                        .frame(maxWidth: .infinity, minHeight: 27)
                }
                HStack {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(plan.tier.rawValue).font(.body.bold())
                        if plan.annual {
                            HStack(spacing: 4) {
                                Text(plan.renewal).strikethrough().foregroundStyle(.secondary)
                                Text(plan.total).bold()
                            }
                        }
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 5) {
                        Text("立省 \(plan.discount)%")
                            .font(.caption).foregroundStyle(plan.annual ? blue : ink)
                            .padding(.horizontal, 7).padding(.vertical, 3)
                            .background(plan.annual ? blue.opacity(0.06) : .gray.opacity(0.12), in: Capsule())
                        Text("每月 \(plan.perMonth)").bold()
                    }
                }.minimumScaleFactor(0.8).padding(14).background(.white, in: shape)
                    .overlay(shape.strokeBorder(selected ? blue : .clear, lineWidth: 2))
            }
            .background {
                if popular {
                    shape.fill(LinearGradient(colors: [blue.opacity(0.7), .cyan.opacity(0.2), .purple.opacity(0.16), blue.opacity(0.7)],
                                              startPoint: .leading, endPoint: .trailing))
                }
            }.shadow(color: .black.opacity(0.09), radius: 5, y: 2)
        }.accessibilityAddTraits(selected ? .isSelected : [])
    }

    private var comparison: some View {
        VStack(spacing: 0) {
            HStack(spacing: 6) {
                ForEach(Tier.allCases, id: \.self) { tier in
                    let selected = tier == selection.tier
                    Button {
                        expanded = false
                        selection.tier = tier
                    } label: {
                        Text(tier.rawValue).fontWeight(selected ? .bold : .regular)
                            .padding(.horizontal, 13).frame(minHeight: 38)
                            .overlay(Capsule().stroke(selected ? blue : .gray.opacity(0.4)))
                    }.accessibilityAddTraits(selected ? .isSelected : [])
                }
            }.padding(.bottom, 14)
            ForEach(Tier.ultimate.benefits, id: \.self) { name in
                let included = selection.tier.benefits.contains(name)
                if name != Tier.ultimate.benefits.first { Divider() }
                HStack {
                    Text(name).foregroundStyle(included ? ink : .gray)
                    Spacer()
                    Image(systemName: included ? "checkmark" : "lock")
                        .foregroundStyle(included ? Color.teal : .gray)
                        .accessibilityLabel(included ? "已包含" : "未包含")
                }.font(.footnote).padding(.horizontal, 12).padding(.vertical, 11)
                    .accessibilityElement(children: .combine)
            }
        }.padding(14).background(.white, in: RoundedRectangle(cornerRadius: 20))
    }

    private var checkout: some View {
        VStack(spacing: 6) {
            Button {
                expanded = false
                dialog = .purchase
            } label: {
                Text(current == offer ? "当前体验中" : "获取\(offer.tier.rawValue)套餐")
                    .font(.body.bold()).foregroundStyle(.white).frame(maxWidth: .infinity, minHeight: 48)
                    .background(blue, in: Capsule())
            }.disabled(current == offer)
            if !comparing {
                Button("查看所有套餐") { comparing = true }
                    .font(.body.bold()).foregroundStyle(blue).frame(minHeight: 44)
            } else if current != nil {
                Button("恢复免费方案") { dialog = .cancel }.foregroundStyle(blue).frame(minHeight: 36)
            }
            Text("模拟订阅，不会实际扣费。\n\(offer.terms)").multilineTextAlignment(.center)
            Button { dialog = .info } label: { Text("订阅和隐私信息").underline() }
        }.font(.caption).foregroundStyle(.secondary).padding(.horizontal, 21)
            .padding(.vertical, 8).frame(maxWidth: 600).background(paper)
    }
}
