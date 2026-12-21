import AVFoundation
import SwiftUI
import UIKit

private enum ReaderPreferences {
    static var fontSize: CGFloat { CGFloat(UserDefaults.standard.double(forKey: "pome.reader.fontSize") == 0 ? 23 : UserDefaults.standard.double(forKey: "pome.reader.fontSize")) }
    static var usesSerif: Bool { UserDefaults.standard.object(forKey: "pome.reader.serif") as? Bool ?? true }
}

struct PoemDetailView: View {
    let poem: Poem

    @StateObject private var speechController = PoemSpeechController()
    @ObservedObject private var favoriteStore = FavoritePoemStore.shared
    @State private var selectedSectionID = "注释"
    @State private var showCopiedToast = false
    @State private var navigationController: UINavigationController?

    private var isFavorite: Bool {
        favoriteStore.isFavorite(poem)
    }

    private var poemLines: [String] {
        poem.content
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map(String.init)
    }

    private var copyText: String {
        "\(poem.title)\n[\(poem.dynasty)] \(poem.writer)\n\n\(poem.content)"
    }

    private var availableSections: [PoemDetailSectionData] {
        [
            PoemDetailSectionData(
                title: "注释",
                icon: "text.book.closed",
                content: poem.remark
            ),
            PoemDetailSectionData(
                title: "译文",
                icon: "character.book.closed",
                content: poem.translation
            ),
            PoemDetailSectionData(
                title: "赏析",
                icon: "sparkles",
                content: poem.shangxi
            ),
            PoemDetailSectionData(title: "作者", icon: "person.text.rectangle", content: authorBiography(for: poem.writer))
        ]
        .filter { !$0.content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    private var selectedSection: PoemDetailSectionData? {
        availableSections.first(where: { $0.id == selectedSectionID }) ?? availableSections.first
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            AppTheme.backgroundColor.ignoresSafeArea()

            ScrollView {
                VStack(spacing: AppTheme.spacing_xxl) {
                    coverHeader
                    poemReader
                    sectionTabs
                }
                .padding(.horizontal, AppTheme.spacing_lg)
                .padding(.top, AppTheme.spacing_lg)
                .padding(.bottom, 112)
            }

            actionBar

            if showCopiedToast {
                copiedToast
                    .padding(.bottom, 92)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
        .navigationTitle(poem.title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            selectedSectionID = selectedSection?.id ?? selectedSectionID
        }
        .onDisappear {
            speechController.stop()
        }
        .background(
            NavigationControllerReader { navigationController in
                self.navigationController = navigationController
            }
        )
    }

    private var coverHeader: some View {
        VStack(spacing: AppTheme.spacing_md) {
            Text(poem.title)
                .font(.system(size: 34, weight: .semibold, design: .serif))
                .foregroundColor(AppTheme.textPrimary)
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .minimumScaleFactor(0.72)
                .frame(maxWidth: .infinity)

            HStack(spacing: AppTheme.spacing_sm) {
                Text(poem.dynasty)
                    .font(.footnote.weight(.medium))
                    .foregroundColor(AppTheme.primaryColor)
                    .padding(.horizontal, AppTheme.spacing_md)
                    .padding(.vertical, 6)
                    .background(AppTheme.primaryColor.opacity(0.1))
                    .clipShape(Capsule())

                Text(poem.writer)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppTheme.textSecondary)
            }

            if let tags = poem.tags, !tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: AppTheme.spacing_sm) {
                        ForEach(tags.prefix(4), id: \.self) { tag in
                            Text(tag)
                                .font(.caption.weight(.medium))
                                .foregroundColor(AppTheme.textSecondary)
                                .padding(.horizontal, AppTheme.spacing_sm)
                                .padding(.vertical, 5)
                                .background(Color.white.opacity(0.75))
                                .overlay(
                                    Capsule()
                                        .stroke(AppTheme.dividerColor, lineWidth: 1)
                                )
                                .clipShape(Capsule())
                        }
                    }
                    .padding(.horizontal, 1)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    private var poemReader: some View {
        VStack(spacing: 26) {
            HStack(spacing: AppTheme.spacing_md) {
                Rectangle()
                    .fill(AppTheme.primaryColor.opacity(0.28))
                    .frame(width: 34, height: 1)

                Text("正文")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(AppTheme.textSecondary)

                Rectangle()
                    .fill(AppTheme.primaryColor.opacity(0.28))
                    .frame(width: 34, height: 1)
            }

            VStack(spacing: 18) {
                ForEach(poemLines.indices, id: \.self) { index in
                    Text(poemLines[index])
                        .font(.system(size: ReaderPreferences.fontSize, weight: .regular, design: ReaderPreferences.usesSerif ? .serif : .default))
                        .foregroundColor(AppTheme.textPrimary)
                        .lineSpacing(10)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, AppTheme.spacing_xxl)
        .padding(.vertical, 34)
        .frame(maxWidth: .infinity, minHeight: 280)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadius_lg, style: .continuous)
                .fill(Color(red: 1.0, green: 0.99, blue: 0.96))
        )
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(AppTheme.primaryColor.opacity(0.18))
                .frame(width: 3)
                .padding(.vertical, AppTheme.spacing_xxl)
                .padding(.leading, AppTheme.spacing_md)
        }
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadius_lg, style: .continuous)
                .stroke(Color(red: 0.93, green: 0.90, blue: 0.84), lineWidth: 1)
        )
        .shadow(color: AppTheme.shadowColor.opacity(0.55), radius: 9, x: 0, y: 3)
    }

    private var sectionTabs: some View {
        VStack(alignment: .leading, spacing: AppTheme.spacing_md) {
            Button(action: showTranslation) {
                HStack(spacing: AppTheme.spacing_sm) {
                    Image(systemName: "character.book.closed")
                    Text("译文")
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                }
                .font(.subheadline.weight(.semibold))
                .foregroundColor(AppTheme.primaryColor)
                .padding(AppTheme.spacing_lg)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius_lg, style: .continuous))
                .shadow(color: AppTheme.shadowColor.opacity(0.45), radius: 6, x: 0, y: 2)
            }
            .buttonStyle(PlainButtonStyle())

            Button(action: showAuthorBiography) {
                HStack(spacing: AppTheme.spacing_sm) {
                    Image(systemName: "person.text.rectangle")
                    Text("作者生平")
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                }
                .font(.subheadline.weight(.semibold))
                .foregroundColor(AppTheme.primaryColor)
                .padding(AppTheme.spacing_lg)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius_lg, style: .continuous))
                .shadow(color: AppTheme.shadowColor.opacity(0.45), radius: 6, x: 0, y: 2)
            }
            .buttonStyle(PlainButtonStyle())

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppTheme.spacing_sm) {
                    ForEach(availableSections) { section in
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.18)) {
                                selectedSectionID = section.id
                            }
                        }) {
                            HStack(spacing: 6) {
                                Image(systemName: section.icon)
                                    .font(.system(size: 13, weight: .semibold))
                                Text(section.title)
                                    .font(.subheadline.weight(.semibold))
                            }
                            .foregroundColor(isSelected(section) ? .white : AppTheme.textSecondary)
                            .padding(.horizontal, AppTheme.spacing_md)
                            .padding(.vertical, 9)
                            .background(isSelected(section) ? AppTheme.primaryColor : Color.white)
                            .clipShape(Capsule())
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, 1)
            }

            if let selectedSection {
                VStack(alignment: .leading, spacing: AppTheme.spacing_md) {
                    HStack(spacing: AppTheme.spacing_sm) {
                        Image(systemName: selectedSection.icon)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(AppTheme.primaryColor)

                        Text(selectedSection.title)
                            .font(.headline)
                            .foregroundColor(AppTheme.textPrimary)
                    }

                    Text(selectedSection.content)
                        .font(.body)
                        .foregroundColor(AppTheme.textPrimary)
                        .lineSpacing(8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(AppTheme.spacing_lg)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius_lg, style: .continuous))
                .shadow(color: AppTheme.shadowColor.opacity(0.55), radius: 8, x: 0, y: 3)
                .transition(.opacity)
            }
        }
    }

    private var actionBar: some View {
        HStack(spacing: AppTheme.spacing_sm) {
            DetailActionButton(
                title: speechController.isSpeaking ? "停止" : "朗读",
                icon: speechController.isSpeaking ? "stop.fill" : "speaker.wave.2.fill",
                isActive: speechController.isSpeaking,
                action: toggleSpeech
            )

            DetailActionButton(
                title: isFavorite ? "已收藏" : "收藏",
                icon: isFavorite ? "heart.fill" : "heart",
                isActive: isFavorite,
                action: toggleFavorite
            )

            DetailActionButton(
                title: "复制",
                icon: "doc.on.doc",
                isActive: false,
                action: copyPoem
            )
        }
        .padding(.horizontal, AppTheme.spacing_md)
        .padding(.vertical, AppTheme.spacing_sm)
        .background(.ultraThinMaterial)
        .clipShape(Capsule())
        .shadow(color: Color.black.opacity(0.14), radius: 14, x: 0, y: 6)
        .padding(.horizontal, AppTheme.spacing_lg)
        .padding(.bottom, AppTheme.spacing_lg)
    }

    private var copiedToast: some View {
        Text("已复制")
            .font(.subheadline.weight(.semibold))
            .foregroundColor(.white)
            .padding(.horizontal, AppTheme.spacing_lg)
            .padding(.vertical, AppTheme.spacing_sm)
            .background(Color.black.opacity(0.72))
            .clipShape(Capsule())
    }

    private func isSelected(_ section: PoemDetailSectionData) -> Bool {
        section.id == (selectedSection?.id ?? selectedSectionID)
    }

    private func toggleSpeech() {
        if speechController.isSpeaking {
            speechController.stop()
        } else {
            speechController.speak(copyText)
        }
    }

    private func toggleFavorite() {
        favoriteStore.toggle(poem)
    }

    private func copyPoem() {
        UIPasteboard.general.string = copyText

        withAnimation(.easeInOut(duration: 0.18)) {
            showCopiedToast = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
            withAnimation(.easeInOut(duration: 0.18)) {
                showCopiedToast = false
            }
        }
    }

    private func showTranslation() {
        let hostingController = UIHostingController(rootView: PoemTranslationView(poem: poem))
        hostingController.title = "译文"
        hostingController.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(hostingController, animated: true)
    }

    private func showAuthorBiography() {
        let hostingController = UIHostingController(rootView: AuthorBiographyView(writer: poem.writer, dynasty: poem.dynasty))
        hostingController.title = "作者生平"
        hostingController.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(hostingController, animated: true)
    }

    private func authorBiography(for writer: String) -> String? {
        AuthorBiographyView.biographies[writer]
    }
}

private struct PoemTranslationView: View {
    let poem: Poem

    private var translation: String {
        poem.translation?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.spacing_lg) {
                VStack(alignment: .leading, spacing: AppTheme.spacing_sm) {
                    Text(poem.title)
                        .font(.system(size: 30, weight: .semibold, design: .serif))
                        .foregroundColor(AppTheme.textPrimary)
                    Text("\(poem.dynasty) · \(poem.writer)")
                        .font(.subheadline)
                        .foregroundColor(AppTheme.textSecondary)
                }

                if translation.isEmpty {
                    VStack(spacing: AppTheme.spacing_md) {
                        Image(systemName: "character.book.closed")
                            .font(.system(size: 34))
                            .foregroundColor(AppTheme.primaryColor)
                        Text("还没有译文")
                            .font(.headline)
                            .foregroundColor(AppTheme.textPrimary)
                        Text("这首诗词的译文暂未收录。")
                            .font(.subheadline)
                            .foregroundColor(AppTheme.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 44)
                    .background(AppTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius_lg, style: .continuous))
                } else {
                    Text(translation)
                        .font(.system(size: 18))
                        .foregroundColor(AppTheme.textPrimary)
                        .lineSpacing(9)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(AppTheme.spacing_lg)
                        .background(AppTheme.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius_lg, style: .continuous))
                }
            }
            .padding(AppTheme.spacing_lg)
        }
        .background(AppTheme.backgroundColor.ignoresSafeArea())
        .navigationTitle("译文")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct AuthorBiographyView: View {
    let writer: String
    let dynasty: String

    static let biographies: [String: String] = [
        "李白": "李白（701—762），字太白，号青莲居士，唐代浪漫主义诗人。其诗想象奇特、气势奔放，善以夸张和瑰丽意象表达情感，后世誉为“诗仙”。代表作有《蜀道难》《将进酒》《静夜思》等。",
        "杜甫": "杜甫（712—770），字子美，自号少陵野老，唐代现实主义诗人。其作品广泛记录时代动荡与民生疾苦，格律严谨、感情深沉，后世尊为“诗圣”。代表作有“三吏”“三别”及《登高》《春望》等。",
        "王维": "王维（约701—761），字摩诘，唐代诗人、画家。其山水田园诗善于营造清幽空灵的意境，常被概括为“诗中有画，画中有诗”。代表作有《山居秋暝》《使至塞上》《九月九日忆山东兄弟》等。",
        "白居易": "白居易（772—846），字乐天，号香山居士，唐代现实主义诗人。他主张诗歌关注现实、语言通俗易懂，作品题材广泛。代表作有《长恨歌》《琵琶行》《赋得古原草送别》等。",
        "孟浩然": "孟浩然（689—740），唐代山水田园诗人，与王维并称“王孟”。其诗多写山林隐逸与行旅感受，语言自然清淡、意境悠远。代表作有《春晓》《过故人庄》等。",
        "王之涣": "王之涣（688—742），唐代诗人。现存诗作不多，边塞与登临题材尤为著名，风格开阔明朗。代表作有《登鹳雀楼》《凉州词》等。",
        "柳宗元": "柳宗元（773—819），字子厚，唐代文学家、思想家，唐宋八大家之一。他的山水游记观察细致、笔意清峻，也以寓言和政论文见长。代表作有《江雪》《小石潭记》等。",
        "骆宾王": "骆宾王（约619—约687），字观光，唐代诗人，与王勃、杨炯、卢照邻并称“初唐四杰”。其诗文题材广泛，语言清俊有力，代表作有《咏鹅》《在狱咏蝉》等。",
        "李绅": "李绅（约772—846），字公垂，唐代诗人。其《悯农》诗以简练明白的语言描写农事辛劳、劝人珍惜粮食，流传广泛。",
        "苏轼": "苏轼（1037—1101），字子瞻，号东坡居士，北宋文学家、书画家。其诗、词、文皆有重要成就，词风兼具豪放与婉约，作品常见旷达胸襟和深刻思考。代表作有《念奴娇·赤壁怀古》《水调歌头》等。",
        "辛弃疾": "辛弃疾（1140—1207），字幼安，号稼轩，南宋词人。其词题材广阔，常抒写报国理想与时代感慨，风格豪迈沉郁，是豪放词的重要代表。代表作有《永遇乐·京口北固亭怀古》《青玉案·元夕》等。",
        "陶渊明": "陶渊明（约365—427），又名潜，字元亮，东晋诗人。他不慕仕途、亲近田园，诗歌质朴自然，对后世田园诗影响深远。代表作有《归园田居》《饮酒》等。",
        "屈原": "屈原（约前340—前278），战国时期楚国诗人、政治家，是中国文学史上有文献记载的重要诗人之一。《离骚》以丰富想象和香草美人意象表达理想与忧思，屈原作品构成《楚辞》的重要篇章。",
        "王昌龄": "王昌龄（约698—756），字少伯，唐代诗人。其七言绝句尤为出色，边塞诗气势雄浑，送别与闺怨题材也写得含蓄深婉。代表作有《出塞》《从军行》《芙蓉楼送辛渐》等。"
    ]

    private var biography: String? { Self.biographies[writer] }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.spacing_lg) {
                VStack(alignment: .leading, spacing: AppTheme.spacing_sm) {
                    Text(writer)
                        .font(.system(size: 32, weight: .semibold, design: .serif))
                        .foregroundColor(AppTheme.textPrimary)
                    Text("\(dynasty) · 作者生平")
                        .font(.subheadline)
                        .foregroundColor(AppTheme.textSecondary)
                }

                if let biography {
                    Text(biography)
                        .font(.system(size: 18))
                        .foregroundColor(AppTheme.textPrimary)
                        .lineSpacing(9)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(AppTheme.spacing_lg)
                        .background(AppTheme.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius_lg, style: .continuous))
                } else {
                    VStack(spacing: AppTheme.spacing_md) {
                        Image(systemName: "person.text.rectangle")
                            .font(.system(size: 34))
                            .foregroundColor(AppTheme.primaryColor)
                        Text("还没有作者生平资料")
                            .font(.headline)
                            .foregroundColor(AppTheme.textPrimary)
                        Text("这位作者的详细介绍暂未收录。")
                            .font(.subheadline)
                            .foregroundColor(AppTheme.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 44)
                    .background(AppTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius_lg, style: .continuous))
                }
            }
            .padding(AppTheme.spacing_lg)
        }
        .background(AppTheme.backgroundColor.ignoresSafeArea())
        .navigationTitle("作者生平")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct PoemDetailSectionData: Identifiable {
    var id: String { title }
    let title: String
    let icon: String
    let content: String

    init(title: String, icon: String, content: String?) {
        self.title = title
        self.icon = icon
        self.content = content ?? ""
    }
}

private struct DetailActionButton: View {
    let title: String
    let icon: String
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundColor(isActive ? .white : AppTheme.textPrimary)
            .frame(maxWidth: .infinity, minHeight: 42)
            .padding(.horizontal, AppTheme.spacing_sm)
            .background(isActive ? AppTheme.primaryColor : Color.white.opacity(0.92))
            .clipShape(Capsule())
        }
        .buttonStyle(PlainButtonStyle())
    }
}

private final class PoemSpeechController: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    @Published var isSpeaking = false

    private let synthesizer = AVSpeechSynthesizer()

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func speak(_ text: String) {
        stop()

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "zh-CN")
        utterance.rate = 0.45
        utterance.pitchMultiplier = 0.95

        isSpeaking = true
        synthesizer.speak(utterance)
    }

    func stop() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        isSpeaking = false
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            self.isSpeaking = false
        }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            self.isSpeaking = false
        }
    }
}

struct PoemDetailView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            PoemDetailView(poem: Poem.example)
        }
    }
}
