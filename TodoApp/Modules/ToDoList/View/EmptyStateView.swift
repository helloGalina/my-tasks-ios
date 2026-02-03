//
//  EmptyStateView.swift
//  TodoApp
//

import SwiftUI

struct EmptyStateView: View {
    let onAddTap: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "checklist")
                .font(.system(size: 70, weight: .light))
                .foregroundStyle(.gray)
                .symbolRenderingMode(.hierarchical)
            
            Text("Нет задач")
                .font(.title2.bold())
            
            Text("Добавьте первую задачу, чтобы начать")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            
            Button("Добавить задачу") {
                onAddTap()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .tint(.blue)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
    }
}

#Preview {
    EmptyStateView(onAddTap: {})
}
