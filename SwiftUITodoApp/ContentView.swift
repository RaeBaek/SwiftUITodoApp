//
//  ContentView.swift
//  SwiftUITodoApp
//
//  Created by 백래훈 on 8/18/25.
//

import SwiftUI

struct Todo: Identifiable, Equatable {
    let id = UUID()
    var title: String
    var isDone: Bool = false
}

struct ContentView: View {
    @State private var todos: [Todo] = [
        .init(title: "SwiftUI 프로젝트 생성"),
        .init(title: "첫 Todo 추가해보기")
    ]
    @State private var input: String = ""

    var body: some View {
        NavigationView {
            VStack(spacing: 12) {
                // 입력 영역
                HStack {
                    TextField("할일을 입력하세요.", text: $input)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .font(.system(size: 15))

                    Button(action: addTodo) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                    .disabled(input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                .padding(.horizontal)

                // 리스트
                List {
                    ForEach(todos) { todo in
                        HStack {
                            Button {
                                toggle(todo)
                            } label: {
                                Image(systemName: todo.isDone ? "checkmark.circle.fill" : "circle")
                                    .imageScale(.large)
                            }
                            .buttonStyle(.plain)

                            Text(todo.title)
                                .strikethrough(todo.isDone, color: .gray)
                                .foregroundStyle(todo.isDone ? .gray : .primary)

                            Spacer()
                        }
                        .contentShape(Rectangle()) // 셀 전체 탭 영역
                        .onTapGesture { toggle(todo) }
                    }
                    .onDelete(perform: delete)
                    .animation(.default, value: todos)
                }
            }
            .navigationTitle("Todo")
            .toolbar {
                EditButton()
            }
        }
    }

    private func addTodo() {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        todos.insert(.init(title: trimmed), at: 0)
        input = ""
    }

    private func delete(at offsets: IndexSet) {
        todos.remove(atOffsets: offsets)
    }

    private func toggle(_ todo: Todo) {
        guard let idx = todos.firstIndex(of: todo) else { return }
        todos[idx].isDone.toggle()
    }
}

#Preview {
    ContentView()
}
