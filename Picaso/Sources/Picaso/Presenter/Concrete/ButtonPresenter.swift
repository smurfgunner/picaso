import SwiftUI

enum ButtonPresenter: Presenter {
  static func render(for responder: Service) -> Content {
    Content(for: responder)
  }
  
  struct Content: View {
    @State var service: Service
    
    init(for responder: Service) {
      _service = .init(wrappedValue: responder)
    }

    var body: some View {
      Button {
        service.buttonTapped()
      } label: {
        Text(service.uiModel.title)
      }
    }
  }
  
  struct DataModel: DecodableModel {
    var id: String
    let order: Int
    let title: String
    let actions: Actions
    
    struct Actions: Decodable {
      let log: String
      let tap: Tap
    }
    
    struct Tap: Decodable {
      let given: [String]
      let when: [String: Form.State]
      let then: [String: Form.State]
    }
  }
  
  final class Service: @preconcurrency ResponderService, @unchecked Sendable {
    let dataModel: DataModel
    var uiModel: UIModel
    weak var next: Responder?
    
    init(dataModel: DataModel, nextResponder: Responder? = nil) {
      self.dataModel = dataModel
      uiModel = .map(dataModel)
      next = nextResponder
    }

    func perform(state: Form.State) {}
    
    @MainActor func buttonTapped() {
      let givenIds = uiModel.actions.tap.given
      let performatives = uiModel.actions.tap.then
      for id in givenIds {
        if let responder = next?.findResponder(with: id) as? ResponderService,
           let action = performatives[id] {
          responder.perform(state: action)
        }
      }
    }
  }
    
  @Observable final class UIModel: ObservableObject, @unchecked Sendable {
    var title: String
    let actions: DataModel.Actions
    
    init(title: String, actions: DataModel.Actions) {
      self.title = title
      self.actions = actions
    }
    
    static func map(_ dataModel: DataModel) -> UIModel {
      UIModel(title: dataModel.title, actions: dataModel.actions)
    }
  }
}
