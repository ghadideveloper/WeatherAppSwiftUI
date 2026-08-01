//
//  CitySearchView.swift
//  WeatherApp
//
//  Full-screen search overlay presented from the "+" floating button.
//  Results render as asymmetric dark-purple cards with a diagonal split
//  color accent and a 3D-style cloud overlay, mirroring the reference design.
//

import SwiftUI

struct CitySearchView: View {
    @ObservedObject var viewModel: WeatherViewModel
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isFieldFocused: Bool
    
    var body: some View {
        ZStack {
            // MARK: Background
            Color.background
                .ignoresSafeArea()

            VStack(spacing: 20) {

                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 16) {
                        if viewModel.isSearching {
                            ProgressView()
                                .tint(.white)
                                .padding(.top, 40)
                        } else if viewModel.searchResults.isEmpty && !viewModel.searchQuery.isEmpty {
                            emptyState
                        }

                        ForEach(viewModel.searchResults) { result in
                            CityResultCard(result: result) {
                                viewModel.selectCity(result)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 40)
                }
                .safeAreaInset(edge: .top) {
                    EmptyView()
                        .frame(height: 110)
                }
            }
            .padding(.top, 12)
        }
        .onAppear {
            isFieldFocused = true
        }
        .overlay {
            // MARK: Navigation Bar
            NavigationBar(searchText: $viewModel.searchQuery)
                .onChange(of: viewModel.searchQuery) { _, newValue in
                    viewModel.onSearchQueryChanged(newValue)
                }
        }
        .navigationBarHidden(true)
    }


    // MARK: - Search Field


    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "mappin.slash")
                .font(.system(size: 28))
                .foregroundStyle(.white.opacity(0.3))
            Text("No cities found")
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.5))
        }
        .padding(.top, 40)
    }
}

// MARK: - City Result Card

struct CityResultCard: View {
    let result: CitySearchResult
    let onSelect: () -> Void

    var body: some View {
//        Button(action: onSelect) {
            ZStack(alignment: .bottom/*topLeading*/) {
//                // Diagonal split color accent
//                DiagonalSplitBackground()
                // MARK: Trapezoid
                Trapezoid()
                    .fill(Color.weatherWidgetBackground)
                    .frame(width: 342, height: 184)
                /*
                // Cloud overlay motif
                Image(systemName: result.conditionSymbol)
                    .font(.system(size: 70, weight: .thin))
                    .foregroundStyle(.white.opacity(0.16))
                    .offset(x: 90, y: -6)

                VStack(alignment: .leading, spacing: 6) {
                    Spacer()

                    Text(result.geocoding.name)
                        .font(.system(size: 19, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)

                    Text(result.geocoding.state?.isEmpty == false ? "\(result.geocoding.state!), \(result.geocoding.country)" : result.geocoding.country)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.65))

                    Spacer().frame(height: 4)

                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        if result.isLoading {
                            ProgressView()
                                .tint(.white)
                                .scaleEffect(0.7)
                        } else if let temperature = result.temperature {
                            Text("\(Int(temperature.rounded()))°")
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                        }
                    }
                }
                .padding(18)
            }
        }
        .buttonStyle(.plain)
        .frame(height: 130)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.25), radius: 12, x: 0, y: 6)
                 */
                // MARK: Content
                HStack(alignment: .bottom, spacing: 0) {
                    VStack(alignment: .leading, spacing: 8) {
                        // MARK: Forecast Temperature
                        if result.isLoading {
                            ProgressView()
                                .tint(.white)
                                .scaleEffect(0.7)
                        } else if let temperature = result.temperature {
                            Text("\(Int(temperature.rounded()))°")
                                .font(.system(size: 64))
                        }
                        
                        
                        
                        VStack(alignment: .leading, spacing: 2) {
                            // MARK: Forecast Temperature Range
                            Text("H:\(Int(result.geocoding.lat.rounded()))°  L:\(Int(result.geocoding.lon.rounded()))°")
                                .font(.footnote)
                                .foregroundColor(.secondary)
                            
                            // MARK: Forecast Location
                            Text(result.geocoding.displayName)
                                .font(.body)
                                .lineLimit(1)
                        }
                    }
//                }
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 0) {
                        // MARK: Forecast Large Icon
                        Image(systemName: result.conditionSymbol)
                            .font(.system(size: 90, weight: .regular))
                            .padding(.trailing, 4)
                            .padding(.bottom, 40)
                            .frame(height: 110)
                        // MARK: Weather
                        Text(result.localizedConditionName)
                            .font(.footnote)
                            .padding(.trailing, 24)
                    }
                }
                .foregroundColor(.white)
//                .padding(.bottom, 20)
//                .padding(.leading, 20)
                .padding(.horizontal, 20)
                                .padding(.bottom, 16)
            }
            .frame(width: 342, height: 184, alignment: .bottom)
        }
    }





#Preview {
    CitySearchView(viewModel: WeatherViewModel())
        .preferredColorScheme(.dark)
}
