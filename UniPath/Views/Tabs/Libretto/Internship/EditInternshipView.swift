//
//  EditInternshipView.swift
//  UniPath
//
//  Created by Manveer Singh on 24/10/2026.
//

import SwiftUI

struct EditInternshipView: View {
    
    let internship: Internship
    @Binding var career: Career
    
    @State private var editedCFU: Int
    @State private var editedOrganization: String
    @State private var editedYear: Int
    @State private var editedSemester: CourseSemester
    @State private var editedStatus : CourseStatus
    @State private var editedStartDate: Date
    @State private var editedEndDate: Date
    
    @Environment(\.dismiss) private var dismiss
    
    init(internship: Internship, career: Binding<Career>) {
        self.internship = internship
        self._career = career
        
        _editedCFU = State(initialValue: internship.cfu)
        _editedOrganization = State(initialValue: internship.organization)
        _editedYear = State(initialValue: internship.year)
        _editedSemester = State(initialValue: internship.semester)
        _editedStatus = State(initialValue: internship.status)
        _editedStartDate = State(
            initialValue: internship.startDate ?? Date()
        )
        _editedEndDate = State(
            initialValue: internship.endDate ?? Date()
        )
    }
    
    var body: some View {
        
        NavigationStack {
            
            Form {
                
                Section {
                    Picker("CFU", selection: $editedCFU) {
                        ForEach(3...15, id: \.self) { cfu in
                            Text("\(cfu)")
                                .tag(cfu)
                        }
                    }
                    
                    Picker("Anno", selection: $editedYear) {
                        ForEach(1...career.duration, id: \.self) { year in
                            Text("\(year)")
                                .tag(year)
                        }
                    }
                    
                    Picker("Semestre", selection: $editedSemester) {
                        ForEach(CourseSemester.allCases, id: \.self) { semester in
                            Text(semester.rawValue)
                                .tag(semester)
                        }
                    }
                }
                
                Section("Azienda") {
                    TextField(
                        "Nome azienda",
                        text: $editedOrganization
                    )
                }
                
                Section("Stato") {
                    
                    Picker("Stato", selection: $editedStatus) {
                        ForEach(CourseStatus.allCases, id: \.self) { status in
                            Text(status.rawValue)
                                .tag(status)
                        }
                    }
                    
                    if editedStatus != .toDo {
                        
                        DatePicker(
                            "Data inizio",
                            selection: $editedStartDate,
                            displayedComponents: .date
                        )
                        .onChange(of: editedStartDate) { _, newValue in
                            if editedEndDate < newValue {
                                editedEndDate = newValue
                            }
                        }
                        
                        DatePicker(
                            "Data fine",
                            selection: $editedEndDate,
                            in: editedStartDate...,
                            displayedComponents: .date
                        )
                    }
                }
            }
            .navigationTitle("Tirocinio \(internship.organization)")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                
                ToolbarItem(
                    placement: .cancellationAction
                ) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                    }
                }
                
                ToolbarItem(
                    placement: .confirmationAction
                ) {
                    Button("Salva") {
                        saveChanges()
                    }
                    .buttonStyle(.glassProminent)
                    .disabled(
                        editedOrganization
                            .trimmingCharacters(
                                in: .whitespacesAndNewlines
                            )
                            .isEmpty
                    )
                }
            }
        }
    }
    
    private func saveChanges(){
        guard let index = career.internships.firstIndex(
            where: { $0.id == internship.id }
        ) else {
            return
        }
        
        var updatedInternship = internship
        
        updatedInternship.cfu = editedCFU
        updatedInternship.organization = editedOrganization
            .trimmingCharacters(in: .whitespacesAndNewlines)
        updatedInternship.year = editedYear
        updatedInternship.semester = editedSemester
        
        updatedInternship.status = editedStatus
        if editedStatus == .toDo {
            updatedInternship.startDate = nil
            updatedInternship.endDate = nil
        } else {
            updatedInternship.startDate = editedStartDate
            updatedInternship.endDate = editedEndDate
        }
        
        career.internships[index] = updatedInternship
        
        CareerStorage.save(career)
        
        dismiss()
    }
}

//#Preview {
//    @Previewable @State var career = Career(
//        fullName: "Mario Rossi",
//        courses: [
//            Course(
//                name: "Analisi 1",
//                cfu: 9,
//                type: .graded,
//                year: 1,
//                semester: .first,
//                status: .completed,
//                date: Date.now,
//                grade: 27
//            )
//        ]
//    )
//
//    EditInternshipView(internship: Internship(cfu: 3, organization: "Ferrari", year: 1, semester: .first),career: $career)
//}
