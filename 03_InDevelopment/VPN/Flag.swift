import SwiftUI

struct Flag: View {
    let item: Place
    var body: some View {
        Canvas { c, _ in
            let red = Color(red:0.87,green:0,blue:0.15)
            let navy = Color(red:0,green:0.31,blue:0.72)
            func rect(_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,_ h:CGFloat,_ color:Color) {
                c.fill(Path(CGRect(x:x,y:y,width:w,height:h)),with:.color(color))
            }
            rect(0,0,24,24,.white)
            switch item.name {
            case "美国":
                for i in 0..<5 { rect(0,CGFloat(i)*6,24,3,red) }
                rect(0,0,12,12,navy)
                for x in [3,7,10] {
                    for y in [2,6,10] {
                        c.draw(Text("★").font(.system(size:3)).foregroundColor(.white),at:CGPoint(x:x,y:y))
                    }
                }
            case "英国":
                rect(0,0,24,24,navy)
                var cross = Path()
                cross.move(to:.zero)
                cross.addLine(to:CGPoint(x:24,y:24))
                cross.move(to:CGPoint(x:0,y:24))
                cross.addLine(to:CGPoint(x:24,y:0))
                c.stroke(cross,with:.color(.white),lineWidth:3.5)
                c.stroke(cross,with:.color(red),lineWidth:1.3)
                rect(9,0,6,24,.white)
                rect(0,9,24,6,.white)
                rect(10.4,0,3.2,24,red)
                rect(0,10.4,24,3.2,red)
            case "加拿大":
                rect(0,0,7,24,red)
                rect(17,0,7,24,red)
                c.draw(Text("🍁").font(.system(size:9)),at:CGPoint(x:12,y:12))
            default:
                c.draw(Text(item.flag).font(.system(size:43)),at:CGPoint(x:12,y:12))
            }
        }.frame(width:24,height:24).clipShape(Circle())
    }
}
