import SwiftUI
import WeatherBunnyCore

/// Animated per-condition atmosphere layer painted behind the Hero content.
/// Rendered subtly in white so it reads on any hero gradient (see design/INTERACTION.md §1).
struct WeatherBackdrop: View {
    let condition: Condition
    var isDay: Bool = true

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let t = timeline.date.timeIntervalSinceReferenceDate
                var ctx = context
                switch condition {
                case .clear:
                    isDay ? drawSunGlow(&ctx, size, t) : drawStars(&ctx, size, t)
                case .partlyCloudy:
                    if isDay { drawSunGlow(&ctx, size, t) } else { drawStars(&ctx, size, t) }
                    drawClouds(&ctx, size, t, count: 2, alpha: 0.16)
                case .cloudy:
                    drawClouds(&ctx, size, t, count: 3, alpha: 0.20)
                case .fog:
                    drawFog(&ctx, size, t)
                case .rain:
                    drawClouds(&ctx, size, t, count: 2, alpha: 0.16)
                    drawRain(&ctx, size, t, heavy: false)
                case .storm:
                    drawClouds(&ctx, size, t, count: 2, alpha: 0.18)
                    drawRain(&ctx, size, t, heavy: true)
                    drawLightning(&ctx, size, t)
                case .snow:
                    drawSnow(&ctx, size, t)
                }
            }
        }
        .allowsHitTesting(false)
    }

    // MARK: Deterministic pseudo-random

    private func rnd(_ i: Int, _ salt: Int) -> Double {
        let x = sin(Double(i) * 12.9898 + Double(salt) * 78.233) * 43758.5453
        return x - floor(x)
    }

    // MARK: Elements

    private func drawRain(_ ctx: inout GraphicsContext, _ size: CGSize, _ t: Double, heavy: Bool) {
        let n = heavy ? 46 : 32
        let speed = heavy ? 380.0 : 300.0
        let span = Double(size.height) + 40
        for i in 0..<n {
            let x = rnd(i, 1) * Double(size.width)
            let len = 9 + rnd(i, 2) * 8
            let y = (t * speed + rnd(i, 3) * span).truncatingRemainder(dividingBy: span) - 20
            var p = Path()
            p.move(to: CGPoint(x: x, y: y))
            p.addLine(to: CGPoint(x: x - 4, y: y + len))
            ctx.stroke(p, with: .color(.white.opacity(0.35)), lineWidth: 1.6)
        }
    }

    private func drawSnow(_ ctx: inout GraphicsContext, _ size: CGSize, _ t: Double) {
        let span = Double(size.height) + 20
        for i in 0..<30 {
            let x = rnd(i, 1) * Double(size.width) + sin(t * 1.1 + Double(i)) * 10
            let speed = 46 + rnd(i, 2) * 40
            let y = (t * speed + rnd(i, 3) * span).truncatingRemainder(dividingBy: span) - 10
            let r = 2 + rnd(i, 4) * 2.2
            let rect = CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)
            ctx.fill(Path(ellipseIn: rect), with: .color(.white.opacity(0.85)))
        }
    }

    private func drawClouds(_ ctx: inout GraphicsContext, _ size: CGSize, _ t: Double,
                            count: Int, alpha: Double) {
        let W = Double(size.width)
        for i in 0..<count {
            let w = 120 + rnd(i, 5) * 70
            let speed = 12 + Double(i) * 7
            let span = W + w + 80
            let x = (t * speed + rnd(i, 1) * span + Double(i) * 150)
                .truncatingRemainder(dividingBy: span) - w
            let y = 18 + rnd(i, 2) * 66
            cloudShape(&ctx, at: CGPoint(x: x, y: y), width: w,
                       color: .white.opacity(alpha))
        }
    }

    private func cloudShape(_ ctx: inout GraphicsContext, at o: CGPoint, width w: Double,
                            color: Color) {
        let h = w * 0.42
        var p = Path()
        p.addEllipse(in: CGRect(x: o.x, y: o.y + h * 0.35, width: w * 0.55, height: h * 0.7))
        p.addEllipse(in: CGRect(x: o.x + w * 0.22, y: o.y, width: w * 0.5, height: h))
        p.addEllipse(in: CGRect(x: o.x + w * 0.48, y: o.y + h * 0.28, width: w * 0.52, height: h * 0.72))
        ctx.fill(p, with: .color(color))
    }

    private func drawFog(_ ctx: inout GraphicsContext, _ size: CGSize, _ t: Double) {
        let W = Double(size.width), H = Double(size.height)
        for i in 0..<4 {
            let y = H * (Double(i) + 0.7) / 5.2
            let dx = sin(t * 0.35 + Double(i) * 1.3) * 26
            let rect = CGRect(x: -40 + dx, y: y, width: W + 80, height: 16)
            ctx.fill(Path(roundedRect: rect, cornerRadius: 8),
                     with: .color(.white.opacity(0.13)))
        }
    }

    private func drawSunGlow(_ ctx: inout GraphicsContext, _ size: CGSize, _ t: Double) {
        // Soft drifting light motes — subtle, since the sun lives in the bunny art.
        for i in 0..<7 {
            let x = rnd(i, 1) * Double(size.width)
            let drift = (t * (8 + rnd(i, 2) * 10)).truncatingRemainder(dividingBy: Double(size.height) + 30)
            let y = Double(size.height) - drift
            let r = 3 + rnd(i, 3) * 5
            let rect = CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)
            ctx.fill(Path(ellipseIn: rect), with: .color(.white.opacity(0.14)))
        }
    }

    private func drawStars(_ ctx: inout GraphicsContext, _ size: CGSize, _ t: Double) {
        for i in 0..<22 {
            let x = rnd(i, 1) * Double(size.width)
            let y = rnd(i, 2) * Double(size.height) * 0.8
            let tw = 0.35 + 0.65 * abs(sin(t * (0.8 + rnd(i, 3)) + Double(i)))
            let r = 1.2 + rnd(i, 4) * 1.6
            let rect = CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)
            ctx.fill(Path(ellipseIn: rect), with: .color(.white.opacity(0.7 * tw)))
        }
    }

    private func drawLightning(_ ctx: inout GraphicsContext, _ size: CGSize, _ t: Double) {
        let cycle = t.truncatingRemainder(dividingBy: 3.6)
        guard cycle < 0.2 else { return }
        let flash = cycle < 0.09 ? 0.42 : 0.16
        ctx.fill(Path(CGRect(origin: .zero, size: size)),
                 with: .color(.white.opacity(flash)))
        var bolt = Path()
        let bx = Double(size.width) * 0.7
        bolt.move(to: CGPoint(x: bx, y: 8))
        bolt.addLine(to: CGPoint(x: bx - 14, y: Double(size.height) * 0.45))
        bolt.addLine(to: CGPoint(x: bx - 2, y: Double(size.height) * 0.45))
        bolt.addLine(to: CGPoint(x: bx - 18, y: Double(size.height) * 0.9))
        ctx.stroke(bolt, with: .color(WBTheme.sun.opacity(0.9)), lineWidth: 3)
    }
}
