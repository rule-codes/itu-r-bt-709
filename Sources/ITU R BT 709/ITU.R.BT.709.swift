public import ITU_R_BT

extension ITU.R.BT {
    @frozen public enum `709`: ITU.R.BT.System {}
}

extension ITU.R.BT.`709` {
    public static let weights = ITU.R.BT.Weights(red: 2126, green: 7152, blue: 722)
}
