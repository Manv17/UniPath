//
//  GPAChartViewView.swift
//  UniPath
//
//  Created by Manveer Singh on 17/11/2026.
//

import SwiftUI
import Charts

struct GPAChartView: View {
    
    let gpaPoints: [GPADataPoint]
    let avg: Double
    
    @State private var selectedDate: Date?
    @State private var selectedRange: ChartRange = .all
    
    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter
    }()
    
    private var selectedGPA: GPADataPoint? {
        guard let selectedDate else {
            return nil
        }
        
        return gpaPoints.min { first, second in
            abs(first.date.timeIntervalSince(selectedDate)) <
                abs(second.date.timeIntervalSince(selectedDate))
        }
    }
    
    enum ChartRange: String, CaseIterable {
        case sixMonths = "6M"
        case oneYear = "Anno"
        case all = "Tutto"
    }
    
    private var visibleDomain: TimeInterval {
        
        let day: TimeInterval = 3600 * 24
        let padding: TimeInterval = day * 30
        
        switch selectedRange {
            
        case .sixMonths:
            return day * 30 * 6 + padding
            
        case .oneYear:
            return day * 365 + (padding * 4)
            
        case .all:
            guard
                let firstDate = gpaPoints.first?.date,
                let lastDate = gpaPoints.last?.date
            else {
                return day * 365
            }
            
            let dataDuration = lastDate.timeIntervalSince(firstDate)
            
            return dataDuration + padding
        }
    }
    
    var body: some View {
        
        VStack() {
            
            Picker("Periodo", selection: $selectedRange) {
                ForEach(ChartRange.allCases, id: \.self) { range in
                    Text(range.rawValue)
                        .tag(range)
                }
            }
            .pickerStyle(.segmented)
            .padding(.bottom)
            
            VStack(alignment: .leading, spacing: 4) {
                
                Text("MEDIA ATTUALE")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
                
                Text(String(format: "%.2f", avg))
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text(Self.dateFormatter.string(from: Date.now))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                Color(.secondarySystemBackground),
                in: RoundedRectangle(cornerRadius: 12)
            )
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
            .opacity(selectedDate == nil ? 1 : 0)
            
            Chart {
                
                ForEach(gpaPoints) { point in
                    
                    LineMark(
                        x: .value("Data", point.date),
                        y: .value("Media", point.average)
                    )
                    .interpolationMethod(.catmullRom)
                    
                    AreaMark(
                        x: .value("Data", point.date),
                        yStart: .value("Minimo", 18),
                        yEnd: .value("Media", point.average)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(
                        Color.accentColor.opacity(0.15)
                    )
                    
                    PointMark(
                        x: .value("Data", point.date),
                        y: .value("Media", point.average)
                    )
                }
                
                RuleMark(
                    y: .value("Media", avg)
                )
                .foregroundStyle(.secondary)
                .lineStyle(
                    StrokeStyle(
                        lineWidth: 2,
                        dash: [5, 5]
                    )
                )
                .annotation(
                    position: .top,
                    alignment: .trailing
                ) {
                    Text(
                        String(
                            format: "Media: %.2f",
                            avg
                        )
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
                
                if let selectedGPA {
                    
                    RuleMark(
                        x: .value(
                            "Data",
                            selectedGPA.date,
                            unit: .day
                        )
                    )
                    .foregroundStyle(.secondary)
                    .annotation(
                        position: .top,
                        overflowResolution: .init(
                            x: .fit,
                            y: .disabled
                        )
                    ) {
                        
                        VStack(
                            alignment: .leading,
                            spacing: 4
                        ) {
                            
                            Text("MEDIA")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundStyle(.secondary)
                            
                            Text(
                                String(
                                    format: "%.2f",
                                    selectedGPA.average
                                )
                            )
                            .font(.title2)
                            .fontWeight(.bold)
                            
                            if let grade = selectedGPA.courseGrade {
                                Text("\(selectedGPA.courseName) (\(grade))")
                                    .font(.subheadline)
                            }
                            
                            Text(
                                Self.dateFormatter.string(
                                    from: selectedGPA.date
                                )
                            )
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(
                            Color(.secondarySystemBackground),
                            in: RoundedRectangle(
                                cornerRadius: 12
                            )
                        )
                    }
                }
            }
            .chartXSelection(value: $selectedDate)
            .chartYScale(
                domain: 18...30,
                range: .plotDimension(
                    startPadding: 10,
                    endPadding: 10
                )
            )
            .chartXScale(
                range: .plotDimension(
                    startPadding: 10,
                    endPadding: 10
                )
            )
            .chartScrollableAxes(.horizontal)
            .chartXVisibleDomain(
                length: visibleDomain
            )
            .chartScrollPosition(
                initialX: Date.now
            )
            .frame(height: 300)
            .scrollClipDisabled()
            .padding()
            
            Spacer()
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 4)
        
        .navigationTitle("Media ponderata")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    
    let points = [
        GPADataPoint(
            date: Calendar.current.date(
                from: DateComponents(
                    year: 2023,
                    month: 1,
                    day: 15
                )
            )!,
            courseName: "Analisi 1",
            courseGrade: 21,
            average: 21.0
        ),
        
        GPADataPoint(
            date: Calendar.current.date(
                from: DateComponents(
                    year: 2025,
                    month: 3,
                    day: 10
                )
            )!,
            courseName: "Fisica",
            courseGrade: 30,
            average: 26.2
        ),
        
        GPADataPoint(
            date: Calendar.current.date(
                from: DateComponents(
                    year: 2026,
                    month: 6,
                    day: 20
                )
            )!,
            courseName: "Programmazione",
            courseGrade: 27,
            average: 27.4
        ),
        
        GPADataPoint(
            date: Calendar.current.date(
                from: DateComponents(
                    year: 2026,
                    month: 9,
                    day: 5
                )
            )!,
            courseName: "Reti",
            courseGrade: 21,
            average: 24.1
        ),
        
        GPADataPoint(
            date: Calendar.current.date(
                from: DateComponents(
                    year: 2026,
                    month: 11,
                    day: 5
                )
            )!,
            courseName: "Telecomunicazioni e Ricerca",
            courseGrade: 30,
            average: 29.1
        )
    ]
    
    GPAChartView(
        gpaPoints: points, avg: 26.00
    )
}
