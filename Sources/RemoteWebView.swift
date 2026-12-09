import SwiftUI
import WebKit

/// 承载网页控制台的 WKWebView。
/// - 允许 http 明文（Info.plist 里已开 ATS 例外）
/// - 关掉长按菜单、双击缩放、橡皮筋，避免和远控手势打架
/// - 禁用 pinch，缩放交给页面底部的「缩放」按钮
struct RemoteWebView: UIViewRepresentable {
    let url: URL
    let reloadToken: Int

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []

        let wv = WKWebView(frame: .zero, configuration: config)
        wv.navigationDelegate = context.coordinator
        wv.uiDelegate = context.coordinator
        wv.allowsBackForwardNavigationGestures = false
        wv.isOpaque = false
        wv.backgroundColor = .black
        wv.scrollView.backgroundColor = .black
        wv.scrollView.bounces = false
        wv.scrollView.bouncesZoom = false
        wv.scrollView.contentInsetAdjustmentBehavior = .never
        wv.scrollView.pinchGestureRecognizer?.isEnabled = false
        wv.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS "
            + UIDevice.current.systemVersion.replacingOccurrences(of: ".", with: "_")
            + " like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1 RemoteCtrlApp/2.0"

        let css = """
        (function(){
          var s = document.createElement('style');
          s.textContent = '*{-webkit-touch-callout:none;}html,body{overscroll-behavior:none;}';
          document.documentElement.appendChild(s);
          document.addEventListener('gesturestart', function(e){ e.preventDefault(); }, {passive:false});
        })();
        """
        wv.configuration.userContentController.addUserScript(
            WKUserScript(source: css, injectionTime: .atDocumentEnd, forMainFrameOnly: true)
        )

        wv.load(URLRequest(url: url))
        context.coordinator.lastToken = reloadToken
        return wv
    }

    func updateUIView(_ wv: WKWebView, context: Context) {
        if context.coordinator.lastToken != reloadToken {
            context.coordinator.lastToken = reloadToken
            wv.load(URLRequest(url: url))
        }
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        var lastToken = -1

        func webView(_ webView: WKWebView,
                     contextMenuConfigurationForElement elementInfo: WKContextMenuElementInfo,
                     completionHandler: @escaping (UIContextMenuConfiguration?) -> Void) {
            completionHandler(nil)
        }

        func webView(_ webView: WKWebView,
                     didFailProvisionalNavigation navigation: WKNavigation!,
                     withError error: Error) {
            // 连接失败时给出可见反馈，避免用户看到纯黑屏
            let html = """
            <html><head><meta name="viewport" content="width=device-width, initial-scale=1">
            <style>body{background:#0e1015;color:#e8eaee;font-family:-apple-system;
            display:flex;align-items:center;justify-content:center;height:100vh;margin:0;text-align:center;padding:24px}
            .t{font-size:17px;font-weight:600;margin-bottom:10px}.s{font-size:13px;color:#8a8f98;line-height:1.7}</style></head>
            <body><div><div class="t">连不上服务器</div>
            <div class="s">检查电脑上的 RemoteServer.exe 是否在运行、<br>手机和电脑是否在同一个网络 / Tailscale 是否在线。<br>点右上角齿轮可以改地址重试。</div></div></body></html>
            """
            webView.loadHTMLString(html, baseURL: nil)
        }
    }
}