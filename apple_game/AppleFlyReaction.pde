PImage[] appleFlyFrames = new PImage[5];
PImage[] appleFlyCycleFrames = new PImage[3];
int appleFlyFrameIndex = 0;
int lastAppleFlyFrameTime = 0;
int lastAppleFlyPositionTime = 0;
float appleFlyStartY = 0;
boolean isAppleFlyLooping = false;
boolean isAppleFlyAnimationPlaying = false;
boolean isAppleFlyAnimationComplete = false;
final int APPLE_FLY_FRAME_DURATION_MS = 80;
final float APPLE_FLY_SPEED = 240;
final float APPLE_FLY_FRAME_SIZE = 852;
final float APPLE_FLY_FRAME_OFFSET_X = -12;
final float APPLE_FLY_FRAME_OFFSET_Y = 48;

void loadAppleFlyAssets() {
  for (int i = 0; i < appleFlyFrames.length; i++) {
    appleFlyFrames[i] = loadRequiredImage("fly/fly" + (i + 1) + ".PNG");
  }
  appleFlyCycleFrames[0] = loadRequiredImage("fly/fly down.PNG");
  appleFlyCycleFrames[1] = loadRequiredImage("fly/fly middle.PNG");
  appleFlyCycleFrames[2] = loadRequiredImage("fly/fly up.PNG");
}

void startAppleFlyAnimation() {
  appleFlyFrameIndex = 0;
  lastAppleFlyFrameTime = millis();
  lastAppleFlyPositionTime = millis();
  appleFlyStartY = appleCenterY;
  isAppleFlyLooping = false;
  isAppleFlyAnimationPlaying = true;
  isAppleFlyAnimationComplete = false;
}

void drawAppleFlyAnimation() {
  int now = millis();
  if (now - lastAppleFlyFrameTime >= APPLE_FLY_FRAME_DURATION_MS) {
    lastAppleFlyFrameTime = now;
    appleFlyFrameIndex++;
    int frameCount = isAppleFlyLooping ? appleFlyCycleFrames.length : appleFlyFrames.length;
    if (appleFlyFrameIndex >= frameCount) {
      if (isAppleFlyLooping) {
        appleFlyFrameIndex = 0;
      } else {
        isAppleFlyLooping = true;
        appleFlyFrameIndex = 0;
        lastAppleFlyPositionTime = now;
      }
    }
  }

  PImage frame = isAppleFlyLooping
    ? appleFlyCycleFrames[appleFlyFrameIndex]
    : appleFlyFrames[appleFlyFrameIndex];
  image(
    frame,
    appleCenterX + APPLE_FLY_FRAME_OFFSET_X,
    appleCenterY + APPLE_FLY_FRAME_OFFSET_Y,
    APPLE_FLY_FRAME_SIZE,
    APPLE_FLY_FRAME_SIZE
  );

  if (isAppleFlyLooping) {
    float elapsedSeconds = (now - lastAppleFlyPositionTime) / 1000.0;
    appleCenterY -= APPLE_FLY_SPEED * elapsedSeconds;
    lastAppleFlyPositionTime = now;
    if (appleCenterY + APPLE_FLY_FRAME_OFFSET_Y + APPLE_FLY_FRAME_SIZE / 2.0 < 0) {
      appleIsVisible = false;
      isAppleFlyAnimationPlaying = false;
      isAppleFlyAnimationComplete = true;
    }
  }
}

void resetAppleFlyAnimation() {
  if (isAppleFlyAnimationPlaying || isAppleFlyAnimationComplete) {
    appleCenterY = appleFlyStartY;
  }
  appleFlyFrameIndex = 0;
  lastAppleFlyFrameTime = 0;
  lastAppleFlyPositionTime = 0;
  appleFlyStartY = 0;
  isAppleFlyLooping = false;
  isAppleFlyAnimationPlaying = false;
  isAppleFlyAnimationComplete = false;
}
