import UIKit

// NVD UDID 1.0 — công cụ nhẹ hiển thị UDID của máy.
// Chỉ đọc thông tin trên máy và hiển thị, không gửi dữ liệu đi đâu.
// Cài qua LiveContainer (guest) hoặc TrollStore.

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UINavigationController(rootViewController: UDIDViewController())
        window.backgroundColor = .systemBackground
        window.makeKeyAndVisible()
        self.window = window
        return true
    }
}

final class UDIDViewController: UIViewController {

    private let plum = UIColor(red: 0x7A / 255.0, green: 0x20 / 255.0, blue: 0x48 / 255.0, alpha: 1.0)

    private let scrollView = UIScrollView()
    private let stack = UIStackView()
    private let udidTextView = UITextView()
    private let sourceLabel = UILabel()
    private let copyButton = UIButton(type: .system)
    private let retryButton = UIButton(type: .system)
    private let valuesStack = UIStackView()
    private let contextLabel = UILabel()

    private var currentUDID: String?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "NVD UDID"
        view.backgroundColor = .systemBackground
        buildLayout()
        reload()
    }

    // MARK: - Giao diện

    private func buildLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])

        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 20),
            stack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -24),
            stack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -20),
            stack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -40),
        ])

        // Biểu tượng + tiêu đề
        let header = UIStackView()
        header.axis = .vertical
        header.alignment = .center
        header.spacing = 8
        if let icon = UIImage(named: "AppIcon180") {
            let iconView = UIImageView(image: icon)
            iconView.layer.cornerRadius = 18
            iconView.clipsToBounds = true
            iconView.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                iconView.widthAnchor.constraint(equalToConstant: 84),
                iconView.heightAnchor.constraint(equalToConstant: 84),
            ])
            header.addArrangedSubview(iconView)
        }
        let titleLabel = UILabel()
        titleLabel.text = "NVD UDID"
        titleLabel.font = .boldSystemFont(ofSize: 28)
        titleLabel.textColor = plum
        header.addArrangedSubview(titleLabel)
        contextLabel.font = .systemFont(ofSize: 14)
        contextLabel.textColor = .secondaryLabel
        contextLabel.textAlignment = .center
        contextLabel.numberOfLines = 0
        header.addArrangedSubview(contextLabel)
        stack.addArrangedSubview(header)

        // Thẻ kết quả UDID
        let card = UIView()
        card.backgroundColor = .secondarySystemBackground
        card.layer.cornerRadius = 16
        card.translatesAutoresizingMaskIntoConstraints = false
        let cardStack = UIStackView()
        cardStack.axis = .vertical
        cardStack.spacing = 8
        cardStack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(cardStack)
        NSLayoutConstraint.activate([
            cardStack.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            cardStack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16),
            cardStack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            cardStack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
        ])
        let udidTitle = UILabel()
        udidTitle.text = "UDID"
        udidTitle.font = .boldSystemFont(ofSize: 13)
        udidTitle.textColor = .secondaryLabel
        cardStack.addArrangedSubview(udidTitle)
        udidTextView.isEditable = false
        udidTextView.isSelectable = true
        udidTextView.isScrollEnabled = false
        udidTextView.backgroundColor = .clear
        udidTextView.font = .monospacedSystemFont(ofSize: 18, weight: .semibold)
        udidTextView.textAlignment = .center
        udidTextView.textContainerInset = .zero
        udidTextView.textContainer.lineFragmentPadding = 0
        cardStack.addArrangedSubview(udidTextView)
        sourceLabel.font = .systemFont(ofSize: 13)
        sourceLabel.textColor = .secondaryLabel
        sourceLabel.textAlignment = .center
        sourceLabel.numberOfLines = 0
        cardStack.addArrangedSubview(sourceLabel)
        stack.addArrangedSubview(card)

        // Nút
        let buttons = UIStackView()
        buttons.axis = .horizontal
        buttons.spacing = 12
        buttons.distribution = .fillEqually
        copyButton.setTitle("Sao chép", for: .normal)
        copyButton.titleLabel?.font = .boldSystemFont(ofSize: 17)
        copyButton.setTitleColor(.white, for: .normal)
        copyButton.backgroundColor = plum
        copyButton.layer.cornerRadius = 12
        copyButton.contentEdgeInsets = UIEdgeInsets(top: 12, left: 0, bottom: 12, right: 0)
        copyButton.addTarget(self, action: #selector(copyTapped), for: .touchUpInside)
        buttons.addArrangedSubview(copyButton)
        retryButton.setTitle("Thử lại", for: .normal)
        retryButton.titleLabel?.font = .boldSystemFont(ofSize: 17)
        retryButton.setTitleColor(plum, for: .normal)
        retryButton.backgroundColor = .secondarySystemBackground
        retryButton.layer.cornerRadius = 12
        retryButton.contentEdgeInsets = UIEdgeInsets(top: 12, left: 0, bottom: 12, right: 0)
        retryButton.addTarget(self, action: #selector(retryTapped), for: .touchUpInside)
        buttons.addArrangedSubview(retryButton)
        stack.addArrangedSubview(buttons)

        // Danh sách giá trị đã thử
        let listTitle = UILabel()
        listTitle.text = "Giá trị đã thử"
        listTitle.font = .boldSystemFont(ofSize: 17)
        stack.addArrangedSubview(listTitle)
        valuesStack.axis = .vertical
        valuesStack.spacing = 10
        stack.addArrangedSubview(valuesStack)

        let note = UILabel()
        note.text = "Chỉ đọc và hiển thị thông tin trên máy, không gửi dữ liệu đi đâu."
        note.font = .systemFont(ofSize: 13)
        note.textColor = .secondaryLabel
        note.numberOfLines = 0
        note.textAlignment = .center
        stack.addArrangedSubview(note)
    }

    // MARK: - Đọc dữ liệu

    private func reload() {
        var values: [String: Any?] = [:]
        for key in UDIDReader.mgKeys {
            values[key] = UDIDReader.gestaltValue(key)
        }
        values["IOKitECID"] = UDIDReader.ioPlatformValue("ECID")
        values["IOKitSerial"] = UDIDReader.ioPlatformValue("IOPlatformSerialNumber")

        let device = UIDevice.current
        let productType = UDIDReader.asString(values["ProductType"]) ?? device.model
        contextLabel.text = "\(productType) • iOS \(device.systemVersion)"

        if let result = UDIDReader.computeUDID(values: values) {
            currentUDID = result.udid
            udidTextView.text = result.udid
            udidTextView.textColor = .label
            sourceLabel.text = "Nguồn: \(result.source)"
            copyButton.isEnabled = true
            copyButton.alpha = 1.0
        } else {
            currentUDID = nil
            udidTextView.text = "Không đọc được UDID trên thiết bị này"
            udidTextView.textColor = .secondaryLabel
            sourceLabel.text = "Không có phương pháp nào trả về giá trị dùng được"
            copyButton.isEnabled = false
            copyButton.alpha = 0.5
        }

        valuesStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let rows: [(String, Any?)] = UDIDReader.mgKeys.map { ($0, values[$0]) }
            + [("IOKit ECID", values["IOKitECID"]),
               ("IOKit số sê-ri", values["IOKitSerial"])]
        for (key, raw) in rows {
            valuesStack.addArrangedSubview(makeRow(key: key, raw: raw))
        }
    }

    private func makeRow(key: String, raw: Any?) -> UIView {
        let row = UIStackView()
        row.axis = .horizontal
        row.spacing = 12
        row.alignment = .top
        let keyLabel = UILabel()
        keyLabel.text = key
        keyLabel.font = .systemFont(ofSize: 15, weight: .medium)
        keyLabel.setContentHuggingPriority(.required, for: .horizontal)
        row.addArrangedSubview(keyLabel)
        let valueLabel = UILabel()
        if let text = UDIDReader.asString(raw), !text.isEmpty {
            valueLabel.text = text
            valueLabel.textColor = .label
        } else {
            valueLabel.text = "không đọc được"
            valueLabel.textColor = .secondaryLabel
        }
        valueLabel.font = .monospacedSystemFont(ofSize: 13, weight: .regular)
        valueLabel.numberOfLines = 0
        valueLabel.textAlignment = .right
        row.addArrangedSubview(valueLabel)
        return row
    }

    // MARK: - Hành động

    @objc private func copyTapped() {
        guard let udid = currentUDID else { return }
        UIPasteboard.general.string = udid
        copyButton.setTitle("Đã sao chép", for: .normal)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.copyButton.setTitle("Sao chép", for: .normal)
        }
    }

    @objc private func retryTapped() {
        reload()
    }
}
