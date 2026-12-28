import SwiftUI
import SceneKit
import UIKit

// 《暖橙峡谷》全新重写 · 作者 赵鹏飞（暖橙色的飞）
// 王者式 MOBA 结构：开屏 → 登录 → 大厅 → 选英雄 → 3D峡谷5v5
// 英雄 / 技能 / 数值 / 故事全部原创

enum Theme {
    static let navy = Color(red: 0.05, green: 0.09, blue: 0.22)
    static let navy2 = Color(red: 0.09, green: 0.16, blue: 0.38)
    static let gold = Color(red: 0.98, green: 0.78, blue: 0.32)
    static let goldDeep = Color(red: 0.85, green: 0.55, blue: 0.12)
    static let cyan = Color(red: 0.35, green: 0.85, blue: 1.0)
    static let red = Color(red: 0.92, green: 0.25, blue: 0.22)
}

struct Hero: Identifiable {
    let id: String, name: String, title: String, role: String, emoji: String
    let hp: Int, atk: Int, speed: Double
    let s1: String, s1Desc: String, s2: String, s2Desc: String
    let ult: String, ultDesc: String, story: String
    let price: Int // 0 免费碎片，>0 打赏价
}
let heroes: [Hero] = [
    Hero(id: "lingfeng", name: "凌锋", title: "橙刃剑圣", role: "战士", emoji: "⚔️",
         hp: 3200, atk: 210, speed: 8.2,
         s1: "裂空斩", s1Desc: "剑气横扫身前敌人", s2: "疾风步", s2Desc: "加速并强化普攻",
         ult: "万剑归宗", ultDesc: "大范围剑雨毁灭打击",
         story: "黄金橙树守卫队长，裂隙之夜一剑斩断混沌触手。", price: 0),
    Hero(id: "aurora", name: "奥罗拉", title: "星尘法皇", role: "法师", emoji: "🧙",
         hp: 2400, atk: 265, speed: 7.8,
         s1: "星尘弹", s1Desc: "发射星尘法球", s2: "陨石术", s2Desc: "召唤陨石砸向敌人",
         ult: "星河倾泻", ultDesc: "超大范围星雨",
         story: "观星塔最后传人，预言十九枚英雄之心重聚之日。", price: 0),
    Hero(id: "manyue", name: "满月", title: "苍穹射手", role: "射手", emoji: "🏹",
         hp: 2500, atk: 245, speed: 8.5,
         s1: "穿云箭", s1Desc: "直线穿透箭矢", s2: "箭雨", s2Desc: "范围箭雨压制",
         ult: "万箭穿心", ultDesc: "全屏箭雨",
         story: "边境猎手之女，满月之夜一箭射落毒雾部落战旗。", price: 0),
    Hero(id: "tiebi", name: "铁壁", title: "圣盾坦克", role: "坦克", emoji: "🛡️",
         hp: 4700, atk: 150, speed: 7.5,
         s1: "盾击", s1Desc: "击退身前敌人", s2: "圣光壁垒", s2Desc: "回血并加速",
         ult: "大地崩裂", ultDesc: "范围震击",
         story: "王国第一面盾，部落围城七日未退一步。", price: 0),
    Hero(id: "yecha", name: "夜叉", title: "影橘刺客", role: "刺客", emoji: "🥷",
         hp: 2600, atk: 295, speed: 9.4,
         s1: "影袭", s1Desc: "突进斩击", s2: "影分身", s2Desc: "分身环绕伤害",
         ult: "千刃绝杀", ultDesc: "大范围千刃",
         story: "裂隙中长大的孤儿，出手从不见第二刀。", price: 6),
    Hero(id: "anna", name: "安娜", title: "圣光祭司", role: "辅助", emoji: "⛪",
         hp: 2850, atk: 170, speed: 8.0,
         s1: "圣光弹", s1Desc: "伤害并减速", s2: "治愈之光", s2Desc: "回复生命",
         ult: "天使降临", ultDesc: "大范围圣光",
         story: "神殿祭司，以自身为烛照亮王国撤退之路。", price: 3),
    Hero(id: "fentian", name: "焚天", title: "炎龙骑士", role: "战士", emoji: "🐉",
         hp: 3600, atk: 255, speed: 8.0,
         s1: "龙息", s1Desc: "扇形火焰喷吐", s2: "龙翼冲锋", s2Desc: "冲锋击退",
         ult: "焚天灭世", ultDesc: "全屏龙焰",
         story: "与炎龙缔约的骑士，龙息所至皆为灰烬。", price: 12),
    Hero(id: "aisalin", name: "艾莎琳", title: "霜雪女王", role: "法师", emoji: "❄️",
         hp: 2700, atk: 280, speed: 7.9,
         s1: "冰封术", s1Desc: "冰冻范围敌人", s2: "霜雪领域", s2Desc: "持续冰霜伤害",
         ult: "极寒王座", ultDesc: "全屏冰封",
         story: "封印北境的女王，冰封王座只属于她。赛季限定。", price: 18),
]

final class Store: ObservableObject {
    @Published var user = UserDefaults.standard.string(forKey: "oh_user") ?? ""
    @Published var coins = 888
    @Published var gems = 68
    @Published var fragments = 12
    @Published var rank = "青铜 III"
    @Published var wins = 0
    @Published var owned: Set<String> = ["lingfeng", "aurora", "manyue", "tiebi"]
    func login(_ name: String) {
        user = name
        UserDefaults.standard.set(name, forKey: "oh_user")
    }
}

struct UpdateInfo: Decodable {
    var version: String
    var build: Int
    var forceUpdate: Bool
    var title: String
    var notes: [String]
    var downloadURL: String
}

struct ContentView: View {
    @StateObject var store = Store()
    @State var update: UpdateInfo? = nil
    let currentBuild = 2
    @State var stage = 0 // 0开屏 1登录 2大厅
    var body: some View {
        ZStack {
            Theme.navy.ignoresSafeArea()
            if stage == 0 { SplashView { stage = 1 } }
            else if stage == 1 { LoginView(store: store) { stage = 2 } }
            else { LobbyView(store: store) }
            if let update = update {
                updateSheet(update)
            }
        }
        .onAppear { checkUpdate() }
    }
    func checkUpdate() {
        guard let url = URL(string: "https://raw.githubusercontent.com/zpf0523/OrangeHonor/main/version.json") else { return }
        URLSession.shared.dataTask(with: url) { data, _, _ in
            guard let data = data,
                  let info = try? JSONDecoder().decode(UpdateInfo.self, from: data),
                  info.build > currentBuild else { return }
            DispatchQueue.main.async { update = info }
        }.resume()
    }
    func updateSheet(_ info: UpdateInfo) -> some View {
        VStack(spacing: 14) {
            Text("🎉 发现新版本 v\(info.version)").font(.title2.bold()).foregroundColor(.white)
            Text(info.title).font(.headline).foregroundColor(Theme.gold)
            VStack(alignment: .leading, spacing: 6) {
                ForEach(info.notes, id: \.self) { note in
                    Text("· \(note)").font(.subheadline).foregroundColor(.white.opacity(0.92))
                }
            }
            HStack(spacing: 14) {
                if !info.forceUpdate {
                    CutButton(title: "稍后再说", colors: [Color.gray, Color(white: 0.35)], width: 180, height: 52) {
                        update = nil
                    }
                }
                CutButton(title: "立即更新", width: 220, height: 52) {
                    if let url = URL(string: info.downloadURL), !info.downloadURL.isEmpty {
                        UIApplication.shared.open(url)
                    }
                }
            }
        }
        .padding(28)
        .background(Theme.navy2.opacity(0.97)).clipShape(CutShape())
        .overlay(CutShape().stroke(Theme.gold, lineWidth: 1.5))
        .shadow(color: .black.opacity(0.6), radius: 20)
        .padding(.horizontal, 80)
    }
}

// 王者式切角按钮
struct CutButton: View {
    var title: String
    var colors: [Color] = [Theme.gold, Theme.goldDeep]
    var width: CGFloat = 320
    var height: CGFloat = 62
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.title3.bold()).foregroundColor(.white)
                .shadow(color: .black.opacity(0.45), radius: 2, y: 1)
                .frame(width: width, height: height)
                .background(LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom))
                .clipShape(CutShape())
                .overlay(CutShape().stroke(Color.white.opacity(0.75), lineWidth: 1.5))
                .shadow(color: colors.first?.opacity(0.65) ?? .clear, radius: 12)
        }
    }
}
struct CutShape: Shape {
    func path(in rect: CGRect) -> Path {
        let c: CGFloat = 16
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + c, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX - c, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

struct SplashView: View {
    var onDone: () -> Void
    @State var progress: Double = 0
    @State var scale: CGFloat = 0.7
    let tips = ["正在加载暖橙峡谷…", "正在集结英雄…", "正在开启排位赛…", "正在连接王国…"]
    var body: some View {
        ZStack {
            if let img = UIImage(named: "Cover") {
                Image(uiImage: img).resizable().scaledToFill().ignoresSafeArea()
            }
            LinearGradient(colors: [.clear, .black.opacity(0.78)],
                           startPoint: .center, endPoint: .bottom).ignoresSafeArea()
            VStack(spacing: 12) {
                Spacer()
                Text("暖橙色的飞 出品").font(.headline).foregroundColor(.white.opacity(0.92))
                Text("暖 橙 峡 谷")
                    .font(.system(size: 68, weight: .black)).foregroundColor(.white)
                    .shadow(color: Theme.gold, radius: 20)
                    .scaleEffect(scale)
                Text("ORANGE HONOR · 5V5 MOBA")
                    .font(.subheadline.bold()).foregroundColor(Theme.gold)
                Spacer()
                Text(tips[min(Int(progress * 4), 3)]).font(.footnote).foregroundColor(.white.opacity(0.9))
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.22)).frame(width: 560, height: 12)
                    Capsule().fill(LinearGradient(colors: [Theme.cyan, Theme.gold],
                                                  startPoint: .leading, endPoint: .trailing))
                        .frame(width: 560 * progress, height: 12)
                }
                Text("加载中 \(Int(progress * 100))%").font(.caption).foregroundColor(.white.opacity(0.8))
                    .padding(.bottom, 24)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.55)) { scale = 1 }
            Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { t in
                progress += Double.random(in: 0.014...0.032)
                if progress >= 1 { t.invalidate(); onDone() }
            }
        }
    }
}

struct LoginView: View {
    @ObservedObject var store: Store
    var onLogin: () -> Void
    @State var account = ""
    @State var agreed = true
    var body: some View {
        ZStack {
            if let img = UIImage(named: "Cover") {
                Image(uiImage: img).resizable().scaledToFill().ignoresSafeArea()
            }
            LinearGradient(colors: [Color.black.opacity(0.12), Theme.navy.opacity(0.92)],
                           startPoint: .top, endPoint: .bottom).ignoresSafeArea()
            VStack(spacing: 16) {
                Spacer()
                Text("暖 橙 峡 谷").font(.system(size: 54, weight: .black))
                    .foregroundColor(.white).shadow(color: Theme.gold, radius: 18)
                Text("选择你的英雄，决战峡谷之巅").foregroundColor(Theme.gold).font(.headline)
                Spacer()
                HStack(spacing: 14) {
                    CutButton(title: "💬 微信登录", colors: [Color.green, Color(red: 0.1, green: 0.6, blue: 0.25)],
                              width: 240, height: 58) {
                        store.login("暖橙玩家"); onLogin()
                    }
                    CutButton(title: "🐧 QQ登录", colors: [Theme.cyan, Color.blue],
                              width: 240, height: 58) {
                        store.login("峡谷召唤师"); onLogin()
                    }
                }
                HStack(spacing: 10) {
                    TextField("输入账号（游客）", text: $account)
                        .padding(.horizontal, 16).frame(width: 330, height: 52)
                        .background(Color.white.opacity(0.92)).cornerRadius(10)
                        .autocapitalization(.none)
                    CutButton(title: "进入游戏", width: 170, height: 52) {
                        store.login(account.isEmpty ? "游客" : account); onLogin()
                    }
                }
                HStack(spacing: 8) {
                    Image(systemName: agreed ? "checkmark.square.fill" : "square")
                        .foregroundColor(Theme.gold)
                        .onTapGesture { agreed.toggle() }
                    Text("我已阅读并同意《用户协议》与《隐私政策》")
                        .font(.caption).foregroundColor(.white.opacity(0.85))
                }
                Text("作者：赵鹏飞（暖橙色的飞）· 微信 zhaopengfei6969 · QQ 3581865845")
                    .font(.caption2).foregroundColor(.white.opacity(0.7))
                    .padding(.bottom, 18)
            }
        }
    }
}

struct LobbyView: View {
    @ObservedObject var store: Store
    @State var tab = "大厅"
    @State var showMatch = false
    var body: some View {
        ZStack {
            if let img = UIImage(named: "Lobby") {
                Image(uiImage: img).resizable().scaledToFill().ignoresSafeArea()
            }
            LinearGradient(colors: [Theme.navy.opacity(0.28), Theme.navy.opacity(0.88)],
                           startPoint: .top, endPoint: .bottom).ignoresSafeArea()
            GeometryReader { geo in
            VStack(spacing: 0) {
                topBar
                if tab == "大厅" { lobbyMain }
                else if tab == "英雄" { heroList }
                else if tab == "商城" { shopList }
                else if tab == "活动" { activityView }
                else if tab == "背包" { backpackView }
                else { profileView }
                bottomNav
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .scaleEffect(min(1, geo.size.height / 430))
            }
            if showMatch {
                MatchView(store: store) { showMatch = false }
            }
        }
    }
    var topBar: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(LinearGradient(colors: [Theme.gold, Theme.goldDeep],
                                             startPoint: .top, endPoint: .bottom))
                    .frame(width: 56, height: 56)
                    .overlay(Circle().stroke(Color.white, lineWidth: 2))
                Text("🍊").font(.system(size: 30))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(store.user).font(.headline).foregroundColor(.white)
                Text("🏆 \(store.rank) · 胜场 \(store.wins)")
                    .font(.caption).foregroundColor(Theme.gold)
            }
            Spacer()
            currencyPill("🪙", store.coins)
            currencyPill("💎", store.gems)
            currencyPill("🧩", store.fragments)
        }.padding(.horizontal, 54).padding(.vertical, 10)
    }
    func currencyPill(_ icon: String, _ value: Int) -> some View {
        HStack(spacing: 5) {
            Text(icon)
            Text("\(value)").font(.subheadline.bold()).foregroundColor(.white)
            Text("+").font(.headline).foregroundColor(Theme.gold)
        }
        .padding(.horizontal, 14).padding(.vertical, 7)
        .background(Color.black.opacity(0.55)).cornerRadius(16)
        .overlay(Capsule().stroke(Theme.gold.opacity(0.55), lineWidth: 1))
    }
    var lobbyMain: some View {
        VStack(spacing: 10) {
            HStack(alignment: .top, spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("📢 活动：霜雪女王降临，赛季手册开启！")
                        .font(.caption.bold()).foregroundColor(.white)
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(Color.black.opacity(0.55)).cornerRadius(12)
                    Text("好友在线 3 · 战队招募中")
                        .font(.caption).foregroundColor(Theme.gold)
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(Color.black.opacity(0.45)).cornerRadius(12)
                }
                Spacer()
                VStack(spacing: 10) {
                    posterCard("Event", "❄️ 霜雪女王", "赛季限定 · 活动") { tab = "活动" }
                    posterCard("Skin", "🐉 焚天·龙焰皮肤", "商城热卖") { tab = "商城" }
                    posterCard("Heroes", "🦸 英雄图鉴", "8位原创英雄") { tab = "英雄" }
                }
            }
            CutButton(title: "⚔️ 对战 BATTLE    🏆 排位 RANKING", colors: [Color.orange, Theme.red],
                      width: 540, height: 66) { showMatch = true }
            HStack(spacing: 16) {
                modeCard("🏆", "排位赛", store.rank) { showMatch = true }
                modeCard("🎮", "匹配赛", "5v5 峡谷") { showMatch = true }
                modeCard("📘", "赛季手册", "S1 霜雪王座") { tab = "商城" }
                modeCard("🎁", "每日奖励", "登录领碎片") { tab = "商城" }
            }
            Spacer()
        }.padding(.horizontal, 54)
    }
    func posterCard(_ image: String, _ title: String, _ sub: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ZStack(alignment: .bottomLeading) {
                if let img = UIImage(named: image) {
                    Image(uiImage: img).resizable().scaledToFill()
                        .frame(width: 280, height: 60).clipped()
                }
                LinearGradient(colors: [.clear, .black.opacity(0.78)], startPoint: .top, endPoint: .bottom)
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).font(.subheadline.bold()).foregroundColor(.white)
                    Text(sub).font(.caption2).foregroundColor(Theme.gold)
                }.padding(9)
            }
            .frame(width: 280, height: 60).clipShape(CutShape())
            .overlay(CutShape().stroke(Theme.gold.opacity(0.65), lineWidth: 1.2))
        }
    }
    func modeCard(_ icon: String, _ title: String, _ sub: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 5) {
                Text(icon).font(.title)
                Text(title).font(.headline).foregroundColor(.white)
                Text(sub).font(.caption).foregroundColor(Theme.gold)
            }
            .frame(width: 170, height: 82)
            .background(LinearGradient(colors: [Theme.navy2.opacity(0.92), Theme.navy.opacity(0.92)],
                                       startPoint: .top, endPoint: .bottom))
            .clipShape(CutShape())
            .overlay(CutShape().stroke(Theme.gold.opacity(0.65), lineWidth: 1.2))
        }
    }
    var heroList: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                ForEach(heroes) { hero in
                    VStack(spacing: 9) {
                        Text(hero.emoji).font(.system(size: 72))
                            .frame(width: 120, height: 120)
                            .background(RadialGradient(colors: [Theme.gold.opacity(0.55), Theme.navy2],
                                                       center: .center, startRadius: 8, endRadius: 85))
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Theme.gold, lineWidth: 2))
                        Text("\(hero.title)·\(hero.name)").font(.headline).foregroundColor(.white)
                        Text("\(hero.role) · ❤️\(hero.hp) ⚔️\(hero.atk)")
                            .font(.caption).foregroundColor(Theme.gold)
                        Text(hero.story).font(.caption2).foregroundColor(.white.opacity(0.85))
                            .multilineTextAlignment(.center).frame(height: 44)
                        Text("【\(hero.s1)】【\(hero.s2)】").font(.caption).foregroundColor(Theme.cyan)
                        Text("大招【\(hero.ult)】").font(.caption.bold()).foregroundColor(.orange)
                        if store.owned.contains(hero.id) {
                            CutButton(title: "出战", width: 180, height: 48) { showMatch = true }
                        } else {
                            CutButton(title: hero.price > 0 ? "¥\(hero.price) 解锁" : "80碎片合成",
                                      colors: [Color.pink, Color.purple], width: 180, height: 48) {
                                store.owned.insert(hero.id)
                            }
                        }
                    }
                    .frame(width: 250).padding(16)
                    .background(Theme.navy2.opacity(0.88)).clipShape(CutShape())
                    .overlay(CutShape().stroke(Theme.gold.opacity(0.5), lineWidth: 1))
                }
            }.padding(20)
        }
    }
    var shopList: some View {
        ScrollView {
            VStack(spacing: 12) {
                shopRow("🎁 每日登录奖励", "随机英雄碎片 x1 + 金币300", "领取") {
                    store.fragments += 1; store.coins += 300
                }
                shopRow("📘 赛季手册 S1", "免费自选碎片 / 付费得霜雪女王", "¥18") {
                    store.owned.insert("aisalin")
                }
                shopRow("👑 王国月卡", "立即钻石+30", "¥18") { store.gems += 30 }
                shopRow("🧩 英雄碎片 x10", "80片合成任意英雄", "💎30") {
                    if store.gems >= 30 { store.gems -= 30; store.fragments += 10 }
                }
                shopRow("🪙 金币 x1000", "商城通用货币", "💎20") {
                    if store.gems >= 20 { store.gems -= 20; store.coins += 1000 }
                }
                shopRow("❤️ 打赏作者", "微信扫码支持赵鹏飞（暖橙色的飞）", "微信 zhaopengfei6969") {}
            }.padding(20)
        }
    }
    func shopRow(_ title: String, _ desc: String, _ price: String, action: @escaping () -> Void) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline).foregroundColor(.white)
                Text(desc).font(.caption).foregroundColor(.white.opacity(0.8))
            }
            Spacer()
            CutButton(title: price, width: 190, height: 48, action: action)
        }
        .padding(16).background(Theme.navy2.opacity(0.88)).clipShape(CutShape())
    }
    var profileView: some View {
        VStack(spacing: 16) {
            Spacer()
            ZStack {
                Circle().fill(LinearGradient(colors: [Theme.gold, Theme.goldDeep],
                                             startPoint: .top, endPoint: .bottom))
                    .frame(width: 110, height: 110)
                    .overlay(Circle().stroke(Color.white, lineWidth: 3))
                Text("🍊").font(.system(size: 58))
                Text(store.rank).font(.caption2.bold()).foregroundColor(.white)
                    .padding(.horizontal, 10).padding(.vertical, 3)
                    .background(Color.purple).cornerRadius(8)
                    .offset(y: 58)
            }
            Text(store.user).font(.title2.bold()).foregroundColor(.white)
            Text("称号：峡谷拓荒者 · 胜场 \(store.wins) · 英雄 \(store.owned.count)/\(heroes.count)")
                .foregroundColor(Theme.gold)
            Text("「种出一个王国，决战峡谷之巅！」").italic().foregroundColor(.white.opacity(0.85))
            CutButton(title: "联系作者 / Bug反馈", width: 340, height: 54) {
                UIPasteboard.general.string = "zhaopengfei6969"
            }
            Text("点上方复制作者微信 zhaopengfei6969").font(.caption).foregroundColor(.white.opacity(0.7))
            Spacer()
        }
    }
    var activityView: some View {
        ScrollView {
            VStack(spacing: 14) {
                if let img = UIImage(named: "Event") {
                    Image(uiImage: img).resizable().scaledToFill()
                        .frame(height: 230).clipped().cornerRadius(18)
                        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Theme.gold, lineWidth: 1.5))
                }
                shopRow("❄️ S1 霜雪王座赛季", "完成任务得赛季积分，20级领霜雪女王", "去完成") { store.fragments += 2 }
                shopRow("🎁 每日签到", "7天签到领英雄碎片与钻石", "签到") { store.gems += 5 }
                shopRow("🏆 排位冲刺", "连胜得加星卡与金币", "去排位") { showMatch = true }
                shopRow("🧩 碎片商店", "80碎片合成任意英雄", "兑换") { tab = "英雄" }
            }.padding(20)
        }
    }
    var backpackView: some View {
        ScrollView {
            VStack(spacing: 12) {
                shopRow("🎫 英雄体验卡 x3", "夜叉/安娜/焚天各1张", "使用") { store.owned.insert("yecha") }
                shopRow("⭐ 加星卡 x2", "排位输了不掉星", "已拥有") {}
                shopRow("🧩 英雄碎片 x\(store.fragments)", "集齐80合成英雄", "去合成") { tab = "英雄" }
                shopRow("🪙 金币 x\(store.coins)", "商城通用", "去商城") { tab = "商城" }
                shopRow("💎 钻石 x\(store.gems)", "购买皮肤与月卡", "去商城") { tab = "商城" }
            }.padding(20)
        }
    }
    var bottomNav: some View {
        HStack(spacing: 0) {
            ForEach(["大厅", "英雄", "活动", "商城", "背包", "主页"], id: \.self) { t in
                Button { tab = t } label: {
                    VStack(spacing: 2) {
                        Text(t == "大厅" ? "🏠" : t == "英雄" ? "🦸" : t == "活动" ? "🎉" : t == "商城" ? "🛒" : t == "背包" ? "🎒" : "👤")
                            .font(.title3)
                        Text(t).font(.caption.bold())
                    }
                    .foregroundColor(tab == t ? Theme.gold : .white.opacity(0.7))
                    .frame(maxWidth: .infinity).padding(.vertical, 9)
                    .background(tab == t ? Color.white.opacity(0.14) : Color.clear)
                }
            }
        }
        .background(Theme.navy.opacity(0.96))
        .overlay(Rectangle().fill(Theme.gold.opacity(0.5)).frame(height: 1), alignment: .top)
    }
}

struct Equipment: Identifiable {
    let id: String, name: String, emoji: String, price: Int
    let atk: Int, hp: Int, speed: Double, desc: String
}
let equipments: [Equipment] = [
    Equipment(id: "wujin", name: "橙皇断空刃", emoji: "🗡️", price: 2140, atk: 120, hp: 0, speed: 0,
              desc: "传说中混沌橙皇的佩剑，剑身封存着黄金橙树的光。攻击+120，暴击率+20%，暴击效果+40%，一刀下去橙光裂空。"),
    Equipment(id: "pojun", name: "裂军重剑", emoji: "⚔️", price: 2950, atk: 180, hp: 0, speed: 0,
              desc: "部落战争中斩断千军的重剑。攻击+180，对生命低于50%的敌人伤害+30%，残血收割神器。"),
    Equipment(id: "zongshi", name: "橙树宗师印", emoji: "🔱", price: 2100, atk: 80, hp: 400, speed: 0.3,
              desc: "黄金橙树赐予宗师的印记。攻击+80，生命+400，移速+5%，释放技能后普攻强化。"),
    Equipment(id: "buxiang", name: "黑石壁垒甲", emoji: "🛡️", price: 2180, atk: 0, hp: 1200, speed: 0,
              desc: "黑石部落的镇族铠甲。生命+1200，物理防御大幅提升，被攻击时降低敌方攻速。"),
    Equipment(id: "baozhe", name: "炎龙暴烈铠", emoji: "🔥", price: 1950, atk: 40, hp: 900, speed: 0,
              desc: "炎龙鳞片锻造的铠甲。生命+900，攻击+40，每次受击叠加攻击与移速，越打越凶。"),
    Equipment(id: "xianxue", name: "血橙饮血刀", emoji: "🩸", price: 1800, atk: 100, hp: 0, speed: 0,
              desc: "饮血的橙红长刀。攻击+100，物理吸血+25%，打架回血，站撸不死。"),
    Equipment(id: "huitian", name: "星尘回天杖", emoji: "🪄", price: 2300, atk: 160, hp: 0, speed: 0,
              desc: "观星塔传承法杖。法术攻击+160，技能伤害提升，星尘环绕护体。"),
    Equipment(id: "xianzhe", name: "霜雪贤者典", emoji: "📖", price: 2990, atk: 200, hp: 800, speed: 0,
              desc: "霜雪女王的魔法典籍。法术攻击+200，生命+800，法师毕业神装。"),
    Equipment(id: "jifeng", name: "风行者之靴", emoji: "👟", price: 710, atk: 0, hp: 0, speed: 0.9,
              desc: "风行者疾风的靴子。移速大幅提升，脱战后额外加速，支援游走神器。"),
    Equipment(id: "fuhuo", name: "凤凰涅槃衣", emoji: "👼", price: 2080, atk: 0, hp: 600, speed: 0,
              desc: "不死凤凰羽毛织就。生命+600，死亡后原地复活一次，逆天改命。"),
]

// MARK: - 对局：选英雄 + 3D峡谷
struct MatchView: View {
    @ObservedObject var store: Store
    var onClose: () -> Void
    @State var selected: Hero? = nil
    @State var phase = 0 // 0选英雄 1匹配中 2加载中 3对局
    @State var matched = 0
    @State var loadProgress: Double = 0
    @State var controller: Canyon3D? = nil
    @State var hp = 0; @State var maxHp = 1; @State var gold = 300
    @State var level = 1; @State var kills = 0; @State var deaths = 0; @State var ultCd = 0
    @State var result: String? = nil
    @State var joy = CGSize.zero
    @State var showShop = false
    @State var ownedEquip: [String] = []
    var body: some View {
        ZStack {
            Theme.navy.ignoresSafeArea()
            if phase == 1 {
                matchingView
            } else if phase == 2, let hero = selected {
                loadingView(hero)
            } else if phase == 3, let hero = selected {
                battle(hero)
            } else {
                heroSelect
            }
        }
    }
    var heroSelect: some View {
        VStack(spacing: 14) {
            HStack {
                Button("‹ 返回大厅") { onClose() }.foregroundColor(.white)
                Spacer()
                Text("选择英雄").font(.title2.bold()).foregroundColor(.white)
                Spacer()
                Text("🏆 \(store.rank)").foregroundColor(Theme.gold).font(.subheadline.bold())
            }.padding(.horizontal, 20).padding(.top, 12)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(heroes) { hero in
                        VStack(spacing: 9) {
                            Text(hero.emoji).font(.system(size: 68))
                                .frame(width: 112, height: 112)
                                .background(RadialGradient(colors: [Theme.gold.opacity(0.6), Theme.navy2],
                                                           center: .center, startRadius: 8, endRadius: 80))
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Theme.gold, lineWidth: 2))
                            Text("\(hero.title)·\(hero.name)").font(.headline).foregroundColor(.white)
                            Text("\(hero.role) ❤️\(hero.hp) ⚔️\(hero.atk)")
                                .font(.caption).foregroundColor(Theme.gold)
                            Text("【\(hero.s1)】\(hero.s1Desc)").font(.caption2).foregroundColor(.white.opacity(0.88))
                            Text("【\(hero.s2)】\(hero.s2Desc)").font(.caption2).foregroundColor(.white.opacity(0.88))
                            Text("大招【\(hero.ult)】\(hero.ultDesc)").font(.caption2.bold()).foregroundColor(.orange)
                            CutButton(title: store.owned.contains(hero.id) ? "确认出战" : "未拥有",
                                      width: 190, height: 50) {
                                if store.owned.contains(hero.id) { selected = hero; startMatching() }
                            }
                        }
                        .frame(width: 256).padding(16)
                        .background(Theme.navy2.opacity(0.92)).clipShape(CutShape())
                        .overlay(CutShape().stroke(Theme.gold.opacity(0.55), lineWidth: 1.2))
                    }
                }.padding(20)
            }
            Text("敌军还有5秒到达战场，碾碎他们！").foregroundColor(Theme.gold).font(.headline)
                .padding(.bottom, 16)
        }
    }
    func startMatching() {
        phase = 1; matched = 1
        Timer.scheduledTimer(withTimeInterval: 0.55, repeats: true) { t in
            matched += Int.random(in: 1...2)
            if matched >= 10 {
                matched = 10; t.invalidate()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { startLoading() }
            }
        }
    }
    func startLoading() {
        phase = 2; loadProgress = 0
        Timer.scheduledTimer(withTimeInterval: 0.06, repeats: true) { t in
            loadProgress += Double.random(in: 0.012...0.03)
            if loadProgress >= 1 { t.invalidate(); phase = 3 }
        }
    }
    var matchingView: some View {
        VStack(spacing: 22) {
            Spacer()
            Text("⚔️ 正在匹配对局").font(.system(size: 40, weight: .black)).foregroundColor(.white)
            Text("排位赛 · 5v5 峡谷 · \(store.rank)").foregroundColor(Theme.gold).font(.headline)
            HStack(spacing: 14) {
                ForEach(0..<10, id: \.self) { i in
                    VStack(spacing: 6) {
                        ZStack {
                            Circle().fill(i < matched
                                          ? LinearGradient(colors: [Theme.gold, Theme.goldDeep], startPoint: .top, endPoint: .bottom)
                                          : LinearGradient(colors: [Color.gray.opacity(0.5), Color.gray.opacity(0.3)], startPoint: .top, endPoint: .bottom))
                                .frame(width: 64, height: 64)
                                .overlay(Circle().stroke(i < 5 ? Theme.cyan : Theme.red, lineWidth: 2.5))
                            Text(i < matched ? heroes[i % heroes.count].emoji : "？").font(.title)
                        }
                        Text(i < matched ? "已就绪" : "匹配中").font(.caption2)
                            .foregroundColor(i < matched ? .green : .white.opacity(0.6))
                    }
                }
            }
            Text("已匹配 \(matched)/10").font(.title3.bold()).foregroundColor(.white)
            CutButton(title: "取消匹配", colors: [Color.gray, Color(white: 0.35)], width: 220, height: 52) {
                phase = 0; selected = nil
            }
            Spacer()
        }
    }
    func loadingView(_ hero: Hero) -> some View {
        ZStack {
            if let img = UIImage(named: "Lobby") {
                Image(uiImage: img).resizable().scaledToFill().ignoresSafeArea()
            }
            Color.black.opacity(0.45).ignoresSafeArea()
            VStack(spacing: 18) {
                Text("暖 橙 峡 谷").font(.system(size: 44, weight: .black)).foregroundColor(.white)
                    .shadow(color: Theme.gold, radius: 14)
                HStack(spacing: 26) {
                    VStack(spacing: 8) {
                        ForEach(0..<5, id: \.self) { i in
                            loadingRow(heroes[(i + 1) % heroes.count], blue: true,
                                       done: loadProgress > Double(i) * 0.18)
                        }
                    }
                    Text("VS").font(.system(size: 52, weight: .black)).foregroundColor(Theme.gold)
                        .shadow(color: .orange, radius: 12)
                    VStack(spacing: 8) {
                        ForEach(0..<5, id: \.self) { i in
                            loadingRow(heroes[i % heroes.count], blue: false,
                                       done: loadProgress > Double(i) * 0.18 + 0.08)
                        }
                    }
                }
                Text("你选择了 \(hero.title)·\(hero.name)「\(hero.ult)」")
                    .font(.headline).foregroundColor(Theme.gold)
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.22)).frame(width: 620, height: 14)
                    Capsule().fill(LinearGradient(colors: [Theme.cyan, Theme.gold],
                                                  startPoint: .leading, endPoint: .trailing))
                        .frame(width: 620 * loadProgress, height: 14)
                }
                Text("正在进入峡谷… \(Int(loadProgress * 100))%")
                    .font(.subheadline).foregroundColor(.white)
            }.padding(.vertical, 16)
        }
    }
    func loadingRow(_ hero: Hero, blue: Bool, done: Bool) -> some View {
        HStack(spacing: 10) {
            Text(hero.emoji).font(.title3)
            VStack(alignment: .leading, spacing: 1) {
                Text("\(hero.name) · \(hero.role)").font(.caption.bold()).foregroundColor(.white)
                Text(done ? "加载完成 ✓" : "加载中…").font(.caption2)
                    .foregroundColor(done ? .green : .white.opacity(0.65))
            }
            Spacer()
        }
        .padding(.horizontal, 12).padding(.vertical, 7)
        .frame(width: 230)
        .background((blue ? Theme.cyan : Theme.red).opacity(0.22)).clipShape(CutShape())
        .overlay(CutShape().stroke((blue ? Theme.cyan : Theme.red).opacity(0.7), lineWidth: 1))
    }
    func battle(_ hero: Hero) -> some View {
        GeometryReader { geo in
            ZStack {
                if let controller = controller {
                    CanyonView(controller: controller).ignoresSafeArea()
                }
                VStack {
                    HStack(spacing: 8) {
                        hudPill("\(hero.emoji) \(hero.name) Lv.\(level)")
                        hudPill("❤️ \(max(hp, 0))/\(maxHp)")
                        hudPill("🪙 \(gold)")
                        hudPill("⚔️ \(kills) 💀 \(deaths)")
                        hudPill("推掉红方水晶获胜")
                        Spacer()
                        Button("🏠 回城") { controller?.recall() }
                            .font(.caption.bold()).padding(.horizontal, 12).padding(.vertical, 7)
                            .background(Theme.cyan).foregroundColor(.white).cornerRadius(10)
                        Button("🛒 装备") { showShop.toggle() }
                            .font(.caption.bold()).padding(.horizontal, 12).padding(.vertical, 7)
                            .background(Theme.goldDeep).foregroundColor(.white).cornerRadius(10)
                        Button("投降") { controller?.stop(); onClose() }
                            .font(.caption.bold()).padding(.horizontal, 12).padding(.vertical, 7)
                            .background(Theme.red).foregroundColor(.white).cornerRadius(10)
                    }.padding(.leading, max(geo.safeAreaInsets.leading, 16)).padding(.trailing, max(geo.safeAreaInsets.trailing, 16)).padding(.top, 8)
                    Spacer()
                    HStack(alignment: .bottom) {
                        ZStack {
                            Circle().fill(Color.white.opacity(0.16)).frame(width: min(geo.size.height * 0.34, 160), height: min(geo.size.height * 0.34, 160))
                                .overlay(Circle().stroke(Color.white.opacity(0.5), lineWidth: 1.5))
                            Circle().fill(LinearGradient(colors: [Theme.gold, Theme.goldDeep],
                                                         startPoint: .top, endPoint: .bottom))
                                .frame(width: min(geo.size.height * 0.15, 70), height: min(geo.size.height * 0.15, 70)).offset(joy)
                                .overlay(Circle().stroke(Color.white, lineWidth: 2).offset(joy))
                        }
                        .gesture(DragGesture(minimumDistance: 0)
                            .onChanged { v in
                                let dx = v.translation.width, dy = v.translation.height
                                let len = max(sqrt(dx*dx + dy*dy), 1)
                                let capped = min(len, 50)
                                joy = CGSize(width: dx / len * capped, height: dy / len * capped)
                                controller?.move = CGVector(dx: dx / len, dy: -dy / len)
                            }
                            .onEnded { _ in joy = .zero; controller?.move = .zero })
                        .padding(.leading, max(geo.safeAreaInsets.leading, 24) + 16)
                        Spacer()
                        HStack(alignment: .bottom, spacing: 14) {
                            skillBtn("1", hero.s1, min(geo.size.height * 0.17, 72), Theme.cyan) { controller?.skill(1) }
                            skillBtn("2", hero.s2, min(geo.size.height * 0.17, 72), Color.purple) { controller?.skill(2) }
                            skillBtn("🌟", ultCd > 0 ? "\(ultCd)s" : hero.ult, min(geo.size.height * 0.2, 86), Color.orange) { controller?.skill(3) }
                            skillBtn("⚔️", "普攻", min(geo.size.height * 0.24, 104), Theme.red) { controller?.attack() }
                        }.padding(.trailing, max(geo.safeAreaInsets.trailing, 24) + 12)
                    }.padding(.bottom, max(geo.safeAreaInsets.bottom, 12) + 10)
                }
                if showShop {
                    equipShop
                }
                if let result = result {
                    VStack(spacing: 16) {
                        Text(result).font(.system(size: 58, weight: .black)).foregroundColor(Theme.gold)
                            .shadow(color: .orange, radius: 16)
                        Text("击杀 \(kills) · 死亡 \(deaths) · 等级 \(level)").foregroundColor(.white)
                        CutButton(title: "返回大厅", width: 300, height: 60) {
                            if result.contains("胜利") {
                                store.wins += 1; store.coins += 500; store.gems += 5
                            }
                            controller?.stop(); onClose()
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.black.opacity(0.72))
                }
            }
            .onAppear {
                if controller == nil {
                    let c = Canyon3D()
                    c.onHUD = { h, mh, g, lv, k, d, cd in
                        DispatchQueue.main.async {
                            hp = h; maxHp = mh; gold = g; level = lv; kills = k; deaths = d; ultCd = cd
                        }
                    }
                    c.onEnd = { win, k, d in
                        DispatchQueue.main.async {
                            kills = k; deaths = d
                            result = win ? "🏆 胜利" : "💔 失败"
                        }
                    }
                    c.setup(hero: hero)
                    controller = c
                }
            }
            .onDisappear { controller?.stop() }
        }
    }
    var equipShop: some View {
        VStack(spacing: 10) {
            HStack {
                Text("🛒 装备商店").font(.title3.bold()).foregroundColor(.white)
                Spacer()
                Text("🪙 \(gold) · 已装备 \(ownedEquip.count)/6").foregroundColor(Theme.gold).font(.subheadline.bold())
                Button("关闭 ✕") { showShop = false }.foregroundColor(.white)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(equipments) { eq in equipCard(eq) }
                }.padding(.horizontal, 4)
            }
        }
        .padding(18)
        .background(Color.black.opacity(0.78))
        .padding(.horizontal, 60).padding(.top, 54)
        .frame(maxHeight: .infinity, alignment: .top)
    }
                    func equipCard(_ eq: Equipment) -> some View {
                        VStack(spacing: 7) {
                            Text(eq.emoji).font(.system(size: 42))
                            Text(eq.name).font(.headline).foregroundColor(.white)
                            Text(eq.desc).font(.caption2).foregroundColor(.white.opacity(0.85))
                                .multilineTextAlignment(.center).frame(height: 36)
                            if ownedEquip.contains(eq.id) {
                                Text("已装备 ✓").font(.caption.bold()).foregroundColor(.green)
                                    .frame(width: 150, height: 42)
                            } else {
                                CutButton(title: "🪙 \(eq.price)",
                                          colors: gold >= eq.price ? [Theme.gold, Theme.goldDeep] : [Color.gray, Color(white: 0.35)],
                                          width: 150, height: 42) {
                                    if gold >= eq.price, ownedEquip.count < 6,
                                       let c = controller, c.buy(eq) {
                                        ownedEquip.append(eq.id)
                                    }
                                }
                            }
                        }
                        .frame(width: 190).padding(12)
                        .background(Theme.navy2.opacity(0.95)).clipShape(CutShape())
                        .overlay(CutShape().stroke(Theme.gold.opacity(0.55), lineWidth: 1))
                    }

    func hudPill(_ t: String) -> some View {
        Text(t).font(.caption.bold()).foregroundColor(.white)
            .padding(.horizontal, 11).padding(.vertical, 6)
            .background(Color.black.opacity(0.55)).cornerRadius(14)
            .overlay(Capsule().stroke(Theme.gold.opacity(0.45), lineWidth: 1))
    }
    func skillBtn(_ icon: String, _ title: String, _ size: CGFloat, _ color: Color,
                  action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 1) {
                Text(icon).font(size > 85 ? .largeTitle : .title3)
                Text(title).font(.caption2.bold()).lineLimit(1)
            }
            .foregroundColor(.white).frame(width: size, height: size)
            .background(RadialGradient(colors: [color.opacity(0.95), color.opacity(0.55)],
                                       center: .center, startRadius: 4, endRadius: size / 1.4))
            .clipShape(Circle())
            .overlay(Circle().stroke(Theme.gold, lineWidth: 2))
            .shadow(color: color.opacity(0.7), radius: 8)
        }
    }
}

// MARK: - 3D 峡谷引擎
final class Canyon3D {
    let scene = SCNScene()
    var hero: Hero = heroes[0]
    var move = CGVector.zero
    var onHUD: ((Int, Int, Int, Int, Int, Int, Int) -> Void)?
    var onEnd: ((Bool, Int, Int) -> Void)?
    private var player = SCNNode()
    private var hp = 3000, maxHp = 3000, gold = 300, level = 1, kills = 0, deaths = 0
    private var enemies: [(node: SCNNode, hp: Int, atk: Int, kind: String, lane: Float)] = []
    private var allies: [(node: SCNNode, hp: Int, atk: Int, lane: Float)] = []
    private var timer: Timer?
    private var cdAtk = 0.0, cd1 = 0.0, cd2 = 0.0, cdUlt = 0.0, wave = 4.0
    private var over = false
    private var phase: Float = 0
    private var facing: CGFloat = 1
    private var bonusAtk = 0
    private var bonusSpeed: Double = 0
    private var freezeUntil = 0.0
    private var elapsed = 0.0

    private func mat(_ c: UIColor, glow: Bool = false) -> SCNMaterial {
        let m = SCNMaterial()
        m.diffuse.contents = c
        m.lightingModel = .blinn
        m.isDoubleSided = true
        if glow { m.emission.contents = c }
        return m
    }
    private func node(_ geo: SCNGeometry, _ c: UIColor, _ x: Float, _ y: Float, _ z: Float,
                      glow: Bool = false) -> SCNNode {
        let n = SCNNode(geometry: geo)
        n.geometry?.materials = [mat(c, glow: glow)]
        n.position = SCNVector3(x, y, z)
        n.castsShadow = true
        return n
    }
    private func heroModel(color: UIColor, accent: UIColor, id: String) -> SCNNode {
        let r = SCNNode()
        r.addChildNode(node(SCNCylinder(radius: 0.42, height: 1.05), color, 0, 0.85, 0))
        r.addChildNode(node(SCNSphere(radius: 0.34), UIColor(red: 1, green: 0.85, blue: 0.7, alpha: 1), 0, 1.72, 0))
        let hair = node(SCNSphere(radius: 0.37), accent, 0, 1.84, -0.07)
        hair.scale = SCNVector3(1, 0.82, 1)
        r.addChildNode(hair)                                                   // 发型
        r.addChildNode(node(SCNSphere(radius: 0.24), accent, -0.52, 1.34, 0))  // 肩甲
        r.addChildNode(node(SCNSphere(radius: 0.24), accent, 0.52, 1.34, 0))
        r.addChildNode(node(SCNCylinder(radius: 0.46, height: 0.18), UIColor.yellow, 0, 0.98, 0, glow: true)) // 金腰带
        let robe = node(SCNCone(topRadius: 0.34, bottomRadius: 0.62, height: 0.72), color, 0, 0.52, 0)
        r.addChildNode(robe)                                                   // 战袍下摆
        r.addChildNode(node(SCNCone(topRadius: 0, bottomRadius: 0.4, height: 0.55), accent, 0, 2.12, 0))
        let weapon = node(SCNBox(width: 0.1, height: 1.35, length: 0.18, chamferRadius: 0.02),
                          UIColor.lightGray, 0.62, 1.2, 0, glow: id == "lingfeng")
        weapon.eulerAngles.z = -0.5
        r.addChildNode(weapon)
        r.addChildNode(node(SCNBox(width: 0.72, height: 1.15, length: 0.08, chamferRadius: 0.02), accent, 0, 0.95, -0.38))
        r.addChildNode(node(SCNBox(width: 0.2, height: 0.62, length: 0.2, chamferRadius: 0.02), color, -0.22, 0.3, 0))
        r.addChildNode(node(SCNBox(width: 0.2, height: 0.62, length: 0.2, chamferRadius: 0.02), color, 0.22, 0.3, 0))
        let ring = node(SCNTorus(ringRadius: 0.62, pipeRadius: 0.05), accent, 0, 0.06, 0, glow: true)
        ring.eulerAngles.x = .pi / 2
        r.addChildNode(ring)
        switch id {
        case "aurora", "aisalin":
            r.addChildNode(node(SCNCone(topRadius: 0, bottomRadius: 0.55, height: 0.95),
                                id == "aisalin" ? UIColor.cyan : UIColor.purple, 0, 2.35, 0))
            r.addChildNode(node(SCNSphere(radius: 0.24), UIColor.cyan, -0.62, 2.3, 0, glow: true))
        case "manyue":
            let bow = node(SCNTorus(ringRadius: 0.62, pipeRadius: 0.05), UIColor.brown, -0.62, 1.3, 0)
            r.addChildNode(bow)
        case "tiebi":
            r.addChildNode(node(SCNBox(width: 0.95, height: 1.5, length: 0.14, chamferRadius: 0.03),
                                UIColor.systemBlue, 0.55, 1.05, 0.3))
        case "yecha":
            let b = node(SCNBox(width: 0.08, height: 0.95, length: 0.14, chamferRadius: 0.02),
                         UIColor.darkGray, -0.62, 1.1, 0)
            b.eulerAngles.z = 0.5
            r.addChildNode(b)
            r.addChildNode(node(SCNSphere(radius: 0.4), UIColor.black, 0, 1.86, -0.08))
        case "anna":
            let halo = node(SCNTorus(ringRadius: 0.34, pipeRadius: 0.045), UIColor.yellow, 0, 2.28, 0, glow: true)
            halo.eulerAngles.x = .pi / 2
            r.addChildNode(halo)
            let wl = node(SCNBox(width: 0.85, height: 0.5, length: 0.06, chamferRadius: 0.02), UIColor.white, -0.62, 1.55, -0.3)
            wl.eulerAngles.z = 0.55; r.addChildNode(wl)
            let wr = node(SCNBox(width: 0.85, height: 0.5, length: 0.06, chamferRadius: 0.02), UIColor.white, 0.62, 1.55, -0.3)
            wr.eulerAngles.z = -0.55; r.addChildNode(wr)
        case "fentian":
            r.addChildNode(node(SCNCone(topRadius: 0, bottomRadius: 0.5, height: 0.8), UIColor.red, 0, 2.25, 0, glow: true))
            let wl = node(SCNBox(width: 1.0, height: 0.45, length: 0.06, chamferRadius: 0.02), UIColor.red, -0.7, 1.6, -0.3)
            wl.eulerAngles.z = 0.6; r.addChildNode(wl)
            let wr = node(SCNBox(width: 1.0, height: 0.45, length: 0.06, chamferRadius: 0.02), UIColor.red, 0.7, 1.6, -0.3)
            wr.eulerAngles.z = -0.6; r.addChildNode(wr)
        default: break
        }
        return r
    }
    private func tower(color: UIColor) -> SCNNode {
        let r = SCNNode()
        r.addChildNode(node(SCNCylinder(radius: 1.15, height: 3.6),
                            UIColor(red: 0.55, green: 0.52, blue: 0.5, alpha: 1), 0, 1.8, 0))
        r.addChildNode(node(SCNCylinder(radius: 1.45, height: 0.55), color, 0, 3.85, 0))
        r.addChildNode(node(SCNCone(topRadius: 0, bottomRadius: 1.35, height: 1.5), color, 0, 4.85, 0))
        r.addChildNode(node(SCNSphere(radius: 0.42), color, 0, 3.1, 0, glow: true))
        return r
    }
    private func crystal(color: UIColor) -> SCNNode {
        let r = SCNNode()
        r.addChildNode(node(SCNCylinder(radius: 1.9, height: 0.8), UIColor.darkGray, 0, 0.4, 0))
        let c = node(SCNCone(topRadius: 0, bottomRadius: 1.25, height: 4.6), color, 0, 3.1, 0, glow: true)
        r.addChildNode(c)
        c.runAction(SCNAction.repeatForever(SCNAction.rotateBy(x: 0, y: .pi * 2, z: 0, duration: 6)))
        return r
    }
    func setup(hero: Hero) {
        self.hero = hero
        hp = hero.hp; maxHp = hero.hp
        scene.background.contents = UIColor(red: 0.45, green: 0.7, blue: 0.95, alpha: 1)
        scene.fogColor = UIColor(red: 0.65, green: 0.82, blue: 0.95, alpha: 1)
        scene.fogStartDistance = 55; scene.fogEndDistance = 130
        let sun = SCNNode(); sun.light = SCNLight()
        sun.light?.type = .directional; sun.light?.intensity = 1200
        sun.light?.castsShadow = true; sun.light?.shadowRadius = 4
        sun.eulerAngles = SCNVector3(-0.95, 0.6, 0)
        scene.rootNode.addChildNode(sun)
        let amb = SCNNode(); amb.light = SCNLight()
        amb.light?.type = .ambient; amb.light?.intensity = 430
        scene.rootNode.addChildNode(amb)
        let cam = SCNNode(); cam.camera = SCNCamera(); cam.camera?.zFar = 220; cam.name = "cam"
        scene.rootNode.addChildNode(cam)
        let ground = node(SCNBox(width: 78, height: 0.5, length: 46, chamferRadius: 0),
                          UIColor(red: 0.22, green: 0.52, blue: 0.28, alpha: 1), 0, -0.26, 0)
        ground.castsShadow = false
        scene.rootNode.addChildNode(ground)
        for lane: Float in [-14, 0, 14] {
            let road = node(SCNBox(width: 78, height: 0.12, length: 4.6, chamferRadius: 0),
                            UIColor(red: 0.78, green: 0.7, blue: 0.52, alpha: 1), 0, 0.02, lane)
            road.castsShadow = false
            scene.rootNode.addChildNode(road)
        }
        let river = node(SCNBox(width: 5.2, height: 0.14, length: 46, chamferRadius: 0),
                         UIColor(red: 0.2, green: 0.52, blue: 0.9, alpha: 1), 0, 0.03, 0)
        river.castsShadow = false
        scene.rootNode.addChildNode(river)
        for _ in 0..<90 {
            let x = Float.random(in: -37...37), z = Float.random(in: -21...21)
            if abs(z) < 3 || abs(abs(z) - 14) < 3 || abs(x) < 3.4 { continue }
            let t = SCNNode()
            t.addChildNode(node(SCNCylinder(radius: 0.22, height: 1.1), UIColor.brown, 0, 0.55, 0))
            t.addChildNode(node(SCNSphere(radius: 0.95),
                                UIColor(red: 0.15, green: 0.48, blue: 0.2, alpha: 1), 0, 1.75, 0))
            for i in 0..<5 {
                let a = Float(i) * 1.26
                t.addChildNode(node(SCNSphere(radius: 0.16), UIColor.orange,
                                    cos(a) * 0.8, 1.55 + sin(a) * 0.35, sin(a) * 0.8))
            }
            t.position = SCNVector3(x, 0, z)
            scene.rootNode.addChildNode(t)
        }
        for team in 0...1 {
            let dir: Float = team == 0 ? -1 : 1
            let color: UIColor = team == 0 ? .systemBlue : .systemRed
            let c = crystal(color: color)
            c.position = SCNVector3(dir * 35, 0, 0)
            scene.rootNode.addChildNode(c)
            if team == 1 { enemies.append((c, 6000, 260, "crystal", 0)) }
            for lane: Float in [-14, 0, 14] {
                for tx: Float in [24, 11] {
                    let t = tower(color: color)
                    t.position = SCNVector3(dir * tx, 0, lane)
                    scene.rootNode.addChildNode(t)
                    if team == 1 { enemies.append((t, 3000, 230, "tower", lane)) }
                }
            }
        }
        let palette: [String: (UIColor, UIColor)] = [
            "lingfeng": (.orange, .yellow), "aurora": (.purple, .cyan),
            "manyue": (.systemGreen, .yellow), "tiebi": (.systemBlue, .white),
            "yecha": (.darkGray, .red), "anna": (.white, .systemPink),
            "fentian": (.red, .orange), "aisalin": (.cyan, .white),
        ]
        let c = palette[hero.id] ?? (.orange, .yellow)
        player = heroModel(color: c.0, accent: c.1, id: hero.id)
        player.position = SCNVector3(-31, 0, 0)
        scene.rootNode.addChildNode(player)
        for i in 0..<4 {
            let h = heroes[(i + 1) % heroes.count]
            let n = heroModel(color: .systemBlue, accent: .cyan, id: h.id)
            let lane: Float = [-14, 0, 14][i % 3]
            n.position = SCNVector3(-33, 0, lane + 2)
            scene.rootNode.addChildNode(n)
            allies.append((n, h.hp, h.atk, lane))
        }
        for i in 0..<5 {
            let h = heroes[i % heroes.count]
            let n = heroModel(color: .systemRed, accent: .orange, id: h.id)
            let lane: Float = [-14, 0, 14][i % 3]
            n.position = SCNVector3(31, 0, lane)
            scene.rootNode.addChildNode(n)
            enemies.append((n, h.hp, h.atk, "hero", lane))
        }
        for (bx, bz, bname) in [(Float(-8), Float(7), "蓝BUFF"), (Float(8), Float(-7), "红BUFF"),
                                (Float(0), Float(9), "暴君"), (Float(0), Float(-9), "主宰")] {
            let buff = heroModel(color: bname.contains("蓝") ? .systemBlue : bname.contains("红") ? .systemRed : .purple,
                                 accent: .yellow, id: "fentian")
            buff.scale = SCNVector3(1.5, 1.5, 1.5)
            buff.position = SCNVector3(bx, 0, bz)
            scene.rootNode.addChildNode(buff)
            enemies.append((buff, 2600, 120, "buff", bz))
        }
        updateCam()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
            self?.tick(1.0 / 30.0)
        }
    }
    private func updateCam() {
        if let cam = scene.rootNode.childNode(withName: "cam", recursively: false) {
            cam.position = SCNVector3(player.position.x, 30, player.position.z + 22)
            cam.look(at: player.position)
        }
    }
    private func dist(_ a: SCNVector3, _ b: SCNVector3) -> Float {
        sqrt((a.x-b.x)*(a.x-b.x) + (a.z-b.z)*(a.z-b.z))
    }
    private func fxColor() -> UIColor {
        switch hero.id {
        case "aurora", "aisalin": return .cyan
        case "manyue": return .systemGreen
        case "tiebi": return .systemBlue
        case "yecha", "fentian": return .systemRed
        case "anna": return .systemPink
        default: return .orange
        }
    }
    private func fx(radius: CGFloat) {
        let color = fxColor()
        let ring = node(SCNTorus(ringRadius: radius, pipeRadius: 0.16), color,
                        player.position.x, 0.5, player.position.z, glow: true)
        ring.eulerAngles.x = .pi / 2
        scene.rootNode.addChildNode(ring)
        ring.runAction(SCNAction.sequence([
            SCNAction.group([SCNAction.scale(to: 1.9, duration: 0.4),
                             SCNAction.fadeOut(duration: 0.4)]),
            SCNAction.removeFromParentNode()]))
        for _ in 0..<16 {
            let s = node(SCNSphere(radius: 0.13), color, player.position.x, 1.2, player.position.z, glow: true)
            scene.rootNode.addChildNode(s)
            let a = Float.random(in: 0...(2 * .pi))
            s.runAction(SCNAction.sequence([
                SCNAction.moveBy(x: CGFloat(cos(a) * Float(radius)), y: 1.7,
                                 z: CGFloat(sin(a) * Float(radius)), duration: 0.45),
                SCNAction.removeFromParentNode()]))
        }
    }
    private func hit(radius: Float, dmg: Int) {
        var dead: [Int] = []
        for i in enemies.indices where dist(enemies[i].node.position, player.position) < radius {
            enemies[i].hp -= dmg
            enemies[i].node.runAction(SCNAction.sequence([
                SCNAction.moveBy(x: CGFloat(facing) * 0.9, y: 0.55, z: 0, duration: 0.09),
                SCNAction.moveBy(x: 0, y: -0.55, z: 0, duration: 0.14)]))
            damageNumber(dmg, at: enemies[i].node.position)
            if enemies[i].hp <= 0 { dead.append(i) }
        }
        for i in dead.sorted(by: >) {
            let e = enemies.remove(at: i)
            e.node.removeFromParentNode()
            if e.kind == "crystal" { over = true; onEnd?(true, kills, deaths) }
            else {
                gold += e.kind == "hero" ? 300 : e.kind == "tower" ? 250 : e.kind == "buff" ? 180 : 45
                if e.kind == "buff" { bonusAtk += 25; hp = min(hp + 500, maxHp) }
                if e.kind == "hero" { kills += 1 }
                level = min(15, 1 + kills / 2 + gold / 900)
            }
        }
    }
    private func damageNumber(_ dmg: Int, at pos: SCNVector3) {
        let text = SCNText(string: "-\(dmg)", extrusionDepth: 0.05)
        text.font = UIFont.boldSystemFont(ofSize: 1.1)
        text.materials = [mat(UIColor.yellow, glow: true)]
        let n = SCNNode(geometry: text)
        n.position = SCNVector3(pos.x - 0.8, 3.1, pos.z)
        n.scale = SCNVector3(0.55, 0.55, 0.55)
        scene.rootNode.addChildNode(n)
        n.runAction(SCNAction.sequence([
            SCNAction.group([SCNAction.moveBy(x: 0, y: 1.6, z: 0, duration: 0.7),
                             SCNAction.fadeOut(duration: 0.7)]),
            SCNAction.removeFromParentNode()]))
    }
    func recall() {
        player.position = SCNVector3(-31, 0, 0)
        hp = maxHp
        fx(radius: 2.5)
    }
    func attack() {
        guard cdAtk <= 0, hp > 0 else { return }
        cdAtk = 0.55
        // 锁定最近敌人突进（王者普攻手感）
        var nearest: SCNNode? = nil
        var nd: Float = 7
        for e in enemies {
            let d = dist(e.node.position, player.position)
            if d < nd { nd = d; nearest = e.node }
        }
        if let target = nearest {
            facing = target.position.x >= player.position.x ? 1 : -1
            player.position.x += (target.position.x - player.position.x) * 0.22
            player.position.z += (target.position.z - player.position.z) * 0.22
        }
        player.runAction(SCNAction.rotateBy(x: 0, y: CGFloat(facing) * 1.4, z: 0, duration: 0.16))
        fx(radius: 1.5)
        hit(radius: 4.6, dmg: hero.atk + bonusAtk + level * 20)
    }
    func skill(_ index: Int) {
        guard hp > 0 else { return }
        switch index {
        case 1:
            guard cd1 <= 0 else { return }
            cd1 = 5; fx(radius: 3.2); hit(radius: 7.5, dmg: 220 + level * 30)
            heroMechanic(1)
        case 2:
            guard cd2 <= 0 else { return }
            cd2 = 9; fx(radius: 4); hit(radius: 8.5, dmg: 340 + level * 38)
            if hero.id == "tiebi" || hero.id == "anna" { hp = min(hp + 380, maxHp) }
            heroMechanic(2)
        default:
            guard cdUlt <= 0, level >= 4 else { return }
            cdUlt = 28; fx(radius: 5.5); fx(radius: 3.5)
            hit(radius: 11.5, dmg: 700 + level * 55)
            heroMechanic(3)
        }
    }
    private func spawnWave() {
        for lane: Float in [-14, 0, 14] {
            for i in 0..<3 {
                let a = heroModel(color: .systemTeal, accent: .white, id: "")
                a.scale = SCNVector3(0.62, 0.62, 0.62)
                a.position = SCNVector3(-32, 0, lane + Float(i - 1) * 1.6)
                scene.rootNode.addChildNode(a)
                allies.append((a, 700, 65, lane))
                let e = heroModel(color: .systemPink, accent: .white, id: "")
                e.scale = SCNVector3(0.62, 0.62, 0.62)
                e.position = SCNVector3(32, 0, lane + Float(i - 1) * 1.6)
                scene.rootNode.addChildNode(e)
                enemies.append((e, 700, 65, "minion", lane))
            }
        }
    }
    private func tick(_ dt: Double) {
        guard !over else { return }
        elapsed += dt
        cdAtk -= dt; cd1 -= dt; cd2 -= dt; cdUlt -= dt; wave -= dt
        if wave <= 0 { wave = 24; spawnWave() }
        if hp > 0 {
            let sp = Float(hero.speed + bonusSpeed)
            player.position.x += Float(move.dx) * sp * Float(dt)
            player.position.z -= Float(move.dy) * sp * Float(dt)
            player.position.x = min(max(player.position.x, -37), 37)
            player.position.z = min(max(player.position.z, -21), 21)
            if move.dx != 0 {
                facing = move.dx > 0 ? 1 : -1
                player.eulerAngles.y = atan2(Float(move.dx), -Float(move.dy))
            }
            if move.dx != 0 || move.dy != 0 {
                phase += Float(dt) * 11
                player.position.y = abs(sin(phase)) * 0.16
            } else { player.position.y = 0 }
            if player.position.x < -33 { hp = min(hp + 14, maxHp) }
        }
        updateCam()
        for i in enemies.indices {
            let e = enemies[i]
            if e.kind == "tower" || e.kind == "crystal" {
                if dist(e.node.position, player.position) < 8.5 && hp > 0 {
                    hp -= Int(Double(e.atk) * dt)
                    if hp <= 0 { deaths += 1; hp = maxHp; player.position = SCNVector3(-31, 0, 0) }
                }
                continue
            }
            if dist(e.node.position, player.position) < 4.2 && hp > 0 {
                hp -= Int(Double(e.atk) * dt * 0.8)
                if hp <= 0 { deaths += 1; hp = maxHp; player.position = SCNVector3(-31, 0, 0) }
            } else {
                let goal = SCNVector3(-35, 0, e.lane)
                let gd = max(dist(goal, e.node.position), 0.01)
                let sp: Float = (e.kind == "hero" ? 3.4 : 2.5) * (elapsed < freezeUntil ? 0.25 : 1)
                e.node.position.x += (goal.x - e.node.position.x) / gd * sp * Float(dt)
                e.node.position.z += (goal.z - e.node.position.z) / gd * sp * Float(dt)
                e.node.position.y = abs(sin(phase + Float(i))) * 0.12
            }
        }
        for i in allies.indices {
            let a = allies[i]
            var nearest: Int? = nil
            var nd: Float = 6
            for (j, e) in enemies.enumerated() {
                let d = dist(e.node.position, a.node.position)
                if d < nd { nd = d; nearest = j }
            }
            if let j = nearest {
                enemies[j].hp -= Int(Double(a.atk) * dt)
                if enemies[j].hp <= 0 {
                    let e = enemies.remove(at: j)
                    e.node.removeFromParentNode()
                    if e.kind == "crystal" { over = true; onEnd?(true, kills, deaths) }
                }
            } else {
                let goal = SCNVector3(35, 0, a.lane)
                let gd = max(dist(goal, a.node.position), 0.01)
                a.node.position.x += (goal.x - a.node.position.x) / gd * 2.8 * Float(dt)
                a.node.position.z += (goal.z - a.node.position.z) / gd * 2.8 * Float(dt)
                a.node.position.y = abs(sin(phase + Float(i) * 1.7)) * 0.12
            }
        }
        onHUD?(hp, maxHp, gold, level, kills, deaths, Int(max(cdUlt, 0)))
    }
    private func heroMechanic(_ index: Int) {
        switch hero.id {
        case "yecha": // 刺客：技能突进
            player.position.x += Float(facing) * 3.2
            fx(radius: 1.8)
        case "manyue": // 射手：穿云箭直线投射
            projectile(color: .systemGreen, speed: 26)
        case "aurora": // 法师：星尘法球追踪感投射
            projectile(color: .cyan, speed: 18)
        case "aisalin": // 霜雪：冰冻减速全场敌人
            freezeUntil = elapsed + (index == 3 ? 4 : 2)
            fx(radius: 4.5)
        case "fentian": // 炎龙：龙息持续灼烧
            fx(radius: 3.8)
            hit(radius: 8, dmg: 120 + level * 15)
        case "lingfeng": // 剑圣：旋风斩位移
            player.runAction(SCNAction.rotateBy(x: 0, y: .pi * 2, z: 0, duration: 0.4))
            player.position.x += Float(facing) * 1.6
        case "anna": // 祭司：治愈光环
            hp = min(hp + 220, maxHp)
            fx(radius: 2.6)
        case "tiebi": // 坦克：护盾回血
            hp = min(hp + 300, maxHp)
            fx(radius: 2.4)
        default: break
        }
    }
    private func projectile(color: UIColor, speed: Float) {
        let orb = node(SCNSphere(radius: 0.3), color,
                       player.position.x + Float(facing), 1.5, player.position.z, glow: true)
        scene.rootNode.addChildNode(orb)
        orb.runAction(SCNAction.sequence([
            SCNAction.moveBy(x: CGFloat(facing) * 14, y: 0, z: 0, duration: Double(14 / speed)),
            SCNAction.removeFromParentNode()]))
        for _ in 0..<10 {
            let spark = node(SCNSphere(radius: 0.1), color,
                             player.position.x, 1.5, player.position.z, glow: true)
            scene.rootNode.addChildNode(spark)
            spark.runAction(SCNAction.sequence([
                SCNAction.moveBy(x: CGFloat(facing) * CGFloat.random(in: 6...13),
                                 y: CGFloat.random(in: -0.4...0.9),
                                 z: CGFloat.random(in: -1.2...1.2), duration: 0.55),
                SCNAction.removeFromParentNode()]))
        }
    }
    func buy(_ eq: Equipment) -> Bool {
        guard gold >= eq.price else { return false }
        gold -= eq.price
        bonusAtk += eq.atk
        bonusSpeed += eq.speed
        maxHp += eq.hp
        hp += eq.hp
        fx(radius: 2.2)
        onHUD?(hp, maxHp, gold, level, kills, deaths, Int(max(cdUlt, 0)))
        return true
    }
    func stop() { timer?.invalidate() }
}

struct CanyonView: UIViewRepresentable {
    var controller: Canyon3D
    func makeUIView(context: Context) -> SCNView {
        let v = SCNView()
        v.scene = controller.scene
        v.antialiasingMode = .multisampling4X
        v.preferredFramesPerSecond = 60
        return v
    }
    func updateUIView(_ uiView: SCNView, context: Context) {}
}
