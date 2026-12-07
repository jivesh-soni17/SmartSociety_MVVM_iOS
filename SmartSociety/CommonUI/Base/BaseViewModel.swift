import Foundation

enum ViewState: Equatable {
    case idle
    case loading
    case success
    case error(String)
    case empty
    
    static func == (lhs: ViewState, rhs: ViewState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle), (.loading, .loading), (.success, .success), (.empty, .empty):
            return true
        case (.error(let a), .error(let b)):
            return a == b
        default:
            return false
        }
    }
}

protocol BaseViewModelProtocol: AnyObject {
    var state: ViewState { get }
    var onStateChange: ((ViewState) -> Void)? { get set }
}

class BaseViewModel: BaseViewModelProtocol {
    var state: ViewState = .idle {
        didSet {
            DispatchQueue.main.async {
                self.onStateChange?(self.state)
            }
        }
    }
    
    var onStateChange: ((ViewState) -> Void)?
    
    func setState(_ newState: ViewState) {
        self.state = newState
    }
}
