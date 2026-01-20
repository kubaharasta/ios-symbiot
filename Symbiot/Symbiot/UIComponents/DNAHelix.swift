//
//  DNAHelix.swift
//  Symbiot
//
//  Created by Jakub Harašta on 20.01.2026.
//

import SwiftUI

struct DNAHelix: View {
    var color: Color = Colors.Stats.happiness
    let dotCount = 15
    
    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let midY = size.height / 2
                let width = size.width
                let spacing = width / CGFloat(dotCount)
                let time = timeline.date.timeIntervalSinceReferenceDate
                
                context.addFilter(.shadow(color: color.opacity(0.3), radius: 5))
                
                for i in 0..<dotCount {
                    let x = CGFloat(i) * spacing + (spacing / 2)
                    let relativeX = Double(i) * 0.4
                    let angle = time * 2.5 + relativeX
                    
                    let offset = sin(angle) * (size.height * 0.35)
                    let depth1 = cos(angle)
                    let depth2 = cos(angle + .pi)
                    
                    var linePath = Path()
                    linePath.move(to: CGPoint(x: x, y: midY + offset))
                    linePath.addLine(to: CGPoint(x: x, y: midY - offset))
                    context.stroke(linePath, with: .color(color.opacity(0.2)), lineWidth: 1.5)
                    
                    drawDot(at: CGPoint(x: x, y: midY + offset), depth: depth1, in: context)
                    drawDot(at: CGPoint(x: x, y: midY - offset), depth: depth2, in: context)
                }
            }
        }
        .frame(height: 70)
    }
    
    private func drawDot(at point: CGPoint, depth: Double, in context: GraphicsContext) {
        let scale = 0.6 + (depth + 1) * 0.4
        let opacity = 0.3 + (depth + 1) * 0.35
        let dotSize = 7.0 * scale
        
        var localContext = context
        
        if depth < 0 {
            let blurRadius = abs(depth) * 2
            localContext.addFilter(.blur(radius: CGFloat(blurRadius)))
        }
        
        let rect = CGRect(x: point.x - dotSize/2, y: point.y - dotSize/2, width: dotSize, height: dotSize)
        
        localContext.fill(Path(ellipseIn: rect), with: .color(color.opacity(opacity)))
        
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
            DNAHelix(color: Colors.Stats.happiness)
                .padding(.vertical, 10)
            
        }
        .padding()
    }
    .preferredColorScheme(.dark)
}
