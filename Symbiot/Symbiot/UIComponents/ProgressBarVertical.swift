import SwiftUI

struct ProgressBarVertical: View {
    var value: Double // expected 0.0 ... 1.0 (but we clamp)
    var color: Color
    var icon: String
    
    private var clampedValue: Double {
        min(max(value, 0.0), 1.0)
    }

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.system(size: 14, weight: .bold))
                .shadow(color: color.opacity(0.8), radius: 4)
                .frame(width: 20)
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // background
                    Capsule()
                        .fill(Colors.Contrast.gray800.opacity(0.4))
                        .frame(height: 8)
                    
                    // filled part
                    Capsule()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    color.opacity(0.4),
                                    color
                                ]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * CGFloat(clampedValue), height: 8)
                        .shadow(color: color.opacity(0.6), radius: 6, x: 0, y: 0)
                        .overlay(
                            Capsule()
                                .stroke(Colors.Contrast.white.opacity(0.5), lineWidth: 1)
                                .offset(y: -1)
                                .mask(Capsule())
                        )
                }
            }
            .frame(height: 8)
            
            Text("\(Int(clampedValue * 100))%")
                .font(.caption2)
                .foregroundColor(Colors.Contrast.gray200)
                .frame(width: 30, alignment: .trailing)
        }
    }
}
