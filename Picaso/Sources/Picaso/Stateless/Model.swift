import Foundation

final class NestedContainer: DecodableModel, @unchecked Sendable {
  let id: String
  let order: Int
  let views: [ViewElement]
  
  var responder: Picaso.Service? {
    didSet {
      for view in views {
        view.register(nextResponder: responder)
      }
    }
  }
  
  // Custom decoding for VStackModel
  init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    let nestedContainer = try container.nestedContainer(keyedBy: CodingKeys.self, forKey: .vstack)
    id = try nestedContainer.decode(String.self, forKey: .id)
    order = try nestedContainer.decode(Int.self, forKey: .order)
    
    // Decode all possible objects in the vstack
    var views: [ViewElement] = []
    
    for key in CodingKeys.allCases.drop(while: { $0 == .order }) {
      if let component = try? key.model(for: nestedContainer) {
        views.append(component)
      }
    }
    
    views.sort()
    self.views = views
  }
  
  private enum CodingKeys: String, CodingKey, CaseIterable {
    case id
    case order
    
    case vstack
    case text
    case button
    case image
    
    func model(for data: KeyedDecodingContainer<Self>) throws -> ViewElement? {
      switch self {
      case .id: return nil
      case .order: return nil
      case .vstack:
        let element = try data.decode(VStackPresenter.DataModel.self, forKey: .vstack)
        let service = VStackPresenter.Service(dataModel: element)
        return .vstack(service)
      case .text:
        let element = try data.decode(TextPresenter.DataModel.self, forKey: .text)
        let service = TextPresenter.Service(dataModel: element)
        return .text(service)
      case .button:
        let element = try data.decode(ButtonPresenter.DataModel.self, forKey: .button)
        let service = ButtonPresenter.Service(dataModel: element)
        return .button(service)
      case .image:
        let element = try data.decode(ImagePresenter.DataModel.self, forKey: .image)
        let service = ImagePresenter.Service(dataModel: element)
        return .image(service)
      }
    }
  }
}
