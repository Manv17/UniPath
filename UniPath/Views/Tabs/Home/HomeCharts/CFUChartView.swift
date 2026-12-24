//
//  CFUChartView.swift
//  UniPath
//
//  Created by Manveer Singh on 28/11/2026.
//

import SwiftUI
import Charts

struct CFUChartView: View {
    
    let cfuPoints: [SemesterCFUDataPoint]
    let cfu: Int
    let totalCFU: Int
    let avgCFU: Double
    
    private var remainingCFU: Int {
        max(0, totalCFU - cfu)
    }
    
    var body: some View {
        VStack(alignment: .leading){
            
            VStack(alignment: .leading, spacing: 4) {
                
                Text("CFU ATTUALI")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
                
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    
                    Text("\(cfu)")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("/ \(totalCFU)")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
            }
            
            if cfu == 0 {
                ContentUnavailableView(
                    "Nessun CFU conseguito",
                    systemImage: "chart.bar.xaxis",
                    description: Text(
                        "L'andamento dei tuoi CFU sarà disponibile dopo aver completato la prima attività."
                    )
                )
                .frame(height: 300)
            } else {
                Chart {
                    
                    ForEach(cfuPoints) { point in
                        
                        BarMark(
                            x: .value("Semestre", point.label),
                            y: .value("CFU", point.cfu)
                        )
                        .foregroundStyle(Color.accentColor)
                        .cornerRadius(5)
                        .zIndex(1)
                        .annotation(position: .top) {
                            
                            Text("\(point.cfu)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .fontWeight(.medium)
                        }
                    }
                    
                }
                .chartYScale(
                    range: .plotDimension(
                        startPadding: 0,
                        endPadding: 20
                    )
                )
                .chartScrollableAxes(.horizontal)
                .chartXVisibleDomain(length: 4)
                
                .chartXScale(
                    range: .plotDimension(
                        startPadding: 10,
                        endPadding: 10
                    )
                )
                
                .chartXAxis {
                    AxisMarks { _ in
                        AxisValueLabel()
                    }
                }
                
                .frame(height: 300)
                .padding(.vertical, 20)
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    
                    Text("Media per semestre")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(.secondary)
                    
                    Text(String(format: "%.1f", avgCFU))
                        .font(.title2)
                        .fontWeight(.bold)
                }
                .frame(maxWidth: .infinity,
                       minHeight: 50,
                       alignment: .leading)
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(Color(.secondarySystemBackground))
                )
                
                VStack(alignment: .leading, spacing: 4) {
                    
                    Text("CFU rimanenti")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(.secondary)
                    
                    Text("\(remainingCFU)")
                        .font(.title2)
                        .fontWeight(.bold)
                }
                .frame(maxWidth: .infinity,
                       minHeight: 50,
                       alignment: .leading)
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(Color(.secondarySystemBackground))
                )
            }
            
            Spacer()
        }
        .padding()
        
        
        .navigationTitle("Andamento CFU")
        .toolbarTitleDisplayMode(.inline)
    }
}

#Preview {
    
    let points = [
        SemesterCFUDataPoint(year: 1, semester: .first, cfu: 24),
        SemesterCFUDataPoint(year: 1, semester: .second, cfu: 30),
        SemesterCFUDataPoint(year: 2, semester: .first, cfu: 27),
        SemesterCFUDataPoint(year: 2, semester: .second, cfu: 33),
        SemesterCFUDataPoint(year: 3, semester: .first, cfu: 21),
        SemesterCFUDataPoint(year: 3, semester: .second, cfu: 20),
        SemesterCFUDataPoint(year: 4, semester: .first, cfu: 0),
        SemesterCFUDataPoint(year: 4, semester: .second, cfu: 0)
    ]
    
    CFUChartView(
        cfuPoints: points,
        cfu: 155,
        totalCFU: 180,
        avgCFU: 30
    )
}
