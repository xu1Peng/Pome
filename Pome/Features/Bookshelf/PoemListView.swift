import SwiftUI

struct PoemListView: View {
    let title: String
    let mode: Mode

    @ObservedObject private var poemService = PoemService.shared
    @ObservedObject private var favoriteStore = FavoritePoemStore.shared

    enum Mode {
        case favorites
        case all
        case collection(PoemCollection)
    }

    private var poems: [Poem] {
        switch mode {
        case .favorites:
            return favoriteStore.favoritePoems(from: poemService.poems)
        case .all:
            return poemService.poems.sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
        case .collection(let collection):
            return collection.poems(from: poemService.poems).sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
        }
    }

    init(title: String, mode: Mode = .all) {
        self.title = title
        self.mode = mode
    }
    
    var body: some View {
        Group {
            if poems.isEmpty {
                VStack(spacing: AppTheme.spacing_md) {
                    Image(systemName: emptyIcon)
                        .font(.system(size: 40))
                        .foregroundColor(AppTheme.textSecondary)

                    Text(emptyTitle)
                        .font(.headline)
                        .foregroundColor(AppTheme.textPrimary)

                    Text(emptyMessage)
                        .font(.subheadline)
                        .foregroundColor(AppTheme.textSecondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(AppTheme.backgroundColor)
            } else {
                List(poems) { poem in
                    NavigationLink(destination: PoemDetailView(poem: poem)) {
                        VStack(alignment: .leading, spacing: AppTheme.spacing_xs) {
                            Text(poem.title)
                                .font(.headline)
                            Text("\(poem.dynasty) · \(poem.writer)")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        .padding(.vertical, AppTheme.spacing_xs)
                    }
                }
            }
        }
        .navigationTitle(title)
        .background(AppTheme.backgroundColor)
    }

    private var emptyIcon: String {
        if case .favorites = mode { return "heart" }
        if case .collection = mode { return "sparkles" }
        return "doc.text"
    }

    private var emptyTitle: String {
        if case .favorites = mode { return "还没有收藏诗词" }
        if case .collection = mode { return "这个专题暂时没有匹配的诗词" }
        return "暂无诗词数据"
    }

    private var emptyMessage: String {
        if case .favorites = mode { return "在诗词详情页点按收藏后会出现在这里" }
        if case .collection = mode { return "试试搜索诗词，或浏览其他专题" }
        return "请稍后再试"
    }
}
