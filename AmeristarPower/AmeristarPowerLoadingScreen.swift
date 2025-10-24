import SwiftUI

// MARK: - Протоколы для улучшения расширяемости

protocol AmeristarPowerProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol AmeristarPowerBackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Расширенная структура загрузки

struct AmeristarPowerLoadingOverlay: View, AmeristarPowerProgressDisplayable {
    let progress: Double
    @State private var glowPulse: Bool = false
    var progressPercentage: Int { Int((progress * 100).rounded()) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                AmeristarPowerNebulaBackground()

                VStack(spacing: 34) {
                    AmeristarPowerCircularSpinner(progress: progress)
                        .frame(
                            width: min(geo.size.width, geo.size.height) * 0.36,
                            height: min(geo.size.width, geo.size.height) * 0.36
                        )
                        .shadow(color: Color.cyan.opacity(glowPulse ? 0.55 : 0.18), radius: glowPulse ? 30 : 10)
                        .onAppear { glowPulse = true }
                        .animation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true), value: glowPulse)

                    AmeristarPowerGlassCard(progressPercentage: progressPercentage, progress: progress)
                        .frame(maxWidth: min(420, geo.size.width * 0.78))
                }
                .padding(.horizontal, 24)
            }
        }
    }
}

// MARK: - Фоновые представления

struct AmeristarPowerBackground: View, AmeristarPowerBackgroundProviding {
    func makeBackground() -> some View {
        AmeristarPowerNebulaBackground()
    }

    var body: some View {
        makeBackground()
    }
}

// MARK: - Фоновая анимация

private struct AmeristarPowerNebulaBackground: View {
    var body: some View {
        Color.white
            .ignoresSafeArea()
    }
}

// MARK: - Стеклянная карточка прогресса

private struct AmeristarPowerGlassCard: View {
    let progressPercentage: Int
    let progress: Double

    var body: some View {
        VStack(spacing: 16) {
            VStack(spacing: 6) {
                Text("Calibrating systems")
                    .font(.system(size: 22, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color(hex: "#1B1B1F"))

                Text("Smoothing the power flow…")
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(Color(hex: "#56575C"))
            }

            AmeristarPowerProgressTrack(progress: progress)
                .frame(height: 12)

            HStack(spacing: 12) {
                Image(systemName: "bolt.fill")
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(Color(hex: "#38BDF8"), Color(hex: "#1B1B1F").opacity(0.4))
                    .font(.system(size: 18, weight: .bold))

                if #available(iOS 17.0, *) {
                    Text("\(progressPercentage)% optimized")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color(hex: "#1B1B1F"))
                        .contentTransition(.numericText())
                } else {
                    Text("\(progressPercentage)% optimized")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color(hex: "#1B1B1F"))
                }
            }
        }
        .padding(.horizontal, 26)
        .padding(.vertical, 22)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(Color(hex: "#F4F6FB"))
                .background(
                    RoundedRectangle(cornerRadius: 22)
                        .fill(Color.white)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .stroke(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color.white,
                                    Color(hex: "#E3E6EE"),
                                    Color(hex: "#D0D3DC"),
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
                .shadow(color: Color.black.opacity(0.08), radius: 14, x: 0, y: 14)
        )
    }
}

private struct AmeristarPowerProgressTrack: View {
    let progress: Double

    private var clampedProgress: Double { max(0, min(1, progress)) }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.black.opacity(0.08))

                Capsule()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(hex: "#38BDF8"),
                                Color(hex: "#6366F1"),
                                Color(hex: "#F472B6"),
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: max(geo.size.width * clampedProgress, 8))
                    .shadow(color: Color(hex: "#38BDF8").opacity(0.3), radius: 10, y: 5)
            }
        }
    }
}

// MARK: - Circular Spinner

private struct AmeristarPowerCircularSpinner: View {
    let progress: Double
    @State private var rotation: Double = 0
    @State private var innerPulse: Bool = false

    private var clampedProgress: Double { max(0.04, min(1.0, progress)) }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30)) { timeline in
            GeometryReader { geo in
                let dimension = min(geo.size.width, geo.size.height)
                let lineWidth = max(8, dimension * 0.09)
                let time = timeline.date.timeIntervalSinceReferenceDate

                ZStack {
                    Circle()
                        .stroke(Color(hex: "#D7DBE8"), lineWidth: lineWidth)
                        .frame(width: dimension, height: dimension)

                    Circle()
                        .trim(from: 0, to: clampedProgress)
                        .stroke(
                            AngularGradient(
                                gradient: Gradient(colors: [
                                    Color(hex: "#38BDF8"),
                                    Color(hex: "#6366F1"),
                                    Color(hex: "#F472B6"),
                                    Color(hex: "#38BDF8"),
                                ]),
                                center: .center,
                                angle: .degrees(rotation)
                            ),
                            style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .shadow(color: Color(hex: "#38BDF8").opacity(0.35), radius: 12)
                        .frame(width: dimension, height: dimension)

                    Circle()
                        .trim(from: 0.0, to: 0.16)
                        .stroke(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.white.opacity(0.9), Color.clear]),
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                            style: StrokeStyle(lineWidth: lineWidth * 1.2, lineCap: .round)
                        )
                        .rotationEffect(.degrees(rotation))
                        .rotationEffect(.degrees(-90))
                        .blendMode(.screen)
                        .frame(width: dimension, height: dimension)

                    Circle()
                        .fill(
                            RadialGradient(
                                gradient: Gradient(colors: [
                                    Color(hex: "#F9FAFD"),
                                    Color(hex: "#E3E6EE").opacity(0.35),
                                ]),
                                center: .center,
                                startRadius: 0,
                                endRadius: dimension * 0.42
                            )
                        )
                        .frame(width: dimension * 0.76, height: dimension * 0.76)
                        .scaleEffect(innerPulse ? 1.05 : 0.96)
                        .animation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true), value: innerPulse)
                        .overlay(
                            Circle()
                                .stroke(Color(hex: "#D7DBE8"), lineWidth: 1.6)
                                .frame(width: dimension * 0.76, height: dimension * 0.76)
                        )

                    AmeristarPowerSpinnerTicks(time: time, dimension: dimension)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .onAppear {
                    innerPulse = true
                    withAnimation(.linear(duration: 2.2).repeatForever(autoreverses: false)) {
                        rotation = 360
                    }
                }
            }
        }
    }
}

private struct AmeristarPowerSpinnerTicks: View {
    let time: TimeInterval
    let dimension: CGFloat

    var body: some View {
        let tickCount = 24
        let radius = dimension / 2
        let angleStep = 2 * Double.pi / Double(tickCount)

        return ZStack {
            ForEach(0..<tickCount, id: \.self) { index in
                let dynamicScale = 0.6 + 0.35 * sin(time * 2 + Double(index) * 0.9)

                Capsule()
                    .fill(Color(hex: "#CBD3E6"))
                    .frame(width: max(dimension * 0.015, 3), height: radius * 0.24 * CGFloat(dynamicScale))
                    .offset(y: -radius * 0.72)
                    .rotationEffect(.radians(angleStep * Double(index)))
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Previews

#if canImport(SwiftUI)
import SwiftUI
#endif

@available(iOS 17.0, *)
#Preview("Vertical") {
    AmeristarPowerLoadingOverlay(progress: 0.2)
}

@available(iOS 17.0, *)
#Preview("Horizontal", traits: .landscapeRight) {
    AmeristarPowerLoadingOverlay(progress: 0.2)
}

struct AmeristarPowerLoadingOverlay_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            AmeristarPowerLoadingOverlay(progress: 0.2)
                .previewDisplayName("Vertical (Legacy)")

            AmeristarPowerLoadingOverlay(progress: 0.2)
                .previewDisplayName("Horizontal (Legacy)")
                .previewLayout(.fixed(width: 812, height: 375))
        }
    }
}
