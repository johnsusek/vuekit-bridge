import AppKit

class AnyDelegate: JSDelegate, NSToolbarDelegate {
  func createBlock1(_ selector: String) -> @convention(block) (AnyDelegate, Any) -> Any {
    return { (p: AnyDelegate, p0: Any) -> Any in
      return {
        (a0: Any) in
        let res = try! self.handleDelegateInJS(selector, [p0]) as Any
        return res
      }(p0)
    }
  }

  func createBlock3(_ selector: String) -> @convention(block) (AnyDelegate, Any, Any, Any) -> Any {
    return { (p: AnyDelegate, p0: Any, p1: Any, p2: Any) -> Any in
      let res = try? self.handleDelegateInJS(selector, [p1, p2]) as Any?
      return res
    }
  }

  func countOccurences(_ stringToSearch: String, _ stringToFind: String) -> Int {
    return NSMutableString(string: stringToSearch).replaceOccurrences(of: stringToFind, with: stringToFind, options: NSString.CompareOptions.literal, range: NSMakeRange(0, stringToSearch.count))
  }

  func implementHooks(_ protocolName: String) {
    guard let hookProtocol = NSProtocolFromString(protocolName) else { return }
    var methodCount: UInt32 = 0
    let methods = protocol_copyMethodDescriptionList(hookProtocol.self, false, true, &methodCount)

    if (methods == nil) {
      NSLog("[bridge:anydelegate] Couldn't get method list for protocol: \(protocolName)");
      return;
    }

    for i in 0...methodCount {
      let hookMethod = methods![Int(i)]
      guard let methodSelector = hookMethod.name else { continue }
      guard let methodTypes = hookMethod.types else { continue }
      let types = String.init(cString: methodTypes)
      let selector = NSStringFromSelector(methodSelector)
      let numParams = countOccurences(selector, ":")

      NSLog("[bridge:anydelegate] class_addMethod: \(methodSelector) \(types) \(numParams)")

      switch numParams {
      case 1:
        let block = createBlock1(selector)
        let imp = imp_implementationWithBlock(block)
        class_addMethod(AnyDelegate.self, methodSelector, imp, types)
      case 3:
        let block = createBlock3(selector)
        let imp = imp_implementationWithBlock(block)
        class_addMethod(AnyDelegate.self, methodSelector, imp, types)
      default:
        NSLog("[bridge:anydelegate] No block for: \(methodSelector) \(types) \(numParams)")
      }
    }

    free(methods)
  }

  var vn = ""
  override var viewName: String { return vn }

  init(node: VueKitNode, _ protoName: String, _ viewName: String) {
    super.init(node: node);
    vn = viewName

    implementHooks(protoName);
  }

}
