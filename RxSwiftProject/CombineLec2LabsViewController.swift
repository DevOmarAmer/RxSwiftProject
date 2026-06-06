import UIKit
import Combine

class CombineLec2LabsViewController: UIViewController {

    @IBOutlet weak var lab1Label: UILabel!
    @IBOutlet weak var lab2Label: UILabel!
    
    var cancellables = Set<AnyCancellable>()

    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupLab1()
        setupLab2()
    }
    
    func setupLab1() {
        Just("Hello MAD 46.")
            .subscribe(on: DispatchQueue.global(qos: .background))
            .receive(on: DispatchQueue.main)
            .sink { [weak self] text in
                self?.lab1Label.text = text
            }
            .store(in: &cancellables)
    }
    
    func setupLab2() {
        let numbers = [1, 2, 3, 4, 5]
        
        numbers.publisher
            .flatMap(maxPublishers: .max(1)) { value -> AnyPublisher<Int, Never> in
                
                let delayTime = (value == 1) ? 0 : (value - 1)
                
                return Just(value)
                    .delay(for: .seconds(delayTime), scheduler: RunLoop.main)
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] value in
                self?.lab2Label.text = "\(value)"
                print("Displayed: \(value)")
            }
            .store(in: &cancellables)
    }
}
