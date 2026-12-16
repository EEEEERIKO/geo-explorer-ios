//
//  ProfileHeroView.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 16/12/26.
//

import SwiftUI

struct ProfileHeroView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            //Editorial Header

            HStack {
                Text("GEOEXPLORER®")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(1.5)

                Spacer()

                Text("PROFILE")
                    .font(.system(size: 10, weight: .medium))
                    .tracking(1)
                    .foregroundStyle(.secondary)
                    

                
            }
            .padding(.bottom, 15)
            .padding(.horizontal, 45)

            // Main Title
            VStack(alignment: .leading, spacing: -5) {
                Text("A WORLD")
                    .foregroundStyle(.primary)

                Text("IN PROGRESS.")
                    .italic()
                    .foregroundStyle(.blue)
            }
            .font(.system(size: 43, weight: .black))
            .tracking(-2)
            .lineLimit(1)
            .minimumScaleFactor(0.65)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, 10)
            .padding(.horizontal, 45)


            
            //Portrait

            
            Image("ProfilePortrait")
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 430)
                .clipped()
                .overlay {
                    VStack(spacing: 0) {
                        // Degradado superior
                        LinearGradient(
                            stops: [
                                .init(color: Color(uiColor: .systemBackground), location: 0),
                                .init(color: Color(uiColor: .systemBackground).opacity(0.75), location: 0.06),
                                .init(color: Color(uiColor: .systemBackground).opacity(0), location: 1)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: 110)

                        Spacer(minLength: 0)

                        // Degradado inferior
                        LinearGradient(
                            stops: [
                                .init(color: Color(uiColor: .systemBackground), location: 0),
                                .init(color: Color(uiColor: .systemBackground).opacity(0.85), location: 0.3),
                                .init(color: Color(uiColor: .systemBackground).opacity(0), location: 1)
                            ],
                            startPoint: .bottom,
                            endPoint: .top
                        )
                        .frame(height: 110)
                    }
                }
                .accessibilityLabel("Portrait of Erik Valencia")

            //Identity

            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 7) {
                    Text("ERIK VALENCIA")
                        .font(.system(size: 25, weight: .bold))
                        .tracking(-1)

                    Text("PASSIONATE TRAVELER")
                        .font(.system(size: 10, weight: .semibold))
                        .tracking(1.4)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text("01")
                    .font(.system(size: 34, weight: .light))
                    .foregroundStyle(.secondary)
            }
            
            .padding(.bottom, 10)
            .padding(.horizontal, 45)


            HStack {
                Text("SCROLL TO DISCOVER")
                    .font(.system(size: 9, weight: .semibold))
                    .tracking(1.5)

                

                Image(systemName: "arrow.down")
                    .font(.system(size: 13, weight: .medium))
            }
            .foregroundStyle(.secondary)
            .padding(.top, 22)
            .padding(.horizontal, 45)
            .frame(maxWidth: .infinity)
        }
        .padding(.bottom, 40)
        .padding(.horizontal, 45)
        .frame(maxWidth: .infinity, alignment: .leading)
        .foregroundStyle(.primary)
    }
        

}


#Preview {
    ScrollView {
        ProfileHeroView()
    }
}
