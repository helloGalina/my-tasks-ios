//
//  TodoRow.swift
//  TodoApp
//

import SwiftUI

struct TodoRow: View {
    let item: ToDoItem
    let toggleAction: () -> Void
    
    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            Button(action: toggleAction) {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(item.isCompleted ? .orange : .gray)
                    .symbolRenderingMode(.hierarchical)
            }
            .buttonStyle(.plain)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.system(size: 16, weight: .medium))
                    .strikethrough(item.isCompleted)
                    .lineLimit(1)
                
                if !item.details.isEmpty {
                    Text(item.details)
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                
                Text(item.createdAt.formatted(date: .abbreviated, time: .omitted))
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary.opacity(0.5))
            }
        }
        .padding(.vertical, 12)
    }
}
