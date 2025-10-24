import Combine
import SwiftUI
import WebKit

// MARK: - Протоколы

/// Протокол для управления состоянием веб-загрузки
protocol AmeristarPowerWebLoadable: AnyObject {
    var state: AmeristarPowerWebStatus { get set }
    func setAmeristarPowerConnectivity(_ available: Bool)
}

/// Протокол для мониторинга прогресса загрузки
protocol AmeristarPowerProgressMonitoring {
    func startAmeristarPowerProgressObservation()
    func monitorAmeristarPowerWebView(_ webView: WKWebView)
}

// MARK: - Основной загрузчик веб-представления

/// Класс для управления загрузкой и состоянием веб-представления
final class AmeristarPowerWebLoader: NSObject, ObservableObject, AmeristarPowerWebLoadable, AmeristarPowerProgressMonitoring {
    // MARK: - Свойства

    @Published var state: AmeristarPowerWebStatus = .standby

    let resource: URL
    private var cancellables = Set<AnyCancellable>()
    private var progressPublisher = PassthroughSubject<Double, Never>()
    private var webViewProvider: (() -> WKWebView)?

    // MARK: - Инициализация

    init(resourceURL: URL) {
        self.resource = resourceURL
        super.init()
        startAmeristarPowerProgressObservation()
    }

    // MARK: - Публичные методы

    /// Привязка веб-представления к загрузчику
    func attachAmeristarPowerWebView(factory: @escaping () -> WKWebView) {
        webViewProvider = factory
        performAmeristarPowerLoad()
    }

    /// Установка доступности подключения
    func setAmeristarPowerConnectivity(_ available: Bool) {
        switch (available, state) {
        case (true, .noConnection):
            performAmeristarPowerLoad()
        case (false, _):
            publishAmeristarPowerState(.noConnection)
        default:
            break
        }
    }

    // MARK: - Приватные методы загрузки

    /// Запуск загрузки веб-представления
    private func performAmeristarPowerLoad() {
        guard let webView = webViewProvider?() else { return }

        let request = URLRequest(url: resource, timeoutInterval: 12)
        publishAmeristarPowerState(.progressing(progress: 0))

        webView.navigationDelegate = self
        webView.load(request)
        monitorAmeristarPowerWebView(webView)
    }

    // MARK: - Методы мониторинга

    /// Наблюдение за прогрессом загрузки
    func startAmeristarPowerProgressObservation() {
        progressPublisher
            .removeDuplicates()
            .sink { [weak self] progress in
                guard let self else { return }
                let newState: AmeristarPowerWebStatus = progress < 1.0 ? .progressing(progress: progress) : .finished
                self.publishAmeristarPowerState(newState)
            }
            .store(in: &cancellables)
    }

    /// Мониторинг прогресса веб-представления
    func monitorAmeristarPowerWebView(_ webView: WKWebView) {
        webView.publisher(for: \.estimatedProgress)
            .sink { [weak self] progress in
                self?.progressPublisher.send(progress)
            }
            .store(in: &cancellables)
    }
}

// MARK: - Расширение для обработки навигации

extension AmeristarPowerWebLoader: WKNavigationDelegate {
    /// Обработка ошибок при навигации
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        handleAmeristarPowerNavigationError(error)
    }

    /// Обработка ошибок при provisional навигации
    func webView(
        _ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!,
        withError error: Error
    ) {
        handleAmeristarPowerNavigationError(error)
    }

    // MARK: - Приватные методы обработки ошибок

    /// Обобщенный метод обработки ошибок навигации
    private func handleAmeristarPowerNavigationError(_ error: Error) {
        publishAmeristarPowerState(.failure(reason: error.localizedDescription))
    }
}

// MARK: - Расширения для улучшения функциональности

extension AmeristarPowerWebLoader {
    /// Создание загрузчика с безопасным URL
    convenience init?(urlString: String) {
        guard let url = URL(string: urlString) else { return nil }
        self.init(resourceURL: url)
    }

    func publishAmeristarPowerState(_ newState: AmeristarPowerWebStatus) {
        updateAmeristarPowerState(newState)
    }
}

// MARK: - Private helpers

private extension AmeristarPowerWebLoader {
    func updateAmeristarPowerState(_ newState: AmeristarPowerWebStatus) {
        DispatchQueue.main.async {
            self.state = newState
        }
    }
}
