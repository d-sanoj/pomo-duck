import AppKit

func processIcon() {
    let cwd = FileManager.default.currentDirectoryPath
    let sourcePath = cwd + "/Sources/Resources/icon.png"
    let outPath = cwd + "/icon_base.png" // The square, white-bg result
    
    guard let image = NSImage(contentsOfFile: sourcePath) else {
        print("Error: Could not load icon.png")
        exit(1)
    }
    
    // Target size: Max dimension, square
    let maxDim = max(image.size.width, image.size.height)
    let newSize = NSSize(width: maxDim, height: maxDim)
    
    // Create new image with white background
    let newImage = NSImage(size: newSize)
    newImage.lockFocus()
    
    // Fill White
    NSColor.white.set()
    NSRect(origin: .zero, size: newSize).fill()
    
    // Draw centered
    let x = (maxDim - image.size.width) / 2
    let y = (maxDim - image.size.height) / 2
    image.draw(in: NSRect(x: x, y: y, width: image.size.width, height: image.size.height),
               from: .zero,
               operation: .sourceOver,
               fraction: 1.0)
               
    newImage.unlockFocus()
    
    // Save as PNG
    if let tiff = newImage.tiffRepresentation,
       let bitmap = NSBitmapImageRep(data: tiff),
       let png = bitmap.representation(using: .png, properties: [:]) {
        try? png.write(to: URL(fileURLWithPath: outPath))
        print("Created icon_base.png")
    } else {
        print("Error saving PNG")
        exit(1)
    }
}

processIcon()
