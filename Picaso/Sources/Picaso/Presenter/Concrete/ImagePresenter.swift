import SwiftUI

enum ImagePresenter: Presenter {
  static func render(for responder: Service) -> Content {
    Content(for: responder)
  }
  
  struct Content: View {
    @State var service: Service
    
    init(for responder: Service) {
      _service = .init(wrappedValue: responder)
    }

    var body: some View {
      Image(systemName: service.uiModel.iconName)
    }
  }
  
  struct DataModel: DecodableModel {
    var id: String
    let order: Int
    let name: String
    let form: Form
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
    
    func perform(state: Form.State) {
      Task { [unowned uiModel] in
        await uiModel.set(state: state)
      }
    }
  }
    
  @Observable final class UIModel: ObservableObject, @unchecked Sendable {
    var iconName: String
    let form: Form
    
    init(iconName: String, form: Form) {
      self.iconName = iconName
      self.form = form
    }
    
    static func map(_ dataModel: DataModel) -> UIModel {
      UIModel(iconName: dataModel.name, form: dataModel.form)
    }
    
    func set(state: Form.State) async {
      iconName = self.form.value(for: state)
    }
  }
}
