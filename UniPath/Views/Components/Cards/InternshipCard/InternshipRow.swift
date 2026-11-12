//
//  InternshipRow.swift
//  UniPath
//
//  Created by Manveer Singh on 13/10/2026.
//

import SwiftUI

struct InternshipRow: View {
    
    let internship: Internship
    @Binding var career: Career
    
    private var formattedStartDate: String {
        guard let date = internship.startDate else { return "" }
        return date.formatted(date: .numeric, time: .omitted)
    }
    
    private var formattedEndDate: String {
        guard let date = internship.endDate else { return "" }
        return date.formatted(date: .numeric, time: .omitted)
    }
    
    @State private var showingEditInternshipSheet = false
    @State private var showingDeleteConfirmation = false
    
    var body: some View {
        
        HStack(spacing: 12){
            
            VStack(alignment: .leading, spacing: 8) {
                
                Text("Tirocinio \(internship.organization)")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                HStack {
                    Text("\(internship.cfu) CFU")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    Text("•")
                        .foregroundStyle(.tertiary)
                    
                    Text(internship.status.rawValue)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
            
            if internship.status != .toDo {
                VStack{
                    Text("\(formattedStartDate)")
                    
                    Text("\(formattedEndDate)")
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        
        .contextMenu {
            Button("Modifica", systemImage: "pencil") {
                showingEditInternshipSheet = true
            }
            
            Button("Elimina", systemImage: "trash", role: .destructive) {
                showingDeleteConfirmation = true
            }
        }
        
        .sheet(isPresented: $showingEditInternshipSheet) {
            EditInternshipView(internship: internship,career: $career)
        }
        
        .alert("Eliminare il tirocinio?", isPresented: $showingDeleteConfirmation) {
            Button("Annulla", role: .cancel) { }
            
            Button("Elimina", role: .destructive) {
                career.internships.removeAll {
                    $0.id == internship.id
                }
                
                CareerStorage.save(career)
            }
            
        } message: {
            Text("Il tirocinio verrà eliminato dalla tua carriera.")
        }
    }
}

//#Preview {
//    InternshipRow()
//}
