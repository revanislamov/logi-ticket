/// Tapşırığın vəziyyəti. Axın: yeni → yolda → işdə → bitdi / qaldı.
enum TaskStatus {
  /// Tapşırıq verilib, icraçı hələ çıxmayıb.
  fresh,

  /// "Ofisdən çıxdım" basılıb.
  onWay,

  /// "Başladım" basılıb.
  inProgress,

  /// İş bitib, qeyd yazılıb.
  done,

  /// İş dayanıb, səbəb yazılıb.
  blocked,
}
