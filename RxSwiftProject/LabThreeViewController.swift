
import UIKit
import RxSwift
import RxCocoa

class LabThreeViewController: UIViewController {

        @IBOutlet weak var myTableView: UITableView!
        
        let disposeBag = DisposeBag()
        
        var usersData = ["omar amer", "ali amer", "Ahmed amer"]
        let usersSubject = PublishSubject<[String]>()

        override func viewDidLoad() {
            super.viewDidLoad()
            
            myTableView.register(UITableViewCell.self, forCellReuseIdentifier: "Cell")
            myTableView.allowsSelection = false
            myTableView.isEditing = false
            
            testLab1_CombineLatest()
            
             setupLab2_Way1_NormalObservable()
//            setupLab2_Way2_PublishSubject()
            
            testLab3_ReplaySubject()
        }
        
        func testLab1_CombineLatest() {
            print("--- 1: CombineLatest ---")
            
            let emailSubject = PublishSubject<String>()
            let passwordSubject = PublishSubject<String>()
            
            Observable.combineLatest(emailSubject, passwordSubject) { email, password in
                return " Email: \(email) | Password: \(password)"
            }
            .subscribe(onNext: { combinedResult in
                print(combinedResult)
            })
            .disposed(by: disposeBag)
            
            emailSubject.onNext("omar@test.com")
            passwordSubject.onNext("123")
            passwordSubject.onNext("123456")
        }
        
        func setupLab2_Way1_NormalObservable() {
            print("--- بدء Lab 2: Way 1 (Normal Observable) ---")
            
            let observable = Observable<[String]>.create { observer in
                let initialData = ["omar amer", "ali amer", "Ahmed amer"]
                observer.onNext(initialData)
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                    let expandedData = ["omar amer", "ali amer", "Ahmed amer", "Ali Gamal"]
                    observer.onNext(expandedData)
                }
                return Disposables.create()
            }
            
            observable
                .bind(to: myTableView.rx.items(cellIdentifier: "Cell")) { index, element, cell in
                    cell.textLabel?.text = element
                }
                .disposed(by: disposeBag)
                
        }
        
        func setupLab2_Way2_PublishSubject() {
            print("--- بدء Lab 2: Way 2 (PublishSubject) ---")
            
            usersSubject
                .bind(to: myTableView.rx.items(cellIdentifier: "Cell")) { index, element, cell in
                    cell.textLabel?.text = element
                }
                .disposed(by: disposeBag)
            
            usersSubject.onNext(usersData)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in
                guard let self = self else { return }
                self.usersData.append("Ali Gamal")
                self.usersSubject.onNext(self.usersData)
            }
            
            myTableView.rx.itemDeleted
                .subscribe(onNext: { [weak self] indexPath in
                    guard let self = self else { return }
                    
                    self.usersData.remove(at: indexPath.row)
                    
                    self.usersSubject.onNext(self.usersData)
                    print("تم الحذف بنجاح!")
                })
                .disposed(by: disposeBag)
        }
        
        func testLab3_ReplaySubject() {
            print("--- بدء Lab 3: ReplaySubject ---")
            
            let replaySubject = ReplaySubject<String>.create(bufferSize: 2)
            
            replaySubject.onNext("Search 1")
            replaySubject.onNext("Search 2")
            replaySubject.onNext("Search 3")
            
            print("-> مشترك جديد سيشترك الآن...")
            
            replaySubject
                .subscribe(onNext: { value in
                    print("المشترك استقبل من التاريخ: \(value)")
                })
                .disposed(by: disposeBag)
                
            replaySubject.onNext("Search 4")
        }
}
