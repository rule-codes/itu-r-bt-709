extension ITU.R.BT.`709` {
    @frozen public struct Signal: Sendable, Hashable {
        public let luma: Double
        public let blue: Double
        public let red: Double

        public init(red r: Double, green g: Double, blue b: Double) {
            let kr = ITU.R.BT.`709`.kr
            let kb = ITU.R.BT.`709`.kb
            let y = kr * r + (1 - kr - kb) * g + kb * b
            self.luma = y
            self.blue = (b - y) / (2 * (1 - kb))
            self.red = (r - y) / (2 * (1 - kr))
        }
    }
}

extension ITU.R.BT.`709`.Signal {
    public func quantised(depth: ITU.R.BT.`709`.Depth = .eight, range: ITU.R.BT.`709`.Range = .narrow) -> ITU.R.BT.`709`.Code {
        let bits = depth == .eight ? 8 : 10
        let scale = Double(1 << (bits - 8))
        let top = Double((1 << bits) - 1)
        func code(_ value: Double) -> UInt16 { UInt16(max(0, min(top, value.rounded()))) }
        if range == .full {
            return ITU.R.BT.`709`.Code(
                luma: code(top * luma),
                blue: code(top * blue + Double(1 << (bits - 1))),
                red: code(top * red + Double(1 << (bits - 1)))
            )
        }
        return ITU.R.BT.`709`.Code(
            luma: code((219 * luma + 16) * scale),
            blue: code((224 * blue + 128) * scale),
            red: code((224 * red + 128) * scale)
        )
    }
}
