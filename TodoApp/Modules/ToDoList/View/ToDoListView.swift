//
//  ToDoListView.swift
//  TodoApp
//

import SwiftUI

struct ToDoListView: View {
    
    @ObservedObject var presenter: ToDoListPresenter
    
    @State private var searchText = ""
    @State private var showAddSheet = false
    @State private var editingItem: ToDoItem? = nil
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                VStack(spacing: 0) {
                    // Поиск наверху
                    searchBar
                    
                    mainContent
                }
                .ignoresSafeArea(edges: .bottom)
                
                fixedFooter
            }
            .navigationTitle("Задачи")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button("По дате (новые сверху)") {
                            presenter.sortByDateDescending = true
                            presenter.applySort()
                        }
                        
                        Button("По дате (старые сверху)") {
                            presenter.sortByDateDescending = false
                            presenter.applySort()
                        }
                        
                        Button("По сроку выполнения") {
                            presenter.sortByDueDate()
                        }
                        
                        Divider()
                        
                        Toggle("Только невыполненные", isOn: $presenter.showOnlyIncomplete)
                            .onChange(of: presenter.showOnlyIncomplete) {
                                presenter.applySort()
                            }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.title2)
                            .foregroundStyle(.blue)
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                AddTaskView(presenter: presenter) {
                    showAddSheet = false
                }
            }
            .sheet(item: $editingItem) { item in
                EditTaskView(item: item, presenter: presenter) {
                    editingItem = nil
                }
            }
        }
        .onAppear {
            presenter.viewDidLoad()
        }
        .accentColor(.blue)
        .preferredColorScheme(.dark)
    }
    
    private var searchBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
                .padding(.leading, 12)
            
            TextField("Поиск", text: $searchText)
                .textFieldStyle(.plain)
                .onChange(of: searchText) {
                    presenter.didSearch(text: searchText)
                }
            
            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .padding(.trailing, 8)
            }
        }
        .padding(.vertical, 10)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }
    
    @ViewBuilder
    private var mainContent: some View {
        if presenter.isLoading {
            VStack {
                Spacer()
                ProgressView("Загрузка задач...")
                    .progressViewStyle(.circular)
                    .scaleEffect(1.3)
                    .tint(.white)
                Spacer()
            }
            .background(Color.black.ignoresSafeArea())
        } else if presenter.filteredItems.isEmpty {
            EmptyStateView {
                showAddSheet = true
            }
            .background(Color.black.ignoresSafeArea())
        } else {
            List {
                ForEach(presenter.filteredItems) { item in
                    TodoRow(item: item) {
                        presenter.didTapToggle(item: item)
                    }
                    .contextMenu {
                        Button {
                            presenter.didTapToggle(item: item)
                        } label: {
                            Label(item.isCompleted ? "Отменить" : "Выполнено", systemImage: "checkmark.circle")
                        }
                        
                        Button {
                            share(item: item)
                        } label: {
                            Label("Поделиться", systemImage: "square.and.arrow.up")
                        }
                        
                        Button(role: .destructive) {
                            presenter.didTapDelete(id: item.id)
                        } label: {
                            Label("Удалить", systemImage: "trash")
                        }
                    }
                    .onTapGesture {
                        editingItem = item
                    }
                    .swipeActions(edge: .leading) {
                        Button {
                            presenter.didTapToggle(item: item)
                        } label: {
                            Label(item.isCompleted ? "Отменить" : "Выполнено", systemImage: "checkmark.circle.fill")
                        }
                        .tint(.green)
                    }
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            presenter.didTapDelete(id: item.id)
                        } label: {
                            Label("Удалить", systemImage: "trash")
                        }
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
                    .listRowSeparatorTint(.gray.opacity(0.3))
                }
            }
            .listStyle(.plain)
            .animation(.spring(response: 0.35, dampingFraction: 0.8), value: presenter.filteredItems)
            .background(Color.black.ignoresSafeArea())
        }
    }
    
    private var fixedFooter: some View {
        HStack {
            Text("\(presenter.filteredItems.count) задач")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.white.opacity(0.9))
            
            Spacer()
            
            Button(action: { showAddSheet = true }) {
                Image(systemName: "square.and.pencil")
                    .font(.title2)
                    .foregroundStyle(.white)
            }
        }
        .padding(.horizontal, 20)
        .frame(height: 49)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial)
        .background(.black.opacity(0.6))
        .overlay(alignment: .top) {
            Rectangle()
                .frame(height: 0.5)
                .foregroundStyle(.white.opacity(0.15))
        }
    }
    
    private func share(item: ToDoItem) {
        let text = "\(item.title)\n\(item.details)\nСоздано: \(item.createdAt.formatted(date: .abbreviated, time: .omitted))"
        let activityVC = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
    }
}
