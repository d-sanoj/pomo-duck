import SwiftUI
import WebKit

struct ContentView: View {
    @StateObject private var timerManager = TimerManager()
    
    init() {
        FontManager.registerFonts()
    }
    
    var body: some View {
        VStack(spacing: 5) {
            // Duck Animation Area
            DuckView(isRunning: timerManager.isRunning)
                .frame(height: 120)
            
            // Timer Display
            Text(timerManager.timeString)
                .font(.custom("BoldPixels", size: 55))
                .foregroundColor(.black)
                .padding(.horizontal)
                .padding(.bottom, 2)
            
            // Controls
            VStack(spacing: 8) {
                Button(action: {
                    // Just toggle the timer state, don't force a mode reset
                    timerManager.toggleStartPause()
                }) {
                    Text(timerManager.isRunning ? "PAUSE" : "START")
                        .font(.custom("BoldPixels", size: 24))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .background(
                            Rectangle()
                                .fill(Color.white)
                                .shadow(color: .black, radius: 0, x: 4, y: 4) // Hard shadow for pixel look
                        )
                        .overlay(
                            Rectangle()
                                .stroke(Color.black, lineWidth: 3)
                        )
                }
                .buttonStyle(.plain)
                
                HStack(spacing: 12) {
                    Button(action: {
                        // Toggle between Work and Break
                        if timerManager.mode == .work {
                            timerManager.setMode(.shortBreak)
                        } else {
                            timerManager.setMode(.work)
                        }
                    }) {
                        Text(timerManager.mode == .work ? "BREAK" : "FOCUS")
                            .font(.custom("BoldPixels", size: 18))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 24) // Force identical content height
                            .padding(.vertical, 6)
                            .background(
                                Rectangle()
                                    .fill(Color.white)
                                    .shadow(color: .black, radius: 0, x: 3, y: 3)
                            )
                            .overlay(
                                Rectangle()
                                    .stroke(Color.black, lineWidth: 3)
                            )
                    }
                    .buttonStyle(.plain)
                    
                    Button(action: {
                        timerManager.resetTimer()
                    }) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 18, weight: .black, design: .monospaced))
                            .foregroundColor(.black)
                            .frame(height: 24) // Force identical content height
                            .padding(.vertical, 6)
                            .padding(.horizontal, 10)
                            .background(
                                Rectangle()
                                    .fill(Color.white)
                                    .shadow(color: .black, radius: 0, x: 3, y: 3)
                            )
                            .overlay(
                                Rectangle()
                                    .stroke(Color.black, lineWidth: 3)
                            )
                    }
                    .buttonStyle(.plain)
                }
                

            }
            .padding(.horizontal, 20)
        }
        .padding()
        .frame(width: 300, height: 300) // Force square size
        .background(Color.white)
        .cornerRadius(30) // Rounded corners for widget look
    }
}

// Helper to display a GIF using WKWebView

// Font Registration Helper
import CoreText

struct FontManager {
    static func registerFonts() {
        guard let fontPath = ResourceManager.url(forResource: "BoldPixels", withExtension: "ttf"),
              let fontDataProvider = CGDataProvider(url: fontPath as CFURL),
              let font = CGFont(fontDataProvider) else {
            print("Failed to load font")
            return
        }
        var error: Unmanaged<CFError>?
        if !CTFontManagerRegisterGraphicsFont(font, &error) {
            print("Error registering font: \(error.debugDescription)")
        }
    }
}

struct DuckView: View {
    var isRunning: Bool
    
    var body: some View {
        ZStack {
            if isRunning {
                if let gifPath = ResourceManager.path(forResource: "duck", ofType: "gif") {
                    GifView(gifPath: gifPath)
                        .id("running")
                } else {
                     Text("GIF Not Found")
                }
            } else {
                // Static image when paused
                if let imagePath = ResourceManager.path(forResource: "duck_static", ofType: "png"),
                   let nsImage = NSImage(contentsOfFile: imagePath) {
                    Image(nsImage: nsImage)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxHeight: 150)
                } else {
                     Text("🦆 (Static Not Found)")
                        .font(.system(size: 100))
                }
            }
        }
    }
}

struct GifView: NSViewRepresentable {
    let gifPath: String

    func makeNSView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.setValue(false, forKey: "drawsBackground") // Transparent background
        return webView
    }

    func updateNSView(_ nsView: WKWebView, context: Context) {
        let url = URL(fileURLWithPath: gifPath)
        let data = try? Data(contentsOf: url)
        
        if let data = data {
            nsView.load(data, mimeType: "image/gif", characterEncodingName: "UTF-8", baseURL: url.deletingLastPathComponent())
        }
    }
}
