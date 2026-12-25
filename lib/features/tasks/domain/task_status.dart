/// Tapşırığın vəziyyəti. Axın: yeni → yolda → işdə → bitdi / bitmədi.
enum TaskStatus {
  fresh,
  onWay,
  inProgress,
  done,

  /// İş bitməyib, səbəb yazılıb. Rəhbər yenidən təyin edir.
  blocked,
}
