#if canImport(SwiftUI) && canImport(UIKit) && canImport(MetalKit)
import SwiftUI

@main
struct VICEApp: App {
    var body: some Scene {
        WindowGroup {
            VICEHomeView()
                .preferredColorScheme(.dark)
        }
    }
}
#endif
