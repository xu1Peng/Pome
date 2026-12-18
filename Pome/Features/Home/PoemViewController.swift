import UIKit
import SwiftUI

class PoemViewController: UIViewController {

    private var homeView: UIHostingController<HomeView>?
    private let poemService = PoemService.shared

    override func viewDidLoad() {
        super.viewDidLoad()

        // 设置导航栏
        navigationItem.title = "首页"
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "magnifyingglass"),
            style: .plain,
            target: self,
            action: #selector(showSearch)
        )

        // 设置导航控制器代理
        navigationController?.delegate = self
        NotificationCenter.default.addObserver(self, selector: #selector(openPoemFromNotification(_:)), name: .openPoemFromDailyNotification, object: nil)

        // 嵌入 SwiftUI 视图
        embedHomeView()
    }

    private func embedHomeView() {
        // 创建 SwiftUI 视图
        let homeView = HomeView(onSelectPoem: { [weak self] poem in
            self?.showPoemDetail(poem)
        }, onSelectCollection: { [weak self] collection in
            self?.showCollection(collection)
        })
        let hostingController = UIHostingController(rootView: homeView)

        // 保存引用
        self.homeView = hostingController

        // 嵌入子视图控制器
        addChild(hostingController)
        view.addSubview(hostingController.view)
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false

        // 设置约束以填充整个视图
        NSLayoutConstraint.activate([
            hostingController.view.topAnchor.constraint(equalTo: view.topAnchor),
            hostingController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hostingController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            hostingController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        hostingController.didMove(toParent: self)
    }

    @objc private func showSearch() {
        let searchView = SearchView(poemService: poemService) { [weak self] poem in
            self?.dismiss(animated: true) {
                self?.showPoemDetail(poem)
            }
        }

        let hostingController = UIHostingController(rootView: searchView)
        hostingController.modalPresentationStyle = .pageSheet
        present(hostingController, animated: true)
    }

    @objc private func openPoemFromNotification(_ notification: Notification) {
        guard let poemID = notification.object as? String,
              let poem = LearningPoemCatalog.poems(for: .middle).first(where: { $0.id == poemID })
                ?? LearningPoemCatalog.poems(for: .high).first(where: { $0.id == poemID }) else { return }
        tabBarController?.selectedIndex = 0
        showPoemDetail(poem)
    }

    private func showPoemDetail(_ poem: Poem) {
        let detailView = PoemDetailView(poem: poem)
        let hostingController = UIHostingController(rootView: detailView)
        hostingController.title = poem.title
        hostingController.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(hostingController, animated: true)
    }

    private func showCollection(_ collection: PoemCollection) {
        let hostingController = UIHostingController(rootView: PoemListView(title: collection.title, mode: .collection(collection)))
        hostingController.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(hostingController, animated: true)
    }
}

// MARK: - UINavigationControllerDelegate
extension PoemViewController: UINavigationControllerDelegate {
    func navigationController(_ navigationController: UINavigationController, willShow viewController: UIViewController, animated: Bool) {
        // 判断将要显示的页面是否是根页面
        let isRootVC = (viewController == navigationController.viewControllers.first)
        // 如果不是根页面（即二级页面），则隐藏TabBar
        viewController.hidesBottomBarWhenPushed = !isRootVC
    }
}
