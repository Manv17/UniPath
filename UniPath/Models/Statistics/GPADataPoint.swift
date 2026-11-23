//
//  GPADataPoint.swift
//  UniPath
//
//  Created by Manveer Singh on 17/11/2026.
//

import Foundation

struct GPADataPoint: Identifiable {
    let id = UUID()

    let date: Date
    let courseName: String
    let courseGrade: Int?
    let average: Double
}
