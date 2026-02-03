//
//  EditTaskView.swift
//  TodoApp
//

import SwiftUI

struct EditTaskView: View {
    let item: ToDoItem
    @ObservedObject var presenter: ToDoListPresenter
    let onDismiss: () -> Void
    
    @State private var title: String
    @State private var details: String
    @State private var isCompleted: Bool
    
    init(item: ToDoItem, presenter: ToDoListPresenter, onDismiss: @escaping () -> Void) {
        self.item = item
        self.presenter = presenter
        self.onDismiss = onDismiss
        _title = State(initialValue: item.title)
        _details = State(initialValue: item.details)
        _isCompleted = State(initialValue: item.isCompleted)
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    TextField("Заголовок", text: $title)
                        .font(.largeTitle.bold())
                        .multilineTextAlignment(.leading)
                    
                    Text(item.createdAt.formatted(date: .abbreviated, time: .omitted))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    TextEditor(text: $details)
                        .font(.body)
                        .frame(minHeight: 200)
                        .padding(12)
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .padding(20)
            }
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Назад") {
                        onDismiss()
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Сохранить") {
                        var updated = item
                        updated.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
                        updated.details = details
                        updated.isCompleted = isCompleted
                        presenter.didTapUpdate(item: updated)
                        onDismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
