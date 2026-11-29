import SwiftUI
@preconcurrency import WebKit

struct GiftNotesView: View {
    @ObservedObject private var library = GiftNotesLibrary.shared
    @State private var selection: GiftNote?

    var body: some View {
        DetailScroll(title: "Gift Notes") {
            GlassCard {
                VStack(alignment: .leading, spacing: 10) {
                    Label("A good idea, kept well", systemImage: "envelope.open")
                        .font(.title2.weight(.bold)).foregroundStyle(GCColor.text)
                    Text("Walkthroughs for your people, plans and memories. Articles open online; short summaries are kept on this device.")
                        .font(.subheadline).foregroundStyle(GCColor.text.opacity(0.65))
                }.frame(maxWidth: .infinity, alignment: .leading)
            }
            ForEach(library.topics) { topic in
                Button { selection = topic } label: {
                    SimpleItemCard(title: topic.title, subtitle: topic.summary, symbol: topic.symbol, tint: GCColor.accent)
                }.buttonStyle(.plain)
            }
        }
        .task { library.refresh(clientID: ClientIdentity.current) }
        .sheet(item: $selection) { GiftArticleSheet(topic: $0) }
    }
}

private struct GiftArticleSheet: View {
    let topic: GiftNote
    @Environment(\.dismiss) private var dismiss
    @State private var loading = true
    @State private var failed = false
    @State private var retryID = UUID()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Text(GiftNotesLibrary.endpoint.host ?? "")
                    .font(.caption).foregroundStyle(.secondary).padding(10)
                Divider()
                ZStack {
                    GiftArticlePage(address: GiftNotesLibrary.guideURL(for: topic)) { success in
                        loading = false
                        failed = !success
                    }
                    .id(retryID)
                    .accessibilityHidden(loading || failed)
                    if loading || failed {
                        Color(uiColor: .systemBackground).ignoresSafeArea(edges: .bottom)
                        VStack(spacing: 16) {
                            if failed {
                                Image(systemName: "wifi.exclamationmark").font(.largeTitle)
                                Text("The guide is unavailable").font(.headline)
                                Text(topic.summary).foregroundStyle(.secondary)
                                Text("Check your connection, then try again.").font(.caption)
                                Button("Reload guide") {
                                    failed = false
                                    loading = true
                                    retryID = UUID()
                                }.buttonStyle(.borderedProminent)
                            } else {
                                ProgressView("Opening guide…")
                            }
                        }.multilineTextAlignment(.center).padding(24)
                    }
                }
            }
            .navigationTitle(topic.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Close") { dismiss() }.accessibilityIdentifier("gift-for-you.help.close")
                }
            }
        }
        .tint(GCColor.accent)
    }
}

private struct GiftArticlePage: UIViewRepresentable {
    let address: URL
    let completion: (Bool) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(address: address, completion: completion) }
    func makeUIView(context: Context) -> WKWebView {
        let settings = WKWebViewConfiguration()
        settings.websiteDataStore = .nonPersistent()
        settings.defaultWebpagePreferences.allowsContentJavaScript = false
        let view = WKWebView(frame: .zero, configuration: settings)
        view.navigationDelegate = context.coordinator
        view.load(URLRequest(url: address, timeoutInterval: 20))
        return view
    }
    func updateUIView(_ view: WKWebView, context: Context) {}
    static func dismantleUIView(_ view: WKWebView, coordinator: Coordinator) {
        view.navigationDelegate = nil
        view.stopLoading()
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        private let address: URL
        private let completion: (Bool) -> Void
        init(address: URL, completion: @escaping (Bool) -> Void) {
            self.address = address
            self.completion = completion
        }
        func webView(_ view: WKWebView, decidePolicyFor action: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let url = action.request.url, url.scheme == address.scheme,
                  url.host == address.host, url.port == address.port,
                  url.path == address.path, url.query == address.query else {
                completion(false)
                decisionHandler(.cancel)
                return
            }
            decisionHandler(.allow)
        }
        func webView(_ view: WKWebView, decidePolicyFor response: WKNavigationResponse,
                     decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
            guard let http = response.response as? HTTPURLResponse,
                  (200..<300).contains(http.statusCode), http.mimeType == "text/html" else {
                completion(false)
                decisionHandler(.cancel)
                return
            }
            decisionHandler(.allow)
        }
        func webView(_ view: WKWebView, didFinish navigation: WKNavigation!) { completion(true) }
        func webView(_ view: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            if (error as NSError).code != NSURLErrorCancelled { completion(false) }
        }
        func webView(_ view: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            if (error as NSError).code != NSURLErrorCancelled { completion(false) }
        }
        func webViewWebContentProcessDidTerminate(_ view: WKWebView) { completion(false) }
    }
}
