//
//  GraduationBaseView.swift
//  UniPath
//
//  Created by Manveer Singh on 27/12/2026.
//

import SwiftUI

struct GraduationBaseView: View {
    
    let graduationBase: Double
    let finalExam: FinalExam?
    let projectedGrade: Double
    
    var body: some View {
        
        Group {
            if graduationBase == 0 {
                
                ContentUnavailableView(
                    "Base di laurea non disponibile",
                    systemImage: "graduationcap",
                    description: Text(
                        "Completa almeno un esame con voto per visualizzare la tua base di laurea."
                    )
                )
                
            }
            else {
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        
                        VStack(alignment: .leading, spacing: 8) {
                            
                            Text("BASE DI LAUREA ATTUALE")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundStyle(.secondary)
                            
                            HStack(alignment: .firstTextBaseline, spacing: 4) {
                                
                                Text(String(format: "%.2f", graduationBase))
                                    .font(.largeTitle)
                                    .fontWeight(.bold)
                                
                                Text("/ 110")
                                    .font(.title3)
                                    .foregroundStyle(.secondary)
                            }
                            
                            ProgressView(
                                value: max(0, graduationBase - 66),
                                total: 110 - 66
                            )
                            .progressViewStyle(.linear)
                            .tint(.indigo)
                            .scaleEffect(x: 1, y: 2)
                            .padding(.bottom, 12)
                            
                            Text("La base di laurea viene calcolata convertendo la media ponderata degli esami da trentesimi a centodecimi, senza considerare i punti della prova finale ed eventuali bonus.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.bottom, 12)
                        
                        if let finalExam {
                            
                            Section("Proiezione voto di laurea"){
                                LabeledContent("Base attuale") {
                                    Text(String(format: "%.2f", graduationBase))
                                        .bold()
                                }
                                
                                if finalExam.isCompleted {
                                    LabeledContent(
                                        "Punti ottenuti",
                                        value: "\(finalExam.points)"
                                    )
                                } else {
                                    LabeledContent("Punteggio massimo prova finale"){
                                        Text("+ \(finalExam.maxPoints)")
                                            .bold()
                                    }
                                }
                                
                                Divider()
                                
                                LabeledContent("Voto di laurea stimato") {
                                    Text(String(format: "%.2f", projectedGrade))
                                        .font(.title2)
                                        .bold()
                                        .foregroundStyle(.primary)
                                }
                                
                                Text("Proiezione calcolata senza eventuali bonus aggiuntivi.")
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color(.secondarySystemGroupedBackground))
                            )
                            
                        } else {
                            
                            VStack(spacing: 10) {
                                
                                Image(systemName: "graduationcap")
                                    .font(.largeTitle)
                                    .foregroundStyle(.secondary)
                                
                                Text("Prova finale non inserita")
                                    .font(.headline)
                                
                                Text("Aggiungi la prova finale dal libretto per ottenere una proiezione più completa del voto di laurea.")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(24)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color(.secondarySystemGroupedBackground))
                            )
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationTitle("Base di laurea")
        .toolbarTitleDisplayMode(.inline)
    }
}

#Preview("Senza prova finale") {
    GraduationBaseView(
        graduationBase: 66.35,
        finalExam: nil,
        projectedGrade: 66.35
    )
}

#Preview("Con prova finale") {
    GraduationBaseView(
        graduationBase: 102.35,
        finalExam: FinalExam(cfu: 3, maxPoints: 3),
        projectedGrade: 105.35
    )
}

#Preview("Carriera vuota") {
    GraduationBaseView(
        graduationBase: 0,
        finalExam: nil,
        projectedGrade: 0
    )
}
