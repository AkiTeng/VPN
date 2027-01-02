import Combine
import SwiftUI

let blue = Color(red:0.255,green:0.365,blue:1)
let paper = Color(white:0.969)
let ink = Color(red:0.16,green:0.16,blue:0.18)

@main struct VPNApp: App {
    var body: some Scene {
        WindowGroup { Home().preferredColorScheme(.light).tint(blue) }
    }
}

enum Panel: String, Identifiable {
    case places = "所有位置", map = "位置地图", settings = "设置", mesh = "网状网络", stats = "统计数据"
    var id: String { rawValue }
}
enum Phase { case idle, pending, active }

private enum AppTab: String, CaseIterable {
    case home = "首页", connection = "连接", stats = "统计", tools = "工具", profile = "我的"

    var symbol: String {
        switch self {
        case .home: "globe"
        case .connection: "bolt.shield"
        case .stats: "scope"
        case .tools: "square.grid.2x2"
        case .profile: "person.crop.circle"
        }
    }

    var icon: some View {
        Image(systemName: symbol).accessibilityLabel(rawValue)
    }
}

struct Home: View {
    @State var place = Place.all[0]
    @State var recent = Array(Place.all[1...3])
    @State var panel: Panel?
    @State var query = ""
    @State var phase = Phase.idle
    @State var start = Date()
    @State var used = 0
    @State private var freeUsed = 0
    @State var pendingSwitch: Place?
    @State var membership: Subscription?
    @State private var showingPlans = false
    var pro: Bool { membership != nil }
    @State var mesh = false
    @AppStorage("confirm") var confirm = true
    @State private var selected: AppTab = {
        #if DEBUG
        if CommandLine.arguments.contains("-showTools") { return .tools }
        #endif
        return .home
    }()
    let timer = Timer.publish(every:1,on:.main,in:.common).autoconnect()
    var remaining: String {
        let seconds = max(0,1800-freeUsed)
        return String(format:"%02d:%02d",seconds/60,seconds%60)
    }

    func connect() {
        if phase != .idle { phase = .idle }
        else if !pro && freeUsed >= 1800 { showingPlans = true }
        else { phase = .pending }
    }
    func choose(_ item: Place) {
        panel = nil
        guard item != place, phase != .pending else { return }
        if phase == .active && confirm { pendingSwitch = item }
        else { change(item) }
    }
    func change(_ item: Place) {
        place = item
        recent.removeAll { $0 == item }
        recent.insert(item, at:0)
        if phase == .active { phase = .pending }
    }

    var body: some View {
        tabs
            .fullScreenCover(isPresented: $showingPlans) {
                SubscriptionView(current: membership) { selection in
                    membership = selection
                    if selection == nil && freeUsed >= 1800 { phase = .idle }
                    showingPlans = false
                }
            }
            .sheet(item: $panel, onDismiss: { query = "" }) { page in detail(page) }
            .alert("切换到" + (pendingSwitch?.name ?? "") + "？", isPresented: Binding(get:{ pendingSwitch != nil },set:{ if !$0 { pendingSwitch = nil } })) {
                Button("切换") { if let item = pendingSwitch { change(item) } }
                Button("取消",role:.cancel) {}
            } message: { Text("切换位置会中断当前模拟连接。") }
            .task(id:phase) {
                guard phase == .pending else { return }
                do { try await Task.sleep(for:.seconds(1.5)) } catch { return }
                start = Date()
                phase = .active
            }
            .onReceive(timer) { date in
                guard phase == .active else { return }
                let elapsed = max(0,Int(date.timeIntervalSince(start)))
                used += elapsed
                if !pro { freeUsed += elapsed }
                start.addTimeInterval(Double(elapsed))
                if !pro && freeUsed >= 1800 { freeUsed = 1800; phase = .idle; showingPlans = true }
            }
    }

    @ViewBuilder
    private var tabs: some View {
        if #available(iOS 18, *) {
            TabView(selection: $selected) {
                ForEach(AppTab.allCases, id: \.self) { tab in
                    Tab(value: tab) { page(for: tab) } label: { tab.icon }
                }
            }
        } else {
            TabView(selection: $selected) {
                ForEach(AppTab.allCases, id: \.self) { tab in
                    page(for: tab).tabItem { tab.icon }.tag(tab)
                }
            }
        }
    }

    @ViewBuilder
    private func page(for tab: AppTab) -> some View {
        switch tab {
        case .home:
            dashboard
        case .connection:
            titled(tab) {
                cards {
                    searchButton
                    hero.padding(.top, 24)
                    recentPlaces
                }
            }
        case .stats:
            titled(tab) { cards { sessionStatistics } }
        case .tools:
            titled(tab) { cards { tools } }
        case .profile:
            titled(tab) { settingsForm }
        }
    }

    private func titled<Content: View>(_ tab: AppTab, @ViewBuilder content: () -> Content) -> some View {
        NavigationStack { content().navigationTitle(tab.rawValue) }
    }

    private func cards<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        ScrollView {
            VStack(spacing: 0, content: content).padding(16)
        }
        .background(paper.ignoresSafeArea())
        .font(.system(size: 14)).foregroundStyle(ink).buttonStyle(.plain)
    }

    private var dashboard: some View {
        cards {
            searchButton
            planButton.padding(.top, 20)
            hero.padding(.top, 24)
            recentPlaces
            Button { panel = .stats } label: {
                Label { Image(systemName:"info.circle") } icon: { Text("统计数据") }
                    .foregroundStyle(.secondary).padding(.leading,16).frame(maxWidth:.infinity,minHeight:44,alignment:.leading)
            }.padding(.top,20)
            Statistics(seconds:used)
            Text("连接工具").foregroundStyle(.secondary).padding(.leading,16)
                .frame(maxWidth:.infinity,minHeight:44,alignment:.leading).padding(.top,20)
            tools
        }
    }

    private var searchButton: some View {
        Button { panel = .places } label: {
            HStack {
                Image(systemName:"magnifyingglass").font(.system(size:16))
                Text("搜索所有位置")
                Spacer()
            }.foregroundStyle(.secondary).padding(.horizontal,16).frame(height:48)
                .background(.white,in:Capsule()).overlay(Capsule().stroke(.gray.opacity(0.2)))
        }
    }

    private var planButton: some View {
        Button { showingPlans = true } label: {
            HStack(spacing:12) {
                Image(systemName:"sailboat.fill").font(.title3).foregroundStyle(.white)
                    .frame(width:40,height:40).background(blue,in:RoundedRectangle(cornerRadius:10))
                    .shadow(color:.black.opacity(0.16),radius:4,y:2)
                VStack(alignment:.leading,spacing:5) {
                    Text(pro ? "VPN 会员" : "订阅 VPN").font(.system(size:16,weight:.medium))
                    Text(pro ? "管理方案" : "选择套餐").foregroundStyle(blue).font(.system(size:12))
                }
                Spacer()
                Text(pro ? "无限时长" : "免费剩余 " + remaining).monospacedDigit().font(.system(size:12)).foregroundStyle(.secondary)
            }.padding(16).background(.white,in:RoundedRectangle(cornerRadius:21))
        }
    }

    @ViewBuilder
    private var recentPlaces: some View {
        HStack {
            Text("近期").foregroundStyle(.secondary)
            Spacer()
            Button { panel = .places } label: {
                HStack(spacing:12) { Text("所有位置"); Image(systemName:"chevron.right").font(.caption2) }
            }
        }.padding(.horizontal,16).frame(height:44).padding(.top,24)
        ScrollView(.horizontal,showsIndicators:false) {
            HStack(spacing:8) {
                ForEach(recent) { item in
                    Button { choose(item) } label: {
                        VStack(alignment:.leading,spacing:5) {
                            Flag(item:item)
                            Text(item.name).padding(.top,2)
                            Text(item == place ? "当前选择" : "最快的").font(.system(size:12)).foregroundStyle(item == place ? blue : .secondary)
                        }.padding(.leading,16).frame(width:144,height:96,alignment:.leading)
                            .background(.white,in:RoundedRectangle(cornerRadius:21))
                    }.disabled(phase == .pending)
                }
            }.padding(.horizontal,16)
        }.padding(.horizontal,-16)
    }

    var hero: some View {
        ZStack {
            Atlas(place:place)
            LinearGradient(stops:[.init(color:.clear,location:0.46),.init(color:paper.opacity(0.98),location:1)],startPoint:.top,endPoint:.bottom).allowsHitTesting(false)
            VStack(alignment:.trailing) {
                Button { panel = .map } label: {
                    Image(systemName:"arrow.up.right.and.arrow.down.left").font(.system(size:18,weight:.medium))
                        .frame(width:36,height:36).background(.white.opacity(0.6),in:Circle()).overlay(Circle().stroke(.gray.opacity(0.3)))
                }.accessibilityLabel("展开地图")
                Spacer()
                HStack(spacing:12) {
                    let color = phase == .idle ? Color(red:0.63,green:0.11,blue:0.06) : blue
                    Image(systemName:phase == .idle ? "shield.slash.fill" : "checkmark.shield.fill")
                        .font(.system(size:25)).foregroundStyle(color).opacity(phase == .pending ? 0 : 1)
                        .overlay { if phase == .pending { ProgressView() } }
                        .frame(width:48,height:48).background(.white,in:Circle()).background(color.opacity(0.08),in:Circle())
                        .overlay(Circle().fill(color.opacity(0.07)))
                    VStack(alignment:.leading,spacing:3) {
                        Text(place.name + ", " + place.city).font(.system(size:19,weight:.bold))
                        Text(phase == .idle ? "未连接" : phase == .pending ? "模拟连接中…" : "已连接 · 模拟")
                            .font(.system(size:15,weight:.medium)).foregroundStyle(color)
                    }
                    Spacer()
                }.padding(.bottom,12)
                Button(action:connect) {
                    Text(phase == .idle ? (!pro && freeUsed >= 1800 ? "查看会员方案" : "保护连接安全") : phase == .pending ? "取消连接" : "断开连接")
                        .font(.system(size:16,weight:.semibold)).foregroundStyle(.white)
                        .frame(maxWidth:.infinity,minHeight:49).background(blue,in:Capsule())
                }
            }.padding(16)
        }.frame(height:336).clipShape(RoundedRectangle(cornerRadius:22))
            .shadow(color:.black.opacity(0.1),radius:5,y:2)
    }
}
#Preview { Home() }
