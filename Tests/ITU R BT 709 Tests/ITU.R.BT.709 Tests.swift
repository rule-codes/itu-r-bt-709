import ITU_R_BT_709
import Testing

@Suite struct `ITU.R.BT.709 Tests` {
    static func code(_ r: Double, _ g: Double, _ b: Double, depth: ITU.R.BT.`709`.Depth = .eight) -> ITU.R.BT.`709`.Code {
        ITU.R.BT.`709`.Signal(red: r, green: g, blue: b).quantised(depth: depth)
    }

    @Test func `luma is 0.2126 red, 0.7152 green and 0.0722 blue`() {
        #expect(ITU.R.BT.`709`.weights == ITU.R.BT.Weights(red: 2126, green: 7152, blue: 722))
        #expect(ITU.R.BT.`709`.kr == 0.2126)
        #expect(ITU.R.BT.`709`.kb == 0.0722)
    }

    @Test func `white, black and the primaries take the code values of BT.709's luma and colour difference equations`() {
        #expect(Self.code(1, 1, 1) == ITU.R.BT.`709`.Code(luma: 235, blue: 128, red: 128))
        #expect(Self.code(0, 0, 0) == ITU.R.BT.`709`.Code(luma: 16, blue: 128, red: 128))
        #expect(Self.code(1, 0, 0) == ITU.R.BT.`709`.Code(luma: 63, blue: 102, red: 240))
        #expect(Self.code(0, 1, 0) == ITU.R.BT.`709`.Code(luma: 173, blue: 42, red: 26))
        #expect(Self.code(0, 0, 1) == ITU.R.BT.`709`.Code(luma: 32, blue: 240, red: 118))
    }

    @Test func `ten-bit limited range spans 64 to 940 for luma and 64 to 960 for chroma`() {
        #expect(Self.code(1, 1, 1, depth: .ten) == ITU.R.BT.`709`.Code(luma: 940, blue: 512, red: 512))
        #expect(Self.code(0, 0, 0, depth: .ten).luma == 64)
        #expect(Self.code(0, 0, 1, depth: .ten).blue == 960)
    }

    @Test func `full range uses every code value`() {
        #expect(ITU.R.BT.`709`.Signal(red: 1, green: 1, blue: 1).quantised(range: .full) == ITU.R.BT.`709`.Code(luma: 255, blue: 128, red: 128))
        #expect(ITU.R.BT.`709`.Signal(red: 0, green: 0, blue: 0).quantised(range: .full).luma == 0)
    }

    @Test func `Signal applies no transfer function, so grey R′G′B′ of 0.5 has luma 0.5`() {
        #expect(abs(ITU.R.BT.`709`.Signal(red: 0.5, green: 0.5, blue: 0.5).luma - 0.5) < 1e-12)
    }

    @Test func `luma weighs red by kr, blue by kb and green by the rest, and Cb and Cr span -0.5 to 0.5`() {
        let kr = ITU.R.BT.`709`.kr
        let kb = ITU.R.BT.`709`.kb
        #expect(abs(ITU.R.BT.`709`.Signal(red: 1, green: 0, blue: 0).luma - kr) < 1e-12)
        #expect(abs(ITU.R.BT.`709`.Signal(red: 0, green: 0, blue: 1).luma - kb) < 1e-12)
        #expect(abs(ITU.R.BT.`709`.Signal(red: 0, green: 1, blue: 0).luma - (1 - kr - kb)) < 1e-12)
        #expect(abs(ITU.R.BT.`709`.Signal(red: 0, green: 0, blue: 1).blue - 0.5) < 1e-12)
        #expect(abs(ITU.R.BT.`709`.Signal(red: 1, green: 1, blue: 0).blue + 0.5) < 1e-12)
        #expect(abs(ITU.R.BT.`709`.Signal(red: 1, green: 0, blue: 0).red - 0.5) < 1e-12)
        #expect(abs(ITU.R.BT.`709`.Signal(red: 0, green: 1, blue: 1).red + 0.5) < 1e-12)
    }

    @Test func `eight-bit narrow range spans 16 to 235 for luma and 16 to 240 for chroma, with 128 as zero chroma`() {
        #expect(Self.code(1, 1, 0).blue == 16)
        #expect(Self.code(0, 1, 1).red == 16)
        #expect(Self.code(0, 0, 1).blue == 240)
        #expect(Self.code(1, 0, 0).red == 240)
        #expect(Self.code(0.5, 0.5, 0.5) == ITU.R.BT.`709`.Code(luma: 126, blue: 128, red: 128))
    }

    @Test func `kr and kb are the luminance shares of the primaries at the reference white`() {
        typealias Chromaticity = ITU.R.BT.`709`.Chromaticity
        func tristimulus(_ c: Chromaticity) -> [Double] { [c.x / c.y, 1, (1 - c.x - c.y) / c.y] }
        func determinant(_ a: [Double], _ b: [Double], _ c: [Double]) -> Double {
            a[0] * (b[1] * c[2] - b[2] * c[1]) - b[0] * (a[1] * c[2] - a[2] * c[1]) + c[0] * (a[1] * b[2] - a[2] * b[1])
        }
        let red = tristimulus(.red)
        let green = tristimulus(.green)
        let blue = tristimulus(.blue)
        let white = tristimulus(.white)
        let whole = determinant(red, green, blue)
        #expect(abs(determinant(white, green, blue) / whole - ITU.R.BT.`709`.kr) < 5e-5)
        #expect(abs(determinant(red, green, white) / whole - ITU.R.BT.`709`.kb) < 5e-5)
    }
}
