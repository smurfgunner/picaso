import SwiftUI

enum VStackPresenter: Presenter {
  static func render(for responder: Service) -> Content {
    Content(for: responder)
  }
  
  struct Content: View {
    @State var service: Service
    
    init(for responder: Service) {
      _service = .init(wrappedValue: responder)
    }

    var body: some View {
      VStack {
        ForEach(service.uiModel.views) { component in
          component.content
            .padding()
        }
      }
    }
  }
  
  typealias DataModel = NestedContainer
  
  final class Service: @preconcurrency ResponderService, @unchecked Sendable {
    let dataModel: DataModel
    var uiModel: UIModel
    weak var next: Responder?
    
    init(dataModel: DataModel, nextResponder: Responder? = nil) {
      self.dataModel = dataModel
      uiModel = .map(dataModel)
      next = nextResponder
    }

    func perform(state: Form.State) {
      
    }
  }
    
  @Observable final class UIModel: ObservableObject, @unchecked Sendable {
    var views: [ViewElement]
    
    init(views: [ViewElement]) {
      self.views = views
    }
    
    static func map(_ dataModel: DataModel) -> UIModel {
      UIModel(views: dataModel.views)
    }
  }
}
