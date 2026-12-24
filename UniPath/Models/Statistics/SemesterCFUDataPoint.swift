//
//  SemesterCFUDataPoint.swift
//  UniPath
//
//  Created by Manveer Singh on 26/11/2026.
//

import Foundation

struct SemesterCFUDataPoint: Identifiable {
    let id = UUID()
    
    let year: Int
    let semester: CourseSemester
    var cfu: Int
    
    var shortSemester: String {
        if semester == .first {
            return "1ºS"
        } else {
            return "2ºS"
        }
    }
    
    var label: String{
            "\(year)º anno \(shortSemester)"
    }
}
