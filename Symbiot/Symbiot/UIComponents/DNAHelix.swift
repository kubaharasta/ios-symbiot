//
//  DNAHelix.swift
//  Symbiot
//
//  Created by Jakub Harašta on 20.01.2026.
//

import SwiftUI

struct DNAHelix: View {
    var natureColor: Color = Colors.Environment.nature
    var cityColor: Color = Colors.Environment.city
    var natureScore: Double = 0.8 // Poměr nature/city
    
    let dotCount = 15
    
    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let midY = size.height / 2
                let width = size.width
                let spacing = width / CGFloat(dotCount)
                let time = timeline.date.timeIntervalSinceReferenceDate
                
                for i in 0..<dotCount {
                    let x = CGFloat(i) * spacing + (spacing / 2)
                    let relativeX = Double(i) * 0.4
                    let angle = time * 2.5 + relativeX
                    
                    let offset = sin(angle) * (size.height * 0.35)
                    let depth1 = cos(angle)
                    let depth2 = cos(angle + .pi)
                    

                    let color1 = natureColor
                    let color2 = cityColor

                    let gradient = Gradient(stops: [
                        .init(color: color1, location: 0),
                        .init(color: color1, location: max(0, CGFloat(natureScore) - 0.1)),
                        .init(color: color2, location: min(1, CGFloat(natureScore) + 0.1)),
                        .init(color: color2, location: 1)
                    ])
                    
                    var linePath = Path()
                    linePath.move(to: CGPoint(x: x, y: midY + offset))
                    linePath.addLine(to: CGPoint(x: x, y: midY - offset))
                    
                    context.stroke(
                        linePath,
                        with: .linearGradient(
                            gradient,
                            startPoint: CGPoint(x: x, y: midY + offset),
                            endPoint: CGPoint(x: x, y: midY - offset)
                        ),
                        lineWidth: 1.5
                    )

                    drawDot(at: CGPoint(x: x, y: midY + offset), depth: depth1, in: context, dotColor: color1)
                    drawDot(at: CGPoint(x: x, y: midY - offset), depth: depth2, in: context, dotColor: color2)
                }
            }
        }
        .frame(height: 70)
    }
    
    private func drawDot(at point: CGPoint, depth: Double, in context: GraphicsContext, dotColor: Color) {
        let scale = 0.6 + (depth + 1) * 0.4
        let opacity = 0.3 + (depth + 1) * 0.35
        let dotSize = 7.0 * scale
        
        var localContext = context
        if depth < 0 {
            localContext.addFilter(.blur(radius: CGFloat(abs(depth) * 2)))
        }
        
        let rect = CGRect(x: point.x - dotSize/2, y: point.y - dotSize/2, width: dotSize, height: dotSize)
        localContext.fill(Path(ellipseIn: rect), with: .color(dotColor.opacity(opacity)))
        
        if depth > 0.8 {
            let highlightSize = dotSize * 0.4
            let highlightRect = CGRect(x: point.x - highlightSize/1.5, y: point.y - highlightSize/1.5, width: highlightSize, height: highlightSize)
            localContext.fill(Path(ellipseIn: highlightRect), with: .color(.white.opacity(0.5)))
        }
    }
}

#Preview {
    ZStack {
        Colors.background.ignoresSafeArea()
    
        SymbiotCard(accentColor: Colors.Stats.happiness) {
            DNAHelix()
                .padding(.vertical, 10)
            
        }
        .padding()
    }
    .preferredColorScheme(.dark)
}
