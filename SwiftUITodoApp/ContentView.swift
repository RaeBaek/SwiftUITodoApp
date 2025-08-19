//
//  ContentView.swift
//  SwiftUITodoApp
//
//  Created by 백래훈 on 8/18/25.
//

import SwiftUI

// MARK: - Model
struct Todo: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var isDone: Bool
    let createdAt: Date
    var completedAt: Date?

    init(id: UUID = UUID(), title: String, isDone: Bool = false, createdAt: Date = Date(), completedAt: Date? = nil) {
        self.id = id
        self.title = title
        self.isDone = isDone
        self.createdAt = createdAt
        self.completedAt = completedAt
    }
}

// MARK: - Filter
enum TodoFilter: String, CaseIterable, Identifiable {
    case all = "전체"
    case active = "미완료"
    case completed = "완료"

    var id: String { rawValue }
}

// MARK: - Persistence
private enum TodoStore {
    static let key = "todos.v1"

    static func load() -> [Todo] {
        guard let data = UserDefaults.standard.data(forKey: key) else { return [] }
        return (try? JSONDecoder().decode([Todo].self, from: data)) ?? []
    }

    static func save(_ todos: [Todo]) {
        if let data = try? JSONEncoder().encode(todos) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}

struct ContentView: View {
    @State private var todos: [Todo] = []
    @State private var input: String = ""
    @State private var filter: TodoFilter = .all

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
                    .disabled(inputTrimmed.isEmpty)
                }
                .padding(.horizontal)

                // 필터 토글 (Segmented)
                Picker("필터", selection: $filter) {
                    ForEach(TodoFilter.allCases) { f in
                        Text(f.rawValue).tag(f)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                // 리스트
                List {
                    ForEach(filteredAndSortedTodos) { todo in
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
            .toolbar { EditButton() }
        }
        .onAppear {
            todos = TodoStore.load()
        }
        .onChange(of: todos) { _, newValue in
            TodoStore.save(newValue)
        }
    }

    // MARK: - Derived
    private var inputTrimmed: String {
        input.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// 완료 항목은 항상 아래로, 미완료 상단 정렬
    /// - 미완료끼리는 최신 생성 순
    /// - 완료끼리는 최신 완료 순
    private var filteredAndSortedTodos: [Todo] {
        todos
            .filter {
                switch filter {
                case .all: return true
                case .active: return !$0.isDone
                case .completed: return $0.isDone
                }
            }
            .sorted { lhs, rhs in
                // 1) 완료 여부: 미완료(false) 먼저
                if lhs.isDone != rhs.isDone { return lhs.isDone == false }

                // 2) 같은 그룹 내 정렬
                if lhs.isDone {
                    // 완료: 최근에 완료한 것이 위
                    let l = lhs.completedAt ?? lhs.createdAt
                    let r = rhs.completedAt ?? rhs.createdAt
                    return l > r
                } else {
                    // 미완료: 최근에 만든 것이 위
                    return lhs.createdAt > rhs.createdAt
                }
            }
    }

    private func addTodo() {
        guard !inputTrimmed.isEmpty else { return }
        todos.insert(.init(title: inputTrimmed), at: 0)
        input = ""
    }

    private func delete(at offsets: IndexSet) {
        todos.remove(atOffsets: offsets)
    }

    private func toggle(_ todo: Todo) {
        guard let idx = todos.firstIndex(of: todo) else { return }
        todos[idx].isDone.toggle()
        todos[idx].completedAt = todos[idx].isDone ? Date() : nil
        // 정렬은 `filteredAndSortedTodos`에서 계산되므로 상태만 갱신하면 됨
    }
}

#Preview {
    ContentView()
}
