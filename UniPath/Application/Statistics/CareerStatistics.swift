//
//  CareerStatistics.swift
//  UniPath
//
//  Created by Manveer Singh on 12/09/2026.
//

import Foundation

struct CareerStatistics {
    
    let courses: [Course]
    let honorValue: Double
    let finalExam: FinalExam?
    let internships: [Internship]
    let enrollmentYear : Int
    let currentAcademicYear: Int
    
    var completedCFU: Int {
        var totalCFU = 0
        
        for course in courses {
            if course.status == .completed {
                totalCFU += course.cfu
            }
        }
        
        if let finalExam = finalExam {
            if finalExam.isCompleted{
                totalCFU += finalExam.cfu
            }
        }
        
        for internship in internships {
            if internship.status == .completed{
                totalCFU += internship.cfu
            }
        }
        
        return totalCFU
    }
    
    var weightedAverage: Double? {
        var totalCFU = 0
        var weightedSum = 0.0
        
        for course in courses {
            if course.status == .completed,
               let grade = course.grade {
                
                totalCFU += course.cfu
                
                var value = Double(grade)
                
                if grade == 30 && course.honor {
                    value = honorValue
                }
                
                weightedSum += value * Double(course.cfu)
            }
        }
        
        if totalCFU == 0 {
            return nil
        }
        
        return weightedSum / Double(totalCFU)
    }
    
    var graduationBase: Double {
        guard let average = weightedAverage else {
            return 0.0
        }
        
        let base = average / 30.0 * 110.0
        return min(base, 110)
    }
    
    var weightedAverageTrend : [GPADataPoint] {
        let completedCourses = courses
            .filter { course in
                course.status == .completed &&
                course.grade != nil &&
                course.date != nil
            }
            .sorted { first, second in
                first.date! < second.date!
            }
        
        var totalCFU = 0
        var weightedSum = 0.0
        
        var trend: [GPADataPoint] = []
        
        for course in completedCourses {
            guard let grade = course.grade,
                  let date = course.date else {
                continue
            }
            
            var value = Double(grade)
            
            if grade == 30 && course.honor {
                value = honorValue
            }
            
            totalCFU += course.cfu
            weightedSum += value * Double(course.cfu)
            
            let average = weightedSum / Double(totalCFU)
            
            trend.append(
                GPADataPoint(
                    date: date,
                    courseName: course.name,
                    courseGrade: course.grade,
                    average: average
                )
            )
        }
        
        return trend
    }
    
    var projectedGrade: Double {
        
        guard let finalExam else {
            return graduationBase
        }
        
        if finalExam.isCompleted {
            return min(graduationBase + Double(finalExam.points), 110)
        } else {
            return min(graduationBase + Double(finalExam.maxPoints), 110)
        }
    }
    
    private func findSemesterIndex(
        year: Int,
        semester: CourseSemester,
        trend: [SemesterCFUDataPoint]
    ) -> Int? {
        
        for index in 0..<trend.count {
            
            let datapoint = trend[index]
            
            if datapoint.year == year &&
                datapoint.semester == semester {
                
                return index
            }
        }
        
        return nil
    }
    
    private func academicPeriod(from date: Date) -> (year: Int, semester: CourseSemester) {
        
        let calendar = Calendar.current
        
        let calendarYear = calendar.component(.year, from: date)
        let month = calendar.component(.month, from: date)
        
        let academicYearStart: Int
        
        if month >= AcademicCalendar.firstSemesterStartMonth {
            academicYearStart = calendarYear
        } else {
            academicYearStart = calendarYear - 1
        }
        
        let studyYear = academicYearStart - enrollmentYear + 1
        
        let semester: CourseSemester
        
        if month >= AcademicCalendar.firstSemesterStartMonth || month < AcademicCalendar.secondSemesterStartMonth {
            semester = .first
        } else {
            semester = .second
        }
        
        return (studyYear, semester)
    }
    
    var semesterCFUTrend: [SemesterCFUDataPoint] {
        
        var trend: [SemesterCFUDataPoint] = []
        let currentPeriod = academicPeriod(from: Date())
        
        // creazione dei semestri
        for year in 1...currentAcademicYear {
            
            trend.append(
                SemesterCFUDataPoint(year: year, semester: .first, cfu: 0)
            )
            
            if year < currentAcademicYear || currentPeriod.semester == .second {
                trend.append(
                    SemesterCFUDataPoint(
                        year: year,
                        semester: .second,
                        cfu: 0
                    )
                )
            }
        }
        
        // esami
        for course in courses {
            
            if course.status == .completed {
                
                if let date = course.date {
                    
                    let period = academicPeriod(from: date)
                    
                    let foundIndex = findSemesterIndex(
                        year: period.year,
                        semester: period.semester,
                        trend: trend
                    )
                    
                    if let index = foundIndex {
                        trend[index].cfu += course.cfu
                    }
                }
            }
        }
        
        // tirocini
        for internship in internships {
            
            if internship.status == .completed {
                
                if let date = internship.endDate {
                    
                    let period = academicPeriod(from: date)
                    
                    let foundIndex = findSemesterIndex(
                        year: period.year,
                        semester: period.semester,
                        trend: trend
                    )
                    
                    if let index = foundIndex {
                        trend[index].cfu += internship.cfu
                    }
                }
            }
        }
        
        // prova finale
        if let finalExam = finalExam {
            
            if finalExam.isCompleted {
                
                if let date = finalExam.date {
                    
                    let period = academicPeriod(from: date)
                    
                    let foundIndex = findSemesterIndex(
                        year: period.year,
                        semester: period.semester,
                        trend: trend
                    )
                    
                    if let index = foundIndex {
                        trend[index].cfu += finalExam.cfu
                    }
                }
            }
        }
        
        return trend
    }
    
    var averageCFUPerSemester: Double {
        
        let trend = semesterCFUTrend
        
        var totalCFU = 0
        
        for point in trend {
            totalCFU += point.cfu
        }
        
        if trend.isEmpty {
            return 0
        }
        
        return Double(totalCFU) / Double(trend.count)
    }
}
