#if canImport(SwiftUI) && canImport(UIKit) && canImport(MetalKit)
import SwiftUI

struct VICEHomeView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                Image(systemName: "view.3d")
                    .font(.system(size: 54, weight: .light))
                    .foregroundStyle(.cyan)

                Text("PROJECT VICE")
                    .font(.largeTitle.bold())

                Text("Local graphics research")
                    .foregroundStyle(.secondary)

                NavigationLink {
                    VICEGraphicsScreen()
                } label: {
                    Label("Run Metal test", systemImage: "play.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.cyan.opacity(0.18), in: RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain)

                Text("This demo renders a simple animated shape using Apple's Metal API. It is not a GTA VI port or emulator.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(24)
            .navigationTitle("VICE Lab")
        }
    }
}

private struct VICEGraphicsScreen: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> VICEGraphicsViewController {
        VICEGraphicsViewController()
    }

    func updateUIViewController(_ controller: VICEGraphicsViewController, context: Context) {}
}
#endif
