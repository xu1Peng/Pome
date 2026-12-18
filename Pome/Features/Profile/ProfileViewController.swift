import UIKit
import SwiftUI

class ProfileViewController: UIViewController {

    // MARK: - UI Components
    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        return scrollView
    }()

    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.backgroundColor = UIColor(red: 0.4, green: 0.5, blue: 0.8, alpha: 1.0)
        imageView.layer.cornerRadius = 50
        imageView.image = UIImage(systemName: "person.circle.fill")
        imageView.tintColor = .white
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let usernameLabel: UILabel = {
        let label = UILabel()
        label.text = "山间明月"
        label.font = .systemFont(ofSize: 22, weight: .semibold)
        label.textAlignment = .center
        label.textColor = UIColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.text = "诗词爱好者"
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textAlignment = .center
        label.textColor = UIColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let tableView: UITableView = {
        let table = UITableView(frame: .zero, style: .plain)
        table.translatesAutoresizingMaskIntoConstraints = false
        table.register(ProfileMenuCell.self, forCellReuseIdentifier: "cell")
        table.separatorStyle = .none
        table.backgroundColor = .clear
        table.isScrollEnabled = false
        return table
    }()

    // MARK: - Properties
    private let menuItems = [
        ("我的收藏", "heart.fill"),
        ("设置", "gearshape"),
        ("关于我们", "info.circle"),
        ("隐私与数据", "hand.raised")
    ]

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()

        navigationItem.title = "个人中心"
        setupUI()
    }

    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = UIColor(red: 0.98, green: 0.98, blue: 0.99, alpha: 1.0)

        // 添加子视图
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(avatarImageView)
        contentView.addSubview(usernameLabel)
        contentView.addSubview(descriptionLabel)
        contentView.addSubview(tableView)

        // 设置代理
        tableView.delegate = self
        tableView.dataSource = self

        // 设置约束
        NSLayoutConstraint.activate([
            // ScrollView 约束
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            // ContentView 约束
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),

            // 头像约束
            avatarImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 24),
            avatarImageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            avatarImageView.widthAnchor.constraint(equalToConstant: 100),
            avatarImageView.heightAnchor.constraint(equalToConstant: 100),

            // 用户名约束
            usernameLabel.topAnchor.constraint(equalTo: avatarImageView.bottomAnchor, constant: 16),
            usernameLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            usernameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            usernameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            // 描述约束
            descriptionLabel.topAnchor.constraint(equalTo: usernameLabel.bottomAnchor, constant: 8),
            descriptionLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),

            // 列表约束
            tableView.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 24),
            tableView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            tableView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            tableView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24),
            tableView.heightAnchor.constraint(equalToConstant: CGFloat(menuItems.count * 56))
        ])
    }

}

// MARK: - UITableViewDelegate & UITableViewDataSource
extension ProfileViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return menuItems.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath) as! ProfileMenuCell
        let (title, icon) = menuItems[indexPath.row]
        cell.configure(title: title, icon: icon)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let (title, _) = menuItems[indexPath.row]

        if title == "我的收藏" {
            let poemListView = PoemListView(title: title, mode: .favorites)
            let hostingController = UIHostingController(rootView: poemListView)
            hostingController.hidesBottomBarWhenPushed = true
            navigationController?.pushViewController(hostingController, animated: true)
        } else {
            let page = ProfileInfoView(title: title)
            let hostingController = UIHostingController(rootView: page)
            hostingController.hidesBottomBarWhenPushed = true
            navigationController?.pushViewController(hostingController, animated: true)
        }
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 56
    }
}

private struct ProfileInfoView: View {
    let title: String
    @AppStorage("pome.reader.fontSize") private var fontSize = 23.0
    @AppStorage("pome.reader.serif") private var usesSerif = true
    @State private var dailyPoemNotifications = DailyPoemNotificationManager.shared.isEnabled
    @State private var notificationMessage: String?
    @State private var notificationPermissionDenied = false

    var body: some View {
        Group {
            if title == "设置" {
                Form {
                    Section("阅读体验") {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("正文大小：\(Int(fontSize))")
                            Slider(value: $fontSize, in: 18...32, step: 1)
                                .tint(AppTheme.primaryColor)
                        }
                        Toggle("使用衬线字体", isOn: $usesSerif)
                            .tint(AppTheme.primaryColor)
                    }
                    Section("应用") {
                        LabeledContent("诗词数量", value: "\(PoemService.shared.poems.count) 首")
                    }
                    Section("每日提醒") {
                        Toggle("每天早上 9 点推送一篇古文", isOn: $dailyPoemNotifications)
                            .tint(AppTheme.primaryColor)
                            .onChange(of: dailyPoemNotifications) { enabled in
                                DailyPoemNotificationManager.shared.setEnabled(enabled) { granted in
                                    DispatchQueue.main.async {
                                        dailyPoemNotifications = granted
                                        notificationPermissionDenied = enabled && !granted
                                        notificationMessage = enabled && !granted ? "通知权限未开启，请在系统设置中允许 Pome 发送通知。" : nil
                                    }
                                }
                            }
                        Text("内容从初中和高中学习篇目中按天轮换选择。")
                            .font(.caption)
                            .foregroundColor(AppTheme.textSecondary)
                        if notificationPermissionDenied {
                            Button("前往系统设置开启通知") { openNotificationSettings() }
                        }
                    }
                }
                .onAppear(perform: refreshNotificationAuthorization)
                .alert("通知设置", isPresented: Binding(get: { notificationMessage != nil }, set: { if !$0 { notificationMessage = nil } })) {
                    Button("知道了", role: .cancel) { notificationMessage = nil }
                } message: {
                    Text(notificationMessage ?? "")
                }
            } else if title == "隐私与数据" {
                List {
                    Section("本地数据") {
                        Text("收藏和阅读设置保存在此设备。本应用无需创建账号即可使用内置诗词、搜索、学习与收藏功能。")
                    }
                    Section("网络服务") {
                        Text("联网时可获取今日诗词推荐；网络不可用时，仍可使用已内置的诗词内容。")
                    }
                    Section("数据管理") {
                        Button("清空本地缓存诗词") { PoemService.shared.clearLocalCache() }
                            .foregroundColor(.red)
                    }
                }
            } else {
                List {
                    Section("Pome") {
                        LabeledContent("版本", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                        Text("一款用于阅读、发现、学习和收藏中国古典诗词的应用。")
                    }
                    Section("内容说明") {
                        Text("诗词内容来自应用内置诗集与今日诗词服务。发布前请确认所用文本、译注及服务条款符合各自授权要求。")
                    }
                }
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .background(AppTheme.backgroundColor)
    }

    private func refreshNotificationAuthorization() {
        DailyPoemNotificationManager.shared.authorizationStatus { status in
            DispatchQueue.main.async {
                notificationPermissionDenied = status == .denied
                if status == .denied {
                    dailyPoemNotifications = false
                } else {
                    dailyPoemNotifications = DailyPoemNotificationManager.shared.isEnabled
                }
            }
        }
    }

    private func openNotificationSettings() {
        guard let url = URL(string: UIApplication.openNotificationSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }
}

// MARK: - ProfileMenuCell
class ProfileMenuCell: UITableViewCell {
    private let iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = UIColor(red: 0.4, green: 0.5, blue: 0.8, alpha: 1.0)
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textColor = UIColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let arrowImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "chevron.right")
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = UIColor(red: 0.8, green: 0.8, blue: 0.8, alpha: 1.0)
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        backgroundColor = .white
        layer.cornerRadius = 12
        layer.masksToBounds = true

        contentView.addSubview(iconImageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(arrowImageView)

        NSLayoutConstraint.activate([
            iconImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            iconImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 24),
            iconImageView.heightAnchor.constraint(equalToConstant: 24),

            titleLabel.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 12),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),

            arrowImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            arrowImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            arrowImageView.widthAnchor.constraint(equalToConstant: 16),
            arrowImageView.heightAnchor.constraint(equalToConstant: 16)
        ])
    }

    func configure(title: String, icon: String) {
        titleLabel.text = title
        iconImageView.image = UIImage(systemName: icon)
    }
}
