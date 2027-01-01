import SwiftUI

struct Place: Identifiable, Equatable {
    let name, city, flag: String
    let lon, lat: Double
    var id: String { name }
    init(_ name: String, _ city: String, _ flag: String, _ lon: Double, _ lat: Double) {
        self.name = name
        self.city = city
        self.flag = flag
        self.lon = lon
        self.lat = lat
    }
    static let all = [
        Place("香港", "香港", "🇭🇰", 114.17,22.32),
        Place("美国", "洛杉矶", "🇺🇸", -118.24,34.05),
        Place("英国", "伦敦", "🇬🇧", -0.12,51.5),
        Place("加拿大", "温哥华", "🇨🇦", -123.1,49.28),
        Place("日本", "东京", "🇯🇵", 139.69,35.69),
        Place("新加坡", "新加坡", "🇸🇬", 103.82,1.35),
        Place("韩国", "首尔", "🇰🇷", 126.98,37.56),
        Place("德国", "法兰克福", "🇩🇪", 8.68,50.11)
    ]
}

struct Atlas: View {
    let place: Place
    @State private var zoom = 1.0
    // Natural Earth 1:50m Admin 0, simplified exterior rings, public domain.
    private static let land: Path = {
        var path = Path()
        guard let url = Bundle.main.url(forResource: "Earth", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let rings = try? JSONDecoder().decode([[Double]].self, from: data) else { return path }
        for ring in rings {
            for i in stride(from: 0, to: ring.count, by: 2) {
                let p = CGPoint(x: ring[i], y: -ring[i+1])
                if i == 0 { path.move(to:p) } else { path.addLine(to:p) }
            }
            path.closeSubpath()
        }
        return path
    }()
    var body: some View {
        Canvas { context, size in
            let sx = size.width / 62 * zoom
            let sy = sx / cos(place.lat * .pi / 180)
            let transform = CGAffineTransform(a:sx, b:0, c:0, d:sy,
                tx:size.width/2 - place.lon*sx, ty:size.height/2 + place.lat*sy)
            let land = Self.land.applying(transform)
            context.fill(land, with:.color(.white))
            context.stroke(land, with:.color(Color(red:0.71,green:0.80,blue:1)), lineWidth:0.55)
            let points = Place.all.map { ($0.lon,$0.lat) } + [(121.5,25.0),(135.5,34.7),(100.5,13.75),(120.98,14.6),(105.8,21),(90.4,23.8),(106.7,10.8),(104.9,11.5),(96.2,16.9),(85.3,27.7),(113.5,22.2)]
            for (x,y) in points {
                let p = CGPoint(x:x,y:-y).applying(transform)
                context.fill(Path(ellipseIn:CGRect(x:p.x-2,y:p.y-2,width:4,height:4)),with:.color(.gray.opacity(0.55)))
            }
        }
        .background(Color(red:0.83,green:0.885,blue:0.97))
        .overlay {
            Circle().fill(blue).frame(width:9,height:9).overlay(Circle().stroke(.white,lineWidth:1.5))
                .background(Circle().fill(blue.opacity(0.17)).frame(width:24,height:24))
        }
        .clipped().gesture(MagnifyGesture().onChanged { zoom = min(5,max(0.65,$0.magnification)) })
    }
}
