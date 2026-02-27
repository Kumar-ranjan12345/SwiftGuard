import UIKit

internal class LeakCanaryViewController: UIViewController {
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let segmentedControl = UISegmentedControl(items: ["Memory Leaks", "App Crashes", "Performance"])
    private let headerView = UIView()
    private let summaryLabel = UILabel()
    
    private var leaks: [MemoryLeak] = []
    private var crashes: [CrashReport] = []
    private var performanceMetrics: PerformanceMetrics?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadData()
    }
    
    private func setupUI() {
        title = "App Health Monitor"
        view.backgroundColor = .systemGroupedBackground
        
        // Navigation
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Done",
            style: .done,
            target: self,
            action: #selector(dismissTapped)
        )
        
        // Header setup
        setupHeader()
        
        // Segmented control
        segmentedControl.selectedSegmentIndex = 0
        segmentedControl.addTarget(self, action: #selector(segmentChanged), for: .valueChanged)
        segmentedControl.translatesAutoresizingMaskIntoConstraints = false
        
        // Table view
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(ModernLeakCell.self, forCellReuseIdentifier: "LeakCell")
        tableView.register(ModernCrashCell.self, forCellReuseIdentifier: "CrashCell")
        tableView.register(ModernPerformanceCell.self, forCellReuseIdentifier: "PerformanceCell")
        tableView.register(EmptyStateCell.self, forCellReuseIdentifier: "EmptyCell")
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .systemGroupedBackground
        
        view.addSubview(headerView)
        view.addSubview(segmentedControl)
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 80),
            
            segmentedControl.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 16),
            segmentedControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            segmentedControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            tableView.topAnchor.constraint(equalTo: segmentedControl.bottomAnchor, constant: 16),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func setupHeader() {
        headerView.backgroundColor = .systemGroupedBackground
        
        summaryLabel.font = .systemFont(ofSize: 16, weight: .medium)
        summaryLabel.textColor = .secondaryLabel
        summaryLabel.textAlignment = .center
        summaryLabel.numberOfLines = 2
        summaryLabel.translatesAutoresizingMaskIntoConstraints = false
        
        headerView.addSubview(summaryLabel)
        
        NSLayoutConstraint.activate([
            summaryLabel.centerXAnchor.constraint(equalTo: headerView.centerXAnchor),
            summaryLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            summaryLabel.leadingAnchor.constraint(greaterThanOrEqualTo: headerView.leadingAnchor, constant: 16),
            summaryLabel.trailingAnchor.constraint(lessThanOrEqualTo: headerView.trailingAnchor, constant: -16)
        ])
    }
    
    private func loadData() {
        leaks = MemoryProfiler.shared.getAllLeaks()
        crashes = MemoryProfiler.shared.getAllCrashes()
        performanceMetrics = MemoryProfiler.shared.getPerformanceMetrics()
        
        updateSummary()
        tableView.reloadData()
    }
    
    private func updateSummary() {
        let leakCount = leaks.count
        let crashCount = crashes.count
        
        if leakCount == 0 && crashCount == 0 {
            summaryLabel.text = "Great! No issues detected.\nYour app is running smoothly."
            summaryLabel.textColor = .systemGreen
        } else {
            var issues: [String] = []
            if leakCount > 0 {
                issues.append("\(leakCount) memory leak\(leakCount == 1 ? "" : "s")")
            }
            if crashCount > 0 {
                issues.append("\(crashCount) crash\(crashCount == 1 ? "" : "es")")
            }
            summaryLabel.text = "Found \(issues.joined(separator: " and "))\nTap items below for details"
            summaryLabel.textColor = .systemOrange
        }
    }
    
    @objc private func dismissTapped() {
        dismiss(animated: true)
    }
    
    @objc private func segmentChanged() {
        tableView.reloadData()
    }
}

// MARK: - UITableViewDataSource & UITableViewDelegate
extension LeakCanaryViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch segmentedControl.selectedSegmentIndex {
        case 0: return leaks.isEmpty ? 1 : leaks.count // Show empty state if no leaks
        case 1: return crashes.isEmpty ? 1 : crashes.count // Show empty state if no crashes
        case 2: return 1 // Performance metrics
        default: return 0
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch segmentedControl.selectedSegmentIndex {
        case 0: // Leaks
            if leaks.isEmpty {
                let cell = tableView.dequeueReusableCell(withIdentifier: "EmptyCell", for: indexPath) as! EmptyStateCell
                cell.configure(title: "No Memory Leaks", 
                             message: "Great! Your app is managing memory properly.",
                             systemImage: "checkmark.circle.fill",
                             color: .systemGreen)
                return cell
            } else {
                let cell = tableView.dequeueReusableCell(withIdentifier: "LeakCell", for: indexPath) as! ModernLeakCell
                cell.configure(with: leaks[indexPath.row])
                return cell
            }
            
        case 1: // Crashes
            if crashes.isEmpty {
                let cell = tableView.dequeueReusableCell(withIdentifier: "EmptyCell", for: indexPath) as! EmptyStateCell
                cell.configure(title: "No Crashes", 
                             message: "Excellent! Your app is running stable.",
                             systemImage: "checkmark.shield.fill",
                             color: .systemGreen)
                return cell
            } else {
                let cell = tableView.dequeueReusableCell(withIdentifier: "CrashCell", for: indexPath) as! ModernCrashCell
                cell.configure(with: crashes[indexPath.row])
                return cell
            }
            
        case 2: // Performance
            let cell = tableView.dequeueReusableCell(withIdentifier: "PerformanceCell", for: indexPath) as! ModernPerformanceCell
            if let metrics = performanceMetrics {
                cell.configure(with: metrics)
            }
            return cell
            
        default:
            return UITableViewCell()
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        switch segmentedControl.selectedSegmentIndex {
        case 0: // Show leak details
            if !leaks.isEmpty {
                let leak = leaks[indexPath.row]
                showLeakDetails(leak)
            }
        case 1: // Show crash details
            if !crashes.isEmpty {
                let crash = crashes[indexPath.row]
                showCrashDetails(crash)
            }
        default:
            break
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    private func showLeakDetails(_ leak: MemoryLeak) {
        let detailVC = LeakDetailViewController(leak: leak)
        navigationController?.pushViewController(detailVC, animated: true)
    }
    
    private func showCrashDetails(_ crash: CrashReport) {
        let detailVC = CrashDetailViewController(crash: crash)
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

// MARK: - Modern Custom Cells

class EmptyStateCell: UITableViewCell {
    private let iconImageView = UIImageView()
    private let titleLabel = UILabel()
    private let messageLabel = UILabel()
    private let stackView = UIStackView()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        selectionStyle = .none
        
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        
        titleLabel.font = .systemFont(ofSize: 18, weight: .semibold)
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        messageLabel.font = .systemFont(ofSize: 14, weight: .regular)
        messageLabel.textColor = .secondaryLabel
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        
        stackView.axis = .vertical
        stackView.spacing = 12
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        stackView.addArrangedSubview(iconImageView)
        stackView.addArrangedSubview(titleLabel)
        stackView.addArrangedSubview(messageLabel)
        
        contentView.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            iconImageView.widthAnchor.constraint(equalToConstant: 50),
            iconImageView.heightAnchor.constraint(equalToConstant: 50),
            
            stackView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            stackView.leadingAnchor.constraint(greaterThanOrEqualTo: contentView.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(lessThanOrEqualTo: contentView.trailingAnchor, constant: -20),
            stackView.topAnchor.constraint(greaterThanOrEqualTo: contentView.topAnchor, constant: 40),
            stackView.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -40)
        ])
    }
    
    func configure(title: String, message: String, systemImage: String, color: UIColor) {
        titleLabel.text = title
        titleLabel.textColor = color
        messageLabel.text = message
        iconImageView.image = UIImage(systemName: systemImage)
        iconImageView.tintColor = color
    }
}

class ModernLeakCell: UITableViewCell {
    private let containerView = UIView()
    private let statusIndicator = UIView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let timeLabel = UILabel()
    private let severityLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        containerView.backgroundColor = .secondarySystemGroupedBackground
        containerView.layer.cornerRadius = 12
        containerView.translatesAutoresizingMaskIntoConstraints = false
        
        statusIndicator.backgroundColor = .systemRed
        statusIndicator.layer.cornerRadius = 4
        statusIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        titleLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        titleLabel.textColor = .label
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        subtitleLabel.font = .systemFont(ofSize: 14, weight: .regular)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.numberOfLines = 2
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        timeLabel.font = .systemFont(ofSize: 12, weight: .regular)
        timeLabel.textColor = .tertiaryLabel
        timeLabel.translatesAutoresizingMaskIntoConstraints = false
        
        severityLabel.font = .systemFont(ofSize: 11, weight: .semibold)
        severityLabel.textColor = .white
        severityLabel.backgroundColor = .systemRed
        severityLabel.textAlignment = .center
        severityLabel.layer.cornerRadius = 8
        severityLabel.clipsToBounds = true
        severityLabel.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(containerView)
        containerView.addSubview(statusIndicator)
        containerView.addSubview(titleLabel)
        containerView.addSubview(subtitleLabel)
        containerView.addSubview(timeLabel)
        containerView.addSubview(severityLabel)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            
            statusIndicator.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            statusIndicator.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            statusIndicator.widthAnchor.constraint(equalToConstant: 8),
            statusIndicator.heightAnchor.constraint(equalToConstant: 8),
            
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: statusIndicator.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: severityLabel.leadingAnchor, constant: -8),
            
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            
            timeLabel.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 8),
            timeLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            timeLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16),
            
            severityLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            severityLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            severityLabel.widthAnchor.constraint(equalToConstant: 60),
            severityLabel.heightAnchor.constraint(equalToConstant: 24)
        ])
    }
    
    func configure(with leak: MemoryLeak) {
        titleLabel.text = leak.className.replacingOccurrences(of: "ViewController", with: " Screen")
        subtitleLabel.text = "Memory not released properly\nRetain count: \(leak.retainCount)"
        timeLabel.text = "Detected \(formatTimeAgo(leak.timestamp))"
        severityLabel.text = "HIGH"
        
        // Add tap gesture for details
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(cellTapped))
        addGestureRecognizer(tapGesture)
    }
    
    @objc private func cellTapped() {
        // Add subtle animation
        UIView.animate(withDuration: 0.1, animations: {
            self.transform = CGAffineTransform(scaleX: 0.98, y: 0.98)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                self.transform = .identity
            }
        }
    }
    
    private func formatTimeAgo(_ date: Date) -> String {
        let interval = Date().timeIntervalSince(date)
        if interval < 60 {
            return "just now"
        } else if interval < 3600 {
            return "\(Int(interval / 60))m ago"
        } else {
            return "\(Int(interval / 3600))h ago"
        }
    }
}

class ModernCrashCell: UITableViewCell {
    private let containerView = UIView()
    private let statusIndicator = UIView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let timeLabel = UILabel()
    private let severityLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        containerView.backgroundColor = .secondarySystemGroupedBackground
        containerView.layer.cornerRadius = 12
        containerView.translatesAutoresizingMaskIntoConstraints = false
        
        statusIndicator.backgroundColor = .systemOrange
        statusIndicator.layer.cornerRadius = 4
        statusIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        titleLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        titleLabel.textColor = .label
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        subtitleLabel.font = .systemFont(ofSize: 14, weight: .regular)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.numberOfLines = 2
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        timeLabel.font = .systemFont(ofSize: 12, weight: .regular)
        timeLabel.textColor = .tertiaryLabel
        timeLabel.translatesAutoresizingMaskIntoConstraints = false
        
        severityLabel.font = .systemFont(ofSize: 11, weight: .semibold)
        severityLabel.textColor = .white
        severityLabel.backgroundColor = .systemOrange
        severityLabel.textAlignment = .center
        severityLabel.layer.cornerRadius = 8
        severityLabel.clipsToBounds = true
        severityLabel.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(containerView)
        containerView.addSubview(statusIndicator)
        containerView.addSubview(titleLabel)
        containerView.addSubview(subtitleLabel)
        containerView.addSubview(timeLabel)
        containerView.addSubview(severityLabel)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            
            statusIndicator.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            statusIndicator.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            statusIndicator.widthAnchor.constraint(equalToConstant: 8),
            statusIndicator.heightAnchor.constraint(equalToConstant: 8),
            
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: statusIndicator.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: severityLabel.leadingAnchor, constant: -8),
            
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            
            timeLabel.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 8),
            timeLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            timeLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16),
            
            severityLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            severityLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            severityLabel.widthAnchor.constraint(equalToConstant: 60),
            severityLabel.heightAnchor.constraint(equalToConstant: 24)
        ])
    }
    
    func configure(with crash: CrashReport) {
        titleLabel.text = "App Crash"
        subtitleLabel.text = crash.crashType.replacingOccurrences(of: "Signal: ", with: "")
        timeLabel.text = "Occurred \(formatTimeAgo(crash.timestamp))"
        severityLabel.text = "CRASH"
    }
    
    private func formatTimeAgo(_ date: Date) -> String {
        let interval = Date().timeIntervalSince(date)
        if interval < 60 {
            return "just now"
        } else if interval < 3600 {
            return "\(Int(interval / 60))m ago"
        } else {
            return "\(Int(interval / 3600))h ago"
        }
    }
}

class ModernPerformanceCell: UITableViewCell {
    private let containerView = UIView()
    private let titleLabel = UILabel()
    private let memoryProgressView = UIProgressView()
    private let memoryLabel = UILabel()
    private let cpuLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        containerView.backgroundColor = .secondarySystemGroupedBackground
        containerView.layer.cornerRadius = 12
        containerView.translatesAutoresizingMaskIntoConstraints = false
        
        titleLabel.text = "App Performance"
        titleLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        titleLabel.textColor = .label
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        memoryProgressView.progressTintColor = .systemBlue
        memoryProgressView.trackTintColor = .systemGray5
        memoryProgressView.translatesAutoresizingMaskIntoConstraints = false
        
        memoryLabel.font = .systemFont(ofSize: 14, weight: .regular)
        memoryLabel.textColor = .secondaryLabel
        memoryLabel.translatesAutoresizingMaskIntoConstraints = false
        
        cpuLabel.font = .systemFont(ofSize: 14, weight: .regular)
        cpuLabel.textColor = .secondaryLabel
        cpuLabel.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(containerView)
        containerView.addSubview(titleLabel)
        containerView.addSubview(memoryLabel)
        containerView.addSubview(memoryProgressView)
        containerView.addSubview(cpuLabel)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            
            memoryLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            memoryLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            memoryLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            
            memoryProgressView.topAnchor.constraint(equalTo: memoryLabel.bottomAnchor, constant: 8),
            memoryProgressView.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            memoryProgressView.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            
            cpuLabel.topAnchor.constraint(equalTo: memoryProgressView.bottomAnchor, constant: 12),
            cpuLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            cpuLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            cpuLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16)
        ])
    }
    
    func configure(with metrics: PerformanceMetrics) {
        let memoryMB = metrics.memoryUsage / 1024 / 1024
        memoryLabel.text = "Memory Usage: \(memoryMB) MB"
        memoryProgressView.progress = Float(memoryMB) / 500.0 // Assume 500MB max
        cpuLabel.text = "CPU Usage: \(String(format: "%.1f", metrics.cpuUsage))%"
    }
}