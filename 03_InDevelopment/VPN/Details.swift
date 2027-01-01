import SwiftUI

extension Home {
    var tools: some View {
        VStack(spacing:20) {
            Button { panel = .mesh } label: {
                VStack(alignment:.leading,spacing:8) {
                    HStack {
                        Image(systemName:"point.3.connected.trianglepath.dotted").font(.title3)
                        Spacer()
                        Circle().fill(mesh ? blue : .gray.opacity(0.5)).frame(width:5,height:5)
                    }.padding(.bottom,8)
                    Text("网状网络").bold()
                    Text(mesh ? "模拟网络已开启" : "开启以访问已连接的设备").font(.caption).foregroundStyle(.secondary)
                }.padding(16).frame(minHeight:118).background(.white,in:RoundedRectangle(cornerRadius:21))
            }
            Button { panel = .settings } label: {
                HStack(spacing:12) {
                    Image(systemName:"gearshape").font(.title3)
                    VStack(alignment:.leading,spacing:5) {
                        Text("设置").bold()
                        Text("管理你的 VPN 连接偏好设置。").font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                }.padding(16).background(.white,in:RoundedRectangle(cornerRadius:21))
            }
        }
    }

    func dock(_ proxy: ScrollViewProxy) -> some View {
        HStack(spacing:0) {
            ForEach(0..<5) { i in
                Button {
                    withAnimation(.easeInOut(duration:0.28)) {
                        selected = i
                        if i == 4 { panel = .settings }
                        else { proxy.scrollTo(i,anchor:.top) }
                    }
                } label: {
                    Image(systemName:["globe","bolt.shield","scope","square.grid.2x2","person.crop.circle"][i])
                        .font(.system(size:21,weight:.medium)).frame(maxWidth:.infinity,minHeight:54)
                        .background(selected == i ? Color.gray.opacity(0.14) : .clear,in:Capsule())
                }.accessibilityLabel(["首页","连接","统计","工具","我的"][i])
            }
        }.padding(4).background(.regularMaterial,in:Capsule())
            .overlay(Capsule().stroke(.white,lineWidth:1.5))
            .shadow(color:.black.opacity(0.1),radius:20,y:6).padding(.horizontal,21)
    }

    func detail(_ page: Panel) -> some View {
        NavigationStack {
            Group {
                switch page {
                case .places:
                    List {
                        ForEach(Place.all.filter { query.isEmpty || ($0.name+$0.city).contains(query) }) { item in
                            Button { choose(item) } label: {
                                HStack {
                                    Text(item.flag).font(.title2)
                                    Text(item.name + " · " + item.city).foregroundStyle(ink)
                                    Spacer()
                                    if item == place { Image(systemName:"checkmark") }
                                }
                            }.disabled(phase == .pending)
                        }
                    }.searchable(text:$query,prompt:"搜索所有位置")
                    .overlay {
                        if phase == .pending { Text("连接中，请稍后切换").padding().background(.regularMaterial,in:Capsule()) }
                        else if !Place.all.contains(where:{ ($0.name+$0.city).contains(query) }) && !query.isEmpty {
                            ContentUnavailableView("没有匹配的位置",systemImage:"magnifyingglass")
                        }
                    }
                case .map:
                    Atlas(place:place).overlay(alignment:.bottom) {
                        Text(place.city + " · 双指缩放").padding().background(.regularMaterial,in:Capsule()).padding()
                    }
                case .stats:
                    VStack {
                        Statistics(seconds:used)
                        Text("仅统计本次打开应用后的模拟连接时间。").font(.footnote).foregroundStyle(.secondary)
                    }.padding().frame(maxHeight:.infinity).background(paper)
                case .plan:
                    Form {
                        Section("VPN") {
                            Text("免费体验 · 剩余 " + remaining)
                            Toggle("体验不限时会员",isOn:$pro)
                                .onChange(of:pro) { _,enabled in if !enabled && used >= 1800 { phase = .idle } }
                        }
                        Text("仅供界面演示，不会发起真实订阅或扣费。")
                    }
                case .mesh:
                    Form { Toggle("模拟网状网络",isOn:$mesh); Text("演示模式下不会访问其他设备。") }
                case .settings:
                    Form {
                        Toggle("切换位置前确认",isOn:$confirm)
                        LabeledContent("当前方案",value:pro ? "体验会员" : "免费")
                        Text("VPN 首页演示版。所有连接均为模拟，不会改变设备的网络或提供 VPN 保护。").foregroundStyle(.secondary)
                    }
                }
            }.navigationTitle(page.rawValue).navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement:.confirmationAction) { Button("完成") { panel = nil } } }
        }.presentationDragIndicator(.visible)
    }
}

struct Statistics: View {
    let seconds: Int
    var day: Int { Calendar.current.component(.weekday, from:Date()) - 1 }
    func duration(_ n:Int) -> String {
        if n == 0 { return "0 小时" }
        return n < 60 ? "\(n) 秒" : "\(n/60) 分钟"
    }
    var body: some View {
        VStack(alignment:.leading,spacing:14) {
            HStack {
                Image(systemName:"globe").font(.title2).foregroundStyle(blue)
                    .frame(width:40,height:40).background(.linearGradient(colors:[paper,Color(white:0.92)],startPoint:.top,endPoint:.bottom),in:RoundedRectangle(cornerRadius:9))
                    .shadow(color:.black.opacity(0.16),radius:4,y:2)
                Text("VPN 连接时长").font(.system(size:16,weight:.semibold))
            }
            HStack { Text("每日平均").foregroundStyle(.secondary); Text(duration(seconds/(day+1))) }
            HStack(alignment:.top,spacing:0) {
                VStack(alignment:.leading) {
                    Text("24 小时")
                    Spacer()
                    Text("平均").foregroundStyle(blue)
                }.frame(height:157)
                HStack(spacing:0) {
                    ForEach(0..<7) { i in
                        VStack(spacing:8) {
                            RoundedRectangle(cornerRadius:2).fill(paper).frame(width:8,height:140)
                                .overlay(alignment:.bottom) {
                                    if i == day {
                                        RoundedRectangle(cornerRadius:2).fill(seconds == 0 ? .gray.opacity(0.4) : blue)
                                            .frame(height:max(3,min(140,Double(seconds)*140/86400)))
                                    }
                                }
                            Text(["日","一","二","三","四","五","六"][i]).foregroundStyle(i == day ? ink : .gray)
                        }.frame(maxWidth:.infinity)
                    }
                }.background {
                    Canvas { c,s in
                        for y in [0.0,140-min(140,Double(seconds/(day+1))*140/86400)] {
                            var line = Path()
                            line.move(to:.init(x:0,y:y))
                            line.addLine(to:.init(x:s.width,y:y))
                            c.stroke(line,with:.color(y == 0 ? .gray.opacity(0.25) : blue),style:StrokeStyle(lineWidth:1,dash:[4,7]))
                        }
                    }
                }.padding(.top,8)
            }.font(.caption).padding(.vertical,14)
            HStack {
                ForEach([true,false],id:\.self) { active in
                    HStack {
                        Circle().fill(active ? blue : .gray.opacity(0.4)).frame(width:8,height:8)
                        Text(active ? duration(seconds) + " 已连接" : "未记录")
                    }.font(.caption).padding(.horizontal,10).padding(.vertical,4).background(Color(white:0.93),in:Capsule())
                }
            }
        }.padding(16).background(.white,in:RoundedRectangle(cornerRadius:21))
    }
}
