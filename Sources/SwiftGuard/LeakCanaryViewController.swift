import UIKit

internal class LeakCanaryViewController: UIViewController {
    private let tableView = UITableView()
    private let segmentedControl = UISegmentedControl(items: ["Leaks", "Crashes", "Performance"])
    
    private var leaks: [MemoryLeak] = []
    private var crashes: [CrashReport] = []
    private var performanceMetrics: PerformanceMetrics?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadData()
    }
    
    private func setupUI() {
        title = "SwiftGuard"
        view.backgroundColor = .systemBackground
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .done,
            target: self,
            action: #selector(dismissTapped)
        )
        
        // Segmented control
        segmentedControl.selectedSegmentIndex = 0
        segmentedControl.addTarget(self, action: #selector(segmentChanged), for: .valueChanged)
        segmentedControl.translatesAutoresizingMaskIntoConstraints = false
        
        // Table view
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(LeakCell.self, forCellReuseIdentifier: "LeakCell")
        tableView.register(CrashCell.self, forCellReuseIdentifier: "CrashCell")
        tableView.register(PerformanceCell.self, forCellReuseIdentifier: "PerformanceCell")
        tableView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(segmentedControl)
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            segmentedControl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            segmentedControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            segmentedControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            tableView.topAnchor.constraint(equalTo: segmentedControl.bottomAnchor, constant: 16),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func loadData() {
        leaks = MemoryProfiler.shared.getAllLeaks()
        crashes = MemoryProfiler.shared.getAllCrashes()
        performanceMetrics = MemoryProfiler.shared.getPerformanceMetrics()
        tableView.reloadData()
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
        case 0: return leaks.count
        case 1: return crashes.count
        case 2: return 1 // Performance metrics
        default: return 0
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch segmentedControl.selectedSegmentIndex {
        case 0: // Leaks
            let cell = tableView.dequeueReusableCell(withIdentifier: "LeakCell", for: indexPath) as! LeakCell
            cell.configure(with: leaks[indexPath.row])
            return cell
            
        case 1: // Crashes
            let cell = tableView.dequeueReusableCell(withIdentifier: "CrashCell", for: indexPath) as! CrashCell
            cell.configure(with: crashes[indexPath.row])
            return cell
            
        case 2: // Performance
            let cell = tableView.dequeueReusableCell(withIdentifier: "PerformanceCell", for: indexPath) as! PerformanceCell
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
            let leak = leaks[indexPath.row]
            showLeakDetails(leak)
        case 1: // Show crash details
            let crash = crashes[indexPath.row]
            showCrashDetails(crash)
        default:
            break
        }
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

// MARK: - Custom Cells
class LeakCell: UITableViewCell {
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: .subtitle, reuseIdentifier: reuseIdentifier)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(with leak: MemoryLeak) {
        textLabel?.text = "LEAK: \(leak.className)"
        detailTextLabel?.text = "Retain count: \(leak.retainCount) • \(formatDate(leak.timestamp))"
        accessoryType = .disclosureIndicator
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .medium
        return formatter.string(from: date)
    }
}

class CrashCell: UITableViewCell {
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: .subtitle, reuseIdentifier: reuseIdentifier)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(with crash: CrashReport) {
        textLabel?.text = "CRASH: \(crash.crashType)"
        detailTextLabel?.text = "\(crash.deviceInfo) • \(formatDate(crash.timestamp))"
        accessoryType = .disclosureIndicator
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .medium
        return formatter.string(from: date)
    }
}

class PerformanceCell: UITableViewCell {
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: .subtitle, reuseIdentifier: reuseIdentifier)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(with metrics: PerformanceMetrics) {
        let memoryMB = metrics.memoryUsage / 1024 / 1024
        textLabel?.text = "Current Performance"
        detailTextLabel?.text = "Memory: \(memoryMB)MB • CPU: \(String(format: "%.1f", metrics.cpuUsage))%"
    }
}