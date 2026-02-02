//
//  EndingView.swift
//  LittleAdventures
//
//  Created by Cisino Junior on 01/02/26.
//

import SwiftUI

struct EndingView: View {

	let onPlayAgain: () -> Void

	var body: some View {
		ZStack {
			Color.black.opacity(0.85)
				.ignoresSafeArea()

			VStack(spacing: 28) {

				Text("💖")
					.font(.system(size: 64))

				Text("A Little Adventure")
					.font(.largeTitle)
					.fontWeight(.bold)

				Text("""
This little world was made with love.

Thank you for being my favorite adventure,
every single day.

I love you!
""")
				.multilineTextAlignment(.center)
				.font(.title3)
				.padding(.horizontal)

				Button(action: onPlayAgain) {
					Text("Play Again")
						.font(.headline)
						.padding(.horizontal, 28)
						.padding(.vertical, 12)
						.background(Color.pink)
						.foregroundColor(.white)
						.clipShape(Capsule())
				}
				.padding(.top, 12)
			}
			.foregroundColor(.white)
		}
		.transition(.opacity)
	}
}
