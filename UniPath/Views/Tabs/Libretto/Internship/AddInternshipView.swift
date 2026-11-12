//
//  AddInternshipView.swift
//  UniPath
//
//  Created by Manveer Singh on 10/10/2026.
//

import SwiftUI

struct AddInternshipView: View {
    
    @Environment(\.dismiss) private var dismiss
    
    @Binding var career: Career
    
    @State private var cfu = 1
    @State private var year = 1
    @State private var semester: CourseSemester = .first
    
    @State private var status: CourseStatus = .toDo
    
    @State private var organization = ""
    
    @State private var startDate = Date()
    @State private var endDate = Date()
    
    var body: some View {
        NavigationStack {
            
            Form {
                
                Section {
                    
                    Picker("CFU", selection: $cfu) {
                        ForEach(1...20, id: \.self) { value in
                            Text("\(value)")
                                .tag(value)
                        }
                    }
                    
                    Picker("Anno", selection: $year) {
                        ForEach(1...career.duration, id: \.self) { value in
                            Text("\(value)° anno")
                                .tag(value)
                        }
                    }
                    
                    Picker("Semestre", selection: $semester) {
                        ForEach(CourseSemester.allCases, id: \.self) { semester in
                            Text(semester.rawValue)
                                .tag(semester)
                        }
                    }
                }
                
                Section("Azienda") {
                    TextField(
                        "Es: Ferrari, UNIMORE, Bending Spoons...",
                        text: $organization
                    )
                }
                
                Section("Stato") {
                    
                    Picker(
                        "Stato",
                        selection: $status
                    ) {
                        ForEach(CourseStatus.allCases, id: \.self) { status in
                            Text(status.rawValue)
                                .tag(status)
                        }
                    }
                    
                    if status != .toDo {
                        
                        DatePicker(
                            "Data inizio",
                            selection: $startDate,
                            displayedComponents: .date
                        )
                        .onChange(of: startDate) { _, newValue in
                            if endDate < newValue {
                                endDate = newValue
                            }
                        }
                        
                        DatePicker(
                            "Data fine",
                            selection: $endDate,
                            in: startDate...,
                            displayedComponents: .date
                        )
                    }
                }
            }
            .navigationTitle("Aggiungi tirocinio")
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
                    Button("Aggiungi") {
                        addInternship()
                    }
                    .buttonStyle(.glassProminent)
                    .disabled(!canAdd)
                }
            }
        }
    }
    
    private var canAdd: Bool {
        !organization
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .isEmpty
    }
    
    private func addInternship() {
        
        let internship = Internship(
            cfu: cfu,
            organization: organization,
            year: year,
            semester: semester,
            status: status,
            startDate: status == .toDo ? nil : startDate,
            endDate: status == .toDo ? nil : endDate
        )
        
        career.internships.append(internship)
        
        CareerStorage.save(career)
        
        dismiss()
    }
}

#Preview {
    @Previewable @State var career = Career(
        fullName: "Mario Rossi",
        courses: [
            Course(
                name: "Analisi 1",
                cfu: 9,
                type: .graded,
                year: 1,
                semester: .first,
                status: .completed,
                date: Date.now,
                grade: 27
            )
        ]
    )
    
    AddInternshipView(career: $career)
}
