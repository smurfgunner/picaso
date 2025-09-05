import SwiftUI

protocol Presenter {
  associatedtype DataModel: DecodableModel
  associatedtype Content: View
  associatedtype Service: Responder
  associatedtype UIModel: ObservableObject
  
  
  @MainActor static func render(for responder: Service) -> Content
}

protocol DecodableModel: Decodable, Identifiable, Sendable {
  var id: String { get }
  var order: Int { get }
}

public protocol Responder: AnyObject, Sendable {
  var next: Responder? { get set }
  func findResponder(with id: String) -> Responder?
}

public protocol ResponderService: ObservableObject, Responder {
  associatedtype DataModel: Identifiable & Decodable
  associatedtype UIModel: ObservableObject
  
  var dataModel: DataModel { get }
  var uiModel: UIModel { get set }
  
  init(dataModel: DataModel, nextResponder: Responder?)
  
  @MainActor func perform(state: Form.State)
}

extension Responder where Self: ResponderService {
  func findResponder(with id: String) -> Responder? {
    guard matching(id: id) else {
      return next?.findResponder(with: id)
    }
    devlog("|-|", self.dataModel.id)
    return self
  }
}

extension ResponderService {
  func matching(id: String) -> Bool {
    guard let responderId = dataModel.id as? String else { fatalError("Responder dataModel must conform to Identifiable and have String id") }
    return responderId == id
  }
}
