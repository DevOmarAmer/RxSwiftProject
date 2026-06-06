import UIKit
import RxSwift
import RxCocoa

class ViewController: UIViewController {

    @IBOutlet weak var mySwitch: UISwitch!
    
    
    @IBOutlet weak var resultLabel: UILabel!
        @IBOutlet weak var heavyTaskButton: UIButton!
        @IBOutlet weak var debounceButton: UIButton!
        @IBOutlet weak var throttleButton: UIButton!
        @IBOutlet weak var operatorsButton: UIButton!
    
    
    let disposeBag = DisposeBag()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupObservable()
        setupSwitchBinding()
        
        
        setupHeavyTaskBinding()
        setupThrottlingBindings()
        setupOperatorsBinding()
    }

    func setupObservable() {
        let numberObservable = Observable.of(1, 2, 3)

        numberObservable.subscribe { event in
            switch event {
            case .next(let value):
                print("Value received: \(value)")
            case .error(let error):
                print("Error occurred: \(error)")
            case .completed:
                print("Observable is completed!")
            }
        }
        .disposed(by: disposeBag)
    }
    
    func setupSwitchBinding() {
        mySwitch.rx.isOn
            .subscribe(onNext: { [weak self] isOn in
                if isOn {
                    print("Switch is ON")
                    self?.view.backgroundColor = .systemYellow
                } else {
                    print("Switch is OFF")
                    self?.view.backgroundColor = .darkGray
                }
            })
            .disposed(by: disposeBag)
    }
    
    
    
    
    
    func setupHeavyTaskBinding() {
            heavyTaskButton.rx.tap
                .do(onNext: { [weak self] in
                    self?.resultLabel.text = "جاري الحساب في الخلفية..."
                })
                .observeOn(ConcurrentDispatchQueueScheduler(qos: .background))
                .map { [weak self] _ -> [Double] in
                    return self?.getLargeArray() ?? []
                }
                .map { array -> String in
                    guard let firstElement = array.first else { return "Array is empty" }
                    let count = array.count
                    let sum = array.reduce(0, +)
                    return "First: \(firstElement)\nCount: \(count)\nSum: \(sum)"
                }
                .observeOn(MainScheduler.instance)
                .subscribe(onNext: { [weak self] textValue in
                    self?.resultLabel.text = textValue
                })
                .disposed(by: disposeBag)
        }

        func getLargeArray() -> [Double] {
            var array: [Double] = []
            for i in 0...1000000 {
                array.append(Double(i))
            }
            return array
        }

        func setupThrottlingBindings() {
            debounceButton.rx.tap
                .debounce(.seconds(1), scheduler: MainScheduler.instance)
                .subscribe(onNext: {
                    print(" Debounce: تم تسجيل الضغطة بعد التوقف لمدة ثانية")
                })
                .disposed(by: disposeBag)
            
            throttleButton.rx.tap
                .throttle(.seconds(2), latest: false, scheduler: MainScheduler.instance)
                .subscribe(onNext: {
                    print(" Throttle: تم تسجيل الضغطة (التالية ستكون بعد 2 ثانية كحد أدنى)")
                })
                .disposed(by: disposeBag)
        }

        func setupOperatorsBinding() {
            operatorsButton.rx.tap
                .subscribe(onNext: {
                    print("--- بدء تنفيذ الـ Operators ---")
                    
                    let observable = Observable.of(1, 2, 3, 4, 5, 6, 7, 8, 9, 10)
                    
                    _ = observable
                        .map { $0 * 5 }
                        .filter { $0 % 2 == 0 }
                        .skip(2)
                        .take(10)
                        .subscribe(onNext: { value in
                            print(value)
                        })
                })
                .disposed(by: disposeBag)
        }
}
