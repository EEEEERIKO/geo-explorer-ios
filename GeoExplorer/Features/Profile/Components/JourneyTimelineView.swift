//
//  JourneyTimelineView.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 16/12/26.
//

import SwiftUI

struct JourneyTimelineView: View {
    private let destinations: [Destination] = [
        Destination(
            number: "01",
            name: "Barcelona",
            country: "SPAIN",
            region: "EUROPE",
            imageName: "BarcelonaImage"
        ),
        Destination(
            number: "02",
            name: "Medellín",
            country: "COLOMBIA",
            region: "SOUTH AMERICA",
            imageName: "MedellinImage"
        ),
        Destination(
            number: "03",
            name: "São Paulo",
            country: "BRAZIL",
            region: "SOUTH AMERICA",
            imageName: "SaoPauloImage"
        ),
        Destination(
            number: "04",
            name: "Entre Ríos",
            country: "ARGENTINA",
            region: "SOUTH AMERICA",
            imageName: "EntreRiosImage"
        ),
        Destination(
            number: "05",
            name: "Switzerland",
            country: "SWITZERLAND",
            region: "EUROPE",
            imageName: "SwitzerlandImage"
        )
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            // Section heading
            VStack(alignment: .leading, spacing: -5) {
                Text("PLACES I'VE")
                    .foregroundStyle(.primary)

                Text("called home.")
                    .italic()
                    .foregroundStyle(.orange)
            }
            .font(.system(size: 36, weight: .black))
            .tracking(-1.8)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, 12)

            Text("A COLLECTION OF PLACES AND MEMORIES.")
                .font(.system(size: 9, weight: .semibold))
                .tracking(1.4)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.bottom, 32)

            // Destinations
            VStack(spacing: 38) {
                ForEach(destinations) { destination in
                    destinationView(destination)
                }
            }
        }
        .padding(.horizontal, 30)
        .padding(.vertical, 40)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func destinationView(
        _ destination: Destination
    ) -> some View {
        VStack(alignment: .leading, spacing: 0) {

            // Destination image
            GeometryReader { geometry in
                Image(destination.imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(
                        width: geometry.size.width,
                        height: 210
                    )
                    .clipped()
                    .clipShape(
                        RoundedRectangle(cornerRadius: 8)
                    )
            }
            .frame(height: 210)

            // Destination information
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(destination.country + " · " + destination.region)
                        .font(.system(size: 9, weight: .semibold))
                        .tracking(1.2)
                        .foregroundStyle(.secondary)

                    Text(destination.name + ".")
                        .font(.system(size: 29, weight: .bold))
                        .tracking(-1.2)
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 8)

                Text(destination.number)
                    .font(.system(size: 22, weight: .light))
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 16)

            Rectangle()
                .fill(Color.primary.opacity(0.18))
                .frame(height: 1)
                .padding(.top, 18)
        }
    }
}

private struct Destination: Identifiable {
    let number: String
    let name: String
    let country: String
    let region: String
    let imageName: String

    var id: String { number }
}

#Preview {
    ScrollView {
        JourneyTimelineView()
    }
}
