import Foundation

let args = CommandLine.arguments
for name in search(Array(args.dropFirst(2)), query: args[1]) {
    print(name)
}
