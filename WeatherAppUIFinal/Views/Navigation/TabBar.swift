//
//  TabBar.swift
//  WeatherAppUIFinal
//
//  Created by Ghadi Almazmomi on 18/07/2026.
//

import SwiftUI


struct TabBar: View {
    @ObservedObject var viewModel: WeatherViewModel
        var action: () -> Void
    var body: some View {
   
            
            ZStack {
                // MARK: Arc Shape
                Arc()
                    .fill(Color.tabBarBackground)
                    .frame(height: 100)
                    .overlay {
                        // MARK: Arc Border
                        Arc()
                            .stroke(Color.tabBarBorder, lineWidth: 0.5)
                        
                    }
                
                HStack {
                    
                    
                    // MARK: Expand Button
                    Button {
                        action()
                    
                    }  label: {
                        Image(systemName: "mappin.and.ellipse")
                            .frame(width: 44, height: 44)
                    }
                    ZStack{
                        MyIcon()
                            .fill(Color.bar)
                            .frame(width: 258, height: 100)
                            .overlay {
                                // MARK: Arc Border
                                MyIcon()
                                    .stroke(Color.tabBarBorder, lineWidth: 0.5)
                            }
                        NeumorphicPlusButton()
                        
                    }
                    
                    
                    //   Spacer()
                    
                    // MARK: Navigation Button
                    NavigationLink {
                                        CitySearchView(viewModel: viewModel)
                                    }label: {
                        Image(systemName: "list.star")
                            .frame(width: 44, height: 44)
                    }
                }
                .font(.title2)
                .foregroundStyle(.white)
                
                
            }
            .frame(maxHeight: .infinity, alignment: .bottom)
            .ignoresSafeArea()
            
        
    }
}
#Preview {
    TabBar(
        viewModel: WeatherViewModel() // 💡 إضافة المعامل المطلوب هنا
        , action: {
                
            }
            
        )        .preferredColorScheme(.dark)
}
