import SwiftUI
import CoreLocation
import BottomSheet

// MARK: - Bottom Sheet Detents

enum SheetDetent: CaseIterable {
    case minified
    case header
    case expanded

    /// Height as a fraction of the available screen height.
    func height(for totalHeight: CGFloat) -> CGFloat {
        switch self {
        case .minified: return totalHeight * 0.18
        case .header: return totalHeight * 0.42
        case .expanded: return totalHeight * 1
        }
    }
}

enum BottomSheetPosition: CGFloat, CaseIterable {
    case top = 0.83 // 702/844
    case middle = 0.385 // 325/844
}

// MARK: - Main Weather View


struct MainWeatherView: View {
    @StateObject private var viewModel = WeatherViewModel()
    @State private var showSearchView = false
     @State private var sheetHeightFraction: CGFloat = 0.385
        @State private var dragOffset: CGFloat = 0
        @State var selectedDetent: BottomSheet.PresentationDetent = .medium

       var bottomSheetTranslationProrated: CGFloat {
            let minFraction: CGFloat = 0.385
            let maxFraction: CGFloat = 0.85
            let progress = (sheetHeightFraction - minFraction) / (maxFraction - minFraction)
            return progress.clampedTo(0.0...1.0)
        }

    var body: some View {
        NavigationView {  GeometryReader { geometry in
            let totalHeight = geometry.size.height + geometry.safeAreaInsets.top + geometry.safeAreaInsets.bottom
            let currentSheetHeight = (totalHeight * sheetHeightFraction) - dragOffset
            let imageOffset = totalHeight * 0.4
            
            ZStack(alignment: .bottom) {
                // MARK: 1. BACKGROUND
                Color.background.ignoresSafeArea()
               Image("Background")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .offset(y: -bottomSheetTranslationProrated * imageOffset)
                    .opacity(1 - bottomSheetTranslationProrated)  // MARK: 2. HOUSE IMAGE
                Image("House")
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: .infinity, alignment: .top)
                    .padding(.top, 257)
                    .offset(y: -bottomSheetTranslationProrated * imageOffset)
                    .opacity(1 - bottomSheetTranslationProrated)
                
                // MARK: 3. CURRENT WEATHER HEADER
                VStack(spacing: 2) {
                    Text(viewModel.cityName.isEmpty ? "Montreal" : viewModel.cityName)
                        .font(.system(size: 34 - (bottomSheetTranslationProrated ), weight: .regular))
                        .foregroundColor(.white)
                   HStack(spacing: 8) {
                        Text(viewModel.temperatureText.isEmpty ? "19°" : viewModel.temperatureText)
                            .font(.system(size: 96 - (bottomSheetTranslationProrated * 76), weight: .thin))
                            .foregroundColor(.white)
                        
                        if bottomSheetTranslationProrated > 0.5 {
                            Text("|")
                                .foregroundColor(.white.opacity(0.5))
                                .opacity((bottomSheetTranslationProrated - 0.5) * 2)
                            
                            Text(viewModel.conditionText.isEmpty ? "Mostly Clear" : viewModel.conditionText)
                                .font(.system(size: 20, weight: .regular))
                                .foregroundColor(.white.opacity(0.8))
                                .opacity((bottomSheetTranslationProrated - 0.5) * 2)
                        }
                    }
                    
                    if bottomSheetTranslationProrated <= 0.5 {
                        VStack(spacing: 4) {
                            Text(viewModel.conditionText.isEmpty ? "Mostly Clear" : viewModel.conditionText)
                                .font(.title3.weight(.semibold))
                                .foregroundColor(.white.opacity(0.7))
                            
                            if !viewModel.highLowText.isEmpty {
                                Text(viewModel.highLowText)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundColor(.white.opacity(0.8))
                            }
                        }
                        .opacity(1 - (bottomSheetTranslationProrated * 2))
                    }
                }
                .frame(maxHeight: .infinity, alignment: .top)
               TabBar(
                    viewModel: viewModel,
                    action: {
                    }
                )
               .padding(.bottom, geometry.safeAreaInsets.bottom > 0 ? /*geometry.safeAreaInsets.bottom*/ 60 : 10)
                .frame(maxWidth: .infinity)
                .offset(y: bottomSheetTranslationProrated * 100)
                .opacity(1 - Double(bottomSheetTranslationProrated))
                .zIndex(10)
                .fullScreenCover(isPresented: $showSearchView) {
                    CitySearchView(viewModel: viewModel)
                }
                
                // MARK: 5. CUSTOM BOTTOM SHEET
                WeatherBottomSheetView(
                    viewModel: viewModel,
                    bottomSheetTranslationProrated: bottomSheetTranslationProrated,
                    selectedDetent: $selectedDetent
                )
                .frame(height: max(currentSheetHeight, 200).clampedTo(200...totalHeight * 0.95))
                .frame(maxWidth: .infinity)
                .simultaneousGesture(
                    DragGesture(minimumDistance: 15)
                        .onChanged { value in
                            dragOffset = value.translation.height
                        }
                        .onEnded { value in
                            let velocity = value.predictedEndTranslation.height
                            
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                if value.translation.height < -50 || velocity < -200 {
                                    sheetHeightFraction = 0.92 // 💡 تغيير من 0.96 إلى 0.85
                                    selectedDetent = .large
                                } else if value.translation.height > 50 || velocity > 200 {
                                    sheetHeightFraction = 0.385
                                    selectedDetent = .medium
                                }
                                dragOffset = 0
                            }
                        }
                )
                .zIndex(0)
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .navigationBarHidden(true)
        
        .onAppear {
            viewModel.requestLocation()
        }
    }
    }
}

extension Comparable {
    func clampedTo(_ range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}





#Preview {
    MainWeatherView()
        .preferredColorScheme(.dark)
}
