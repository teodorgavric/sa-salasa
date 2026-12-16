// Privremeni jedinstveni id-jevi do povezivanja sa bazom (KT3).
// Zasnovani su na vremenu, ali se nikad ne ponavljaju, ni kad se dva
// zapisa naprave u istom trenutku.
class IdGenerator {
  static int _last = 0;

  static String next(String prefix) {
    final now = DateTime.now().microsecondsSinceEpoch;
    _last = now > _last ? now : _last + 1;
    return '$prefix$_last';
  }
}
