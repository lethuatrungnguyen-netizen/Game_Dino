class PlayerState {
  double y;
  double vy;
  bool grounded;

  bool isFlying;
  double flightLeft;

  bool isForm3;
  double form3Left;

  int hp;
  double hitCooldown;
  int score;

  PlayerState({
    required this.y,
    this.vy = 0,
    this.grounded = true,
    this.isFlying = false,
    this.flightLeft = 0,
    this.isForm3 = false,
    this.form3Left = 0,
    this.hp = 50,
    this.hitCooldown = 0,
    this.score = 0,
  });
}
