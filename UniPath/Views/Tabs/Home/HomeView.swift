//
//  HomeView.swift
//  UniPath
//
//  Created by Manveer Singh on 14/09/2026.
//

import SwiftUI

struct HomeView: View {
    
    let career: Career
    
    var body: some View {
        
        let statistics = CareerStatistics(courses: career.courses, honorValue: career.honorValue, finalExam: career.finalExam, internships: career.internships, enrollmentYear: career.enrollmentYear, currentAcademicYear: career.currentAccademicYear)
        
        NavigationStack {
            ScrollView {
                
                VStack(spacing: 16) {
                    
                    NavigationLink {
                        GPAChartView(
                            gpaPoints: statistics.weightedAverageTrend,
                            avg: statistics.weightedAverage ?? 0
                        )
                    } label: {
                        StatisticLargeCard(
                            title: "Media ponderata",
                            color: .blue,
                            value: statistics.weightedAverage ?? 0,
                            maxValue: 30,
                            minValue: 18
                        )
                    }
                    .buttonStyle(.plain)
                    
                    HStack(spacing: 12) {
                        
                        NavigationLink {
                            CFUChartView(cfuPoints: statistics.semesterCFUTrend, cfu: statistics.completedCFU, totalCFU: career.degreeType.defaultTotalCFU, avgCFU: statistics.averageCFUPerSemester)
                        } label: {
                            StatisticSmallCard(
                                title: "CFU",
                                color: .teal,
                                value: statistics.completedCFU,
                                maxValue: career.degreeType.defaultTotalCFU,
                                minValue: 0
                            )
                        }
                        .buttonStyle(.plain)
                        
                        NavigationLink {
                            GraduationBaseView(graduationBase: statistics.graduationBase, finalExam: career.finalExam, projectedGrade: statistics.projectedGrade)
                        } label: {
                            StatisticSmallCard(
                                title: "Base di laurea",
                                color: .indigo,
                                value: Int(statistics.graduationBase),
                                maxValue: 110,
                                minValue: 66
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
            .background(
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
            )
            .navigationTitle("Home")
        }
    }
}

#Preview {
    HomeView(career: Career(
        fullName: "Mario Rossi",
        enrollmentYear: 2022,
        courses: [Course(name: "Prova", cfu: 2, type: .graded, year: 1, semester: .first, status: .completed, date: Date.now, grade: 18),
                  Course(name: "Biologia", cfu: 9, type: .graded, year: 2, semester: .second, status: .completed, date: Calendar.current.date(
                    from: DateComponents(
                        year: 2026,
                        month: 10,
                        day: 15
                    )
                  ),grade: 25)]
    )
    )
}
