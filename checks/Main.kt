fun main(args: Array<String>) {
    search(args.drop(1), args.first()).forEach(::println)
}
