//
//  InterestGridView.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 16/12/26.
//


import SwiftUI

struct InterestGridView: View {
    private let interests: [Interest] = [
        Interest(
            number: "01",
            title: "TECHNOLOGY",
            description: "Building things with code.",
            icon: "laptopcomputer"
        ),
        Interest(
            number: "02",
            title: "TRAVEL",
            description: "Discovering new places.",
            icon: "airplane"
        ),
        Interest(
            number: "03",
            title: "CREATIVITY",
            description: "Capturing ideas and stories.",
            icon: "camera"
        ),
        Interest(
            number: "04",
            title: "LANGUAGES",
            description: "Connecting through languages.",
            icon: "character.book.closed"
        )
    ]

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: -5) {
                Text("BEYOND THE")
                    .foregroundStyle(.primary)

                Text("MAP.")
                    .italic()
                    .foregroundStyle(.blue)
            }
            .font(.system(size: 36, weight: .black))
            .tracking(-1.8)

            Text("THINGS THAT INSPIRE ME.")
                .font(.system(size: 9, weight: .semibold))
                .tracking(1.4)
                .foregroundStyle(.secondary)
                .padding(.top, 12)
                .padding(.bottom, 28)

            LazyVGrid(columns: columns, spacing: 14) {
                ForEach(interests) { interest in
                    interestCard(interest)
                }
            }
        }
        .padding(.horizontal, 30)
        .padding(.vertical, 40)
    }

    private func interestCard(_ interest: Interest) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                Image(systemName: interest.icon)
                    .font(.system(size: 29, weight: .light))
                    .foregroundStyle(.blue)

                Spacer()

                Text(interest.number)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            .padding(.bottom, 30)

            Text(interest.title)
                .font(.system(size: 11, weight: .bold))
                .tracking(0.8)
                .foregroundStyle(.primary)

            Text(interest.description)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .padding(.top, 5)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .frame(height: 145)
        .background(Color(uiColor: .secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

private struct Interest: Identifiable {
    let number: String
    let title: String
    let description: String
    let icon: String

    var id: String { number }
}

#Preview {
    ScrollView {
        InterestGridView()
    }
}
