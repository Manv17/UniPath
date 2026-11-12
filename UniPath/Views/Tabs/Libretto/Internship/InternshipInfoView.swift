//
//  InternshipInfoView.swift
//  UniPath
//
//  Created by Manveer Singh on 13/10/2026.
//

import SwiftUI

struct InternshipInfoView: View {
    
    let internship: Internship
    @Binding var career: Career
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var showingEditInternshipSheet = false
    @State private var showingDeleteConfirmation = false
    
    private var currentInternship: Internship {
        career.internships.first {
            $0.id == internship.id
        } ?? internship
    }
    
    private var formattedStartDate: String {
        guard let date = currentInternship.startDate else { return "" }
        return date.formatted(date: .numeric, time: .omitted)
    }
    
    private var formattedEndDate: String {
        guard let date = currentInternship.endDate else { return "" }
        return date.formatted(date: .numeric, time: .omitted)
    }
    
    var body: some View {
        NavigationStack{
            
            Form{
                Section("Tirocinio"){
                    VStack(alignment: .leading) {
                        Text("Azienda")
                            .font(.callout)
                            .fontWeight(.medium)
                            .foregroundStyle(.secondary)
                        
                        Text("\(currentInternship.organization)")
                    }
                    
                    VStack(alignment: .leading) {
                        Text("CFU")
                            .font(.callout)
                            .fontWeight(.medium)
                            .foregroundStyle(.secondary)
                        
                        Text("\(currentInternship.cfu)")
                    }
                    
                    VStack(alignment: .leading) {
                        Text("Anno e semestre")
                            .font(.callout)
                            .fontWeight(.medium)
                            .foregroundStyle(.secondary)
                        
                        Text("\(currentInternship.year)º anno - \(currentInternship.semester.rawValue)")
                    }
                }
                
                Section("Stato"){
                    VStack(alignment: .leading) {
                        Text("Stato")
                            .font(.callout)
                            .fontWeight(.medium)
                            .foregroundStyle(.secondary)
                        
                        Text("\(currentInternship.status.rawValue)")
                    }
                    
                    if currentInternship.status != .toDo {
                        VStack(alignment: .leading) {
                            
                            Text("Data inizio")
                                .font(.callout)
                                .fontWeight(.medium)
                                .foregroundStyle(.secondary)
                            
                            Text("\(formattedStartDate)")
                        }
                        
                        VStack(alignment: .leading) {
                            
                            Text("Data fine")
                                .font(.callout)
                                .fontWeight(.medium)
                                .foregroundStyle(.secondary)
                            
                            Text("\(formattedEndDate)")
                        }
                    }
                }
            }
        }
        .navigationTitle("Tirocinio")
        .navigationBarTitleDisplayMode(.large)
        
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    showingEditInternshipSheet = true
                } label: {
                    Label("Modifica", systemImage: "pencil")
                }
                
                Button(role: .destructive) {
                    showingDeleteConfirmation = true
                } label: {
                    Image(systemName: "trash")
                }
            }
        }
        
        .alert("Eliminare tirocinio \(currentInternship.organization)?", isPresented: $showingDeleteConfirmation) {
            Button("Annulla", role: .cancel) { }
            
            Button("Elimina", role: .destructive) {
                career.internships.removeAll { $0.id == currentInternship.id }
                
                CareerStorage.save(career)
                
                dismiss()
            }
        } message: {
            Text("Il tirocinio verrà eliminato dalla tua carriera.")
        }
        
        .sheet(isPresented: $showingEditInternshipSheet) {
            EditInternshipView(internship: currentInternship,career: $career)
        }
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
                date: Date(),
                grade: 27
            )
        ]
    )
    
    InternshipInfoView(internship: Internship(cfu: 3, organization: "Ferrari", year: 1, semester: .first), career: $career)
}
