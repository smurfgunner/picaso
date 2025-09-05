// The Swift Programming Language
// https://docs.swift.org/swift-book

import SwiftUI

public struct Picaso: View {
  public let service: Service = .init(responders: [:])
  let model: Model
  
  public init(model: Model) {
    self.model = model
    self.model.body.responder = service
  }
  
  public var body: some View {
    VStackPresenter.render(for: VStackPresenter.Service(dataModel: model.body, nextResponder: service))
  }
  
  public struct Model: Decodable {
    let body: NestedContainer
    
    enum CodingKeys: String, CodingKey {
      case body = "body"
    }
    
    public init(from decoder: any Decoder) throws {
      let container: KeyedDecodingContainer<Picaso.Model.CodingKeys> = try decoder.container(keyedBy: Picaso.Model.CodingKeys.self)
      self.body = try container.decode(NestedContainer.self, forKey: Picaso.Model.CodingKeys.body)
    }
  }
  
  public final class Service: Responder, @unchecked Sendable {
    public weak var next: Responder? = nil
    var responders: [String: Responder]
    
    init(responders: [String: Responder]) {
      self.responders = responders
    }
    
    public func findResponder(with id: String) -> Responder? {
      let responder = responders[id]
      devlog("<> found responder:", responder)
      return responder
    }
  }
}
