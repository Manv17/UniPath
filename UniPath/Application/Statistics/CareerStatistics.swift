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
}
