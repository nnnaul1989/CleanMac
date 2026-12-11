import SwiftUI

struct CircuitBoardBackdrop: View {
    var body: some View {
        Canvas { context, size in
            let rows = 7
            for row in 0..<rows {
                let y = size.height * (0.08 + CGFloat(row) * 0.145)
                let left = row.isMultiple(of: 2)
                let x0 = left ? size.width * 0.02 : size.width * 0.79
                let x1 = left ? size.width * 0.20 : size.width * 0.98
                let turnX = left ? size.width * 0.11 : size.width * 0.89
                let direction: CGFloat = row.isMultiple(of: 3) ? 1 : -1
                var trace = Path()
                trace.move(to: CGPoint(x: x0, y: y))
                trace.addLine(to: CGPoint(x: turnX, y: y))
                trace.addLine(to: CGPoint(x: turnX, y: y + direction * 26))
                trace.addLine(to: CGPoint(x: x1, y: y + direction * 26))
                context.stroke(trace, with: .color(BoardTheme.trace.opacity(0.16)), style: StrokeStyle(lineWidth: 1, lineCap: .round, lineJoin: .round))
                let dot = CGRect(x: x1 - 3, y: y + direction * 26 - 3, width: 6, height: 6)
                context.fill(Path(ellipseIn: dot), with: .color(BoardTheme.accent.opacity(0.27)))
            }

            for column in 0..<4 {
                let x = size.width * (0.35 + CGFloat(column) * 0.095)
                let y0 = size.height * 0.025
                let y1 = size.height * 0.075
                var trace = Path()
                trace.move(to: CGPoint(x: x, y: y0))
                trace.addLine(to: CGPoint(x: x, y: y1 - 8))
                trace.addQuadCurve(to: CGPoint(x: x + 8, y: y1), control: CGPoint(x: x, y: y1))
                trace.addLine(to: CGPoint(x: x + 30, y: y1))
                context.stroke(trace, with: .color(BoardTheme.cyan.opacity(0.11)), style: StrokeStyle(lineWidth: 1, lineCap: .round, lineJoin: .round))
                context.fill(Path(ellipseIn: CGRect(x: x + 27, y: y1 - 3, width: 6, height: 6)), with: .color(BoardTheme.cyan.opacity(0.24)))
            }
        }
        .allowsHitTesting(false)
    }
}
