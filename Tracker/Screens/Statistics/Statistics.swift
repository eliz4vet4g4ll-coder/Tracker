import UIKit

final class StatisticsViewController: UIViewController {
    
    private var emptyStatistics = UIImageView()
    private var textLabel = UILabel()
    private var screenTitle = UILabel()
    
    
    private func setScreenTitle(){
        screenTitle.text = NSLocalizedString("statistics.title", comment: "Title of page")
        screenTitle.textColor = .ypBlack
        screenTitle.font = .systemFont(ofSize: 34, weight: .bold)
        
        screenTitle.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(screenTitle)
        
        screenTitle.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor, constant: 44).isActive = true
        // screenTitle.centerXAnchor.constraint(equalTo: view.centerXAnchor).isActive = true
        screenTitle.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16).isActive = true
    }
    
    private func setEmptyStatisticsImg(){
        emptyStatistics = {
            let imageView = UIImageView()
            imageView.image = UIImage(named: "emptyStatistics")
            imageView.translatesAutoresizingMaskIntoConstraints = false
            imageView.contentMode = .scaleAspectFit
            return imageView
        }()
        view.addSubview(emptyStatistics)
        
        NSLayoutConstraint.activate([
            emptyStatistics.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStatistics.centerYAnchor.constraint(equalTo: view.centerYAnchor)])
    }
    
    private func setText(){
        textLabel.text = NSLocalizedString("statistics.emptyState.title", comment: "Empty state text on the Statistics screen when there are no data")
        textLabel.textColor = .ypBlack
        textLabel.font = .systemFont(ofSize: 12, weight: .medium)
        
        textLabel.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(textLabel)
        
        textLabel.topAnchor.constraint(equalTo: emptyStatistics.bottomAnchor, constant: 8).isActive = true
        textLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor).isActive = true
        // textLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: 16).isActive = true
    }
    
    override func viewDidLoad(){
        super.viewDidLoad()
        
        setEmptyStatisticsImg()
        setText()
        setScreenTitle()
        
    }
}
