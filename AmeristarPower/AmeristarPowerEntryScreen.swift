import Foundation
import SwiftUI

struct AmeristarPowerEntryScreen: View {
    @StateObject private var loader: AmeristarPowerWebLoader

    init(loader: AmeristarPowerWebLoader) {
        _loader = StateObject(wrappedValue: loader)
    }

    var body: some View {
        ZStack {
            AmeristarPowerWebViewBox(loader: loader)
                .opacity(loader.state == .finished ? 1 : 0.5)
            switch loader.state {
            case .progressing(let percent):
                AmeristarPowerProgressIndicator(value: percent)
            case .failure(let err):
                AmeristarPowerErrorIndicator(err: err)  // err теперь String
            case .noConnection:
                AmeristarPowerOfflineIndicator()
            default:
                EmptyView()
            }
        }
    }
}

private struct AmeristarPowerProgressIndicator: View {
    let value: Double
    var body: some View {
        GeometryReader { geo in
            AmeristarPowerLoadingOverlay(progress: value)
                .frame(width: geo.size.width, height: geo.size.height)
                .background(Color.black)
        }
    }
}

private struct AmeristarPowerErrorIndicator: View {
    let err: String  // было Error, стало String
    var body: some View {
        Text("Ошибка: \(err)").foregroundColor(.red)
    }
}

private struct AmeristarPowerOfflineIndicator: View {
    var body: some View {
        Text("Нет соединения").foregroundColor(.gray)
    }
}
