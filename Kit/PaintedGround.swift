import SwiftUI
import UIKit

// The painting as the ground of a screen. The feed cuts every work whole
// for a phone, on its own reflection, so on a phone it fills the frame as
// it came. In a frame of another shape (an iPad, a short sheet set to
// `whole`) the work stands whole over a soft copy of itself, never cropped
// to a strip. A new picture comes up through the old one in 0.6 s. With no
// picture the ground is bone or lamp black, and nothing says why.
struct PaintedGround: View {
    let image: UIImage?
    // How much of the ground colour lies over the picture, 0 to 1, so words
    // and dots read on any work. Bone by day, lamp black at night.
    var veil: Double = 0
    // How much more of the ground gathers toward the foot, where a screen
    // letters its small words. A shade for reading, not a decoration.
    var foot: Double = 0
    // False lets a frame of another shape crop the work to fill it.
    var whole = true
    // A closer look: the pinch's scale, from where the fingers began.
    var zoom: CGFloat = 1
    var anchor: UnitPoint = .center

    var body: some View {
        GeometryReader { frame in
            ZStack {
                Theme.ground
                if let image {
                    picture(image, in: frame.size)
                        .id(ObjectIdentifier(image))
                        .transition(.opacity)
                }
                if image != nil, veil > 0 {
                    Theme.ground.opacity(veil)
                }
                if image != nil, foot > 0 {
                    LinearGradient(colors: [Theme.ground.opacity(0), Theme.ground.opacity(foot)],
                                   startPoint: .top, endPoint: .bottom)
                        .frame(height: frame.size.height * 0.42)
                        .frame(maxHeight: .infinity, alignment: .bottom)
                }
            }
            .frame(width: frame.size.width, height: frame.size.height)
            .clipped()
        }
        .animation(.easeInOut(duration: 0.6), value: image)
        .animation(.easeInOut(duration: 0.3), value: veil)
        .animation(.easeInOut(duration: 0.3), value: foot)
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func picture(_ image: UIImage, in size: CGSize) -> some View {
        let shape = image.size.height / Swift.max(image.size.width, 1)
        let room = size.height / Swift.max(size.width, 1)
        if !whole || abs(shape - room) / Swift.max(room, 0.01) < 0.22 {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: size.width, height: size.height)
                .scaleEffect(zoom, anchor: anchor)
        } else {
            ZStack {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size.width, height: size.height)
                    .blur(radius: 36, opaque: true)
                    .overlay(Theme.lampBlack.opacity(0.35))
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: size.width, height: size.height)
                    .scaleEffect(zoom, anchor: anchor)
            }
        }
    }
}
