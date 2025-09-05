import SwiftUI

enum ViewElement: DecodableModel, Comparable {
  var id: String { dataModel.id }
  var order: Int { dataModel.order }
  
  case vstack(VStackPresenter.Service)
  case text(TextPresenter.Service)
  case button(ButtonPresenter.Service)
  case image(ImagePresenter.Service)
  
  @MainActor var content: some View {
    Group {
      switch self {
      case .vstack(let service):
        VStackPresenter.render(for: service)
      case .text(let service):
        TextPresenter.render(for: service)
      case .image(let service):
        ImagePresenter.render(for: service)
      case .button(let service):
        ButtonPresenter.render(for: service)
      }
    }
  }
  
  var dataModel: DecodableModel {
    switch self {
    case .vstack(let service): return service.dataModel
    case .text(let service): return service.dataModel
    case .image(let service): return service.dataModel
    case .button(let service): return service.dataModel
    }
  }
  
  func register(nextResponder: Picaso.Service?) {
    let responder: Responder
    switch self {
    case .vstack(let service):
      responder = service
    case .text(let service):
      responder = service
    case .image(let service):
      responder = service
    case .button(let service):
      responder = service
    }
    responder.next = nextResponder
    nextResponder?.responders[dataModel.id] = responder
  }
  
  // Define coding keys for the enum
  enum CodingKeys: String, CodingKey {
    case vstack
    case text
    case button
    case image
  }
  
  // Custom decoding to handle the dynamic types
  init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    
    if let textModel = try? container.decode(TextPresenter.DataModel.self, forKey: .text) {
      let service = TextPresenter.Service(dataModel: textModel)
      self = .text(service)
    } else if let imageModel = try? container.decode(ImagePresenter.DataModel.self, forKey: .image) {
      let service = ImagePresenter.Service(dataModel: imageModel)
      self = .image(service)
    } else if let buttonModel = try? container.decode(ButtonPresenter.DataModel.self, forKey: .button) {
      let service = ButtonPresenter.Service(dataModel: buttonModel)
      self = .button(service)
    } else if let vstackModel = try? container.decode(VStackPresenter.DataModel.self, forKey: .vstack) {
      let service = VStackPresenter.Service(dataModel: vstackModel)
      self = .vstack(service)
    } else {
      throw DecodingError.dataCorruptedError(
        forKey: .text,
        in: container,
        debugDescription: "Unknown object type in vstack"
      )
    }
  }
  
  static func < (lhs: Self, rhs: Self) -> Bool {
    lhs.order < rhs.order
  }
  
  static func == (lhs: Self, rhs: Self) -> Bool {
    lhs.id == rhs.id
  }
}
