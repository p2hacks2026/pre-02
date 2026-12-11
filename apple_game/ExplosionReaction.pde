PImage[] explosionFrames = new PImage[10];
int explosionFrameIndex = 0;
int lastExplosionFrameTime = 0;
boolean isExplosionAnimationPlaying = false;
boolean isExplosionCommandComplete = false;
final int EXPLOSION_FRAME_DURATION_MS = 80;
final float EXPLOSION_FRAME_OFFSET_X = 0.0732375;
final float EXPLOSION_FRAME_OFFSET_Y = 0.2142875;

void loadExplosionAssets() {
  for (int i = 0; i < explosionFrames.length; i++) {
    String framePath = "explosion_annimation/explosion" + (i + 1) + ".PNG";
    explosionFrames[i] = loadRequiredImage(framePath);
  }
}

void startExplosionAnimation() {
  explosionFrameIndex = 0;
  lastExplosionFrameTime = millis();
  isExplosionAnimationPlaying = true;
  isExplosionCommandComplete = false;
  appleIsVisible = false;
  isGameInputLocked = true;
}

void drawExplosionAnimation() {
  image(
    explosionFrames[explosionFrameIndex],
    appleCenterX + EXPLOSION_FRAME_OFFSET_X,
    appleCenterY + EXPLOSION_FRAME_OFFSET_Y,
    GAME_APPLE_WIDTH * 0.7938,
    GAME_APPLE_WIDTH * 0.7938
  );

  if (millis() - lastExplosionFrameTime >= EXPLOSION_FRAME_DURATION_MS) {
    lastExplosionFrameTime = millis();
    explosionFrameIndex++;
    if (explosionFrameIndex >= explosionFrames.length) {
      isExplosionAnimationPlaying = false;
      isExplosionCommandComplete = true;
      isGameInputLocked = false;
    }
  }
}

void resetExplosionAnimation() {
  explosionFrameIndex = 0;
  lastExplosionFrameTime = 0;
  isExplosionAnimationPlaying = false;
  isExplosionCommandComplete = false;
}
