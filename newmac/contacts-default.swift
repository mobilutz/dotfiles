// Prints the default Contacts account as "<type>\t<name>", e.g. "cardDAV\tFastmail".
// Asks for Contacts access the first time (macOS prompt for the terminal app).
import Contacts
import Foundation

let store = CNContactStore()
let sema = DispatchSemaphore(value: 0)
var granted = false
store.requestAccess(for: .contacts) { ok, _ in granted = ok; sema.signal() }
sema.wait()
guard granted else { FileHandle.standardError.write("no Contacts access\n".data(using: .utf8)!); exit(2) }

let id = store.defaultContainerIdentifier()
let containers = (try? store.containers(matching: nil)) ?? []
guard let c = containers.first(where: { $0.identifier == id }) else { exit(1) }
let type: String
switch c.type {
case .cardDAV: type = "cardDAV"
case .exchange: type = "exchange"
case .local: type = "local"
default: type = "other"
}
print("\(type)\t\(c.name)")
