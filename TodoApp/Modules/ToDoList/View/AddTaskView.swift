//
//  AddTaskView.swift
//  TodoApp
//

import SwiftUI

struct AddTaskView: View {
    @ObservedObject var presenter: ToDoListPresenter
    let onDismiss: () -> Void
    
    @State private var title = ""
    @State private var details = ""
    @State private var dueDate: Date? = nil  // ← новое
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Заголовок", text: $title)
                        .font(.headline)
                    
                    TextEditor(text: $details)
                        .frame(minHeight: 100)
                }
                
                Section(header: Text("Срок выполнения")) {
                    DatePicker(
                        "Дата и время",
                        selection: Binding(
                            get: { dueDate ?? Date() },
                            set: { dueDate = $0 }
                        ),
                        displayedComponents: [.date, .hourAndMinute]
                    )
                    .datePickerStyle(.compact)
                    
                    if dueDate != nil {
                        Button("Удалить срок") {
                            dueDate = nil
                        }
                        .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Новая задача")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") {
                        if !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            presenter.didTapAdd(title: title, details: details, dueDate: dueDate)
                            onDismiss()
                        }
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена", role: .cancel) { onDismiss() }
                }
            }
        }
    }
}

#Preview {
    AddTaskView(presenter: ToDoListPresenter(), onDismiss: {})
}
