import UIKit
import Combine

struct User: Decodable {
    let name: String
}

class CombineLabsViewController: UIViewController {

    @IBOutlet weak var myTextField: UITextField!
    @IBOutlet weak var myLabel: UILabel!
    @IBOutlet weak var myButton: UIButton!
    
    var cancellables = Set<AnyCancellable>()
    
    let buttonTapSubject = PassthroughSubject<Void, Never>()

    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupTask1Operators()
        setupTask2AssignSubscriber()
    }
    
    func setupTask1Operators() {
        print("--- Starting Operators Labs ---")
        
        [1, 2, 3].publisher
            .map { $0 * 10 }
            .sink { print("Map Result: \($0)") }
            .store(in: &cancellables)
        
        [10, 15, 20, 25].publisher
            .filter { $0 % 2 == 0 }
            .sink { print("Filter Result (Even): \($0)") }
            .store(in: &cancellables)
        
        [1, 2, 3, 4, 5].publisher
            .reduce(0, +)
            .sink { print("Reduce Result (Sum): \($0)") }
            .store(in: &cancellables)
        
        [50, 100, 20].publisher
            .max()
            .sink { print("Max Result: \($0)") }
            .store(in: &cancellables)
        
        let errorPublisher = Fail<Int, Error>(error: URLError(.badServerResponse))
        errorPublisher
            .catch { _ in Just(-1) }
            .sink { print("Catch Result (Default Value): \($0)") }
            .store(in: &cancellables)
        
        Just("This message was delayed for 1 second")
            .delay(for: .seconds(1), scheduler: RunLoop.main)
            .sink { print("Delay Result: \($0)") }
            .store(in: &cancellables)
        
        let jsonString = """
        {"name": "Omar"}
        """
        let jsonData = jsonString.data(using: .utf8)!
        
        Just(jsonData)
            .decode(type: User.self, decoder: JSONDecoder())
            .catch { _ in Empty<User, Never>() }
            .sink { print("Decode Result (Name): \($0.name)") }
            .store(in: &cancellables)
    }

    func setupTask2AssignSubscriber() {
        myButton.addTarget(self, action: #selector(buttonTapped), for: .touchUpInside)
        
        buttonTapSubject
            .map { [weak self] _ in
                return self?.myTextField.text ?? ""
            }
            .assign(to: \.text, on: myLabel)
            .store(in: &cancellables)
    }
    
    @objc func buttonTapped() {
        buttonTapSubject.send()
    }
}
