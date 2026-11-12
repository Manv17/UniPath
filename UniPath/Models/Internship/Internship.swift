//
//  Internship.swift
//  UniPath
//
//  Created by Manveer Singh on 10/10/2026.
//

import Foundation

struct Internship: Identifiable, Codable, Hashable {
    
    let id: UUID
    
    var name: String
    var cfu: Int
    var organization: String
    
    var year: Int
    var semester: CourseSemester
    
    var status: CourseStatus
    
    var startDate: Date?
    var endDate: Date?
    
    init(
        id: UUID = UUID(),
        name: String = "Tirocinio",
        cfu: Int,
        organization: String = "",
        year: Int,
        semester: CourseSemester,
        status: CourseStatus = .toDo,
        startDate: Date? = nil,
        endDate: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.cfu = cfu
        self.organization = organization
        self.year = year
        self.semester = semester
        self.status = status
        self.startDate = startDate
        self.endDate = endDate
    }
}
