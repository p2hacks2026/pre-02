PImage heartImage;
boolean isHeartReactionPlaying = false;
boolean isHeartReactionWaiting = false;
int heartReactionStartedAt = 0;
float heartReactionStartX;
float heartReactionStartY;
final int HEART_REACTION_DURATION_MS = 2200;
final float HEART_REACTION_LEFT_OFFSET = 70;
final float HEART_REACTION_WAVE_AMOUNT = 18;
final float HEART_REACTION_SIZE = 120;

void startHeartReaction() {
  if (heartImage == null) {
    heartImage = loadRequiredImage("apple_face/heart.PNG");
  }

  heartReactionStartX = appleCenterX;
  heartReactionStartY = appleCenterY;
  heartReactionStartedAt = millis();
  isHeartReactionWaiting = false;
  isHeartReactionPlaying = true;
}

void drawHeartReaction() {
  if (!isHeartReactionPlaying) {
    return;
  }

  float progress = constrain(
    (millis() - heartReactionStartedAt) / (float) HEART_REACTION_DURATION_MS,
    0,
    1
  );
  float easedProgress = progress * progress;
  float x = heartReactionStartX
    - HEART_REACTION_LEFT_OFFSET * easedProgress
    + sin(progress * TWO_PI * 2.5) * HEART_REACTION_WAVE_AMOUNT;
  float y = lerp(heartReactionStartY, -HEART_REACTION_SIZE, easedProgress);

  image(heartImage, x, y, HEART_REACTION_SIZE, HEART_REACTION_SIZE);

  if (progress >= 1) {
    isHeartReactionPlaying = false;
    isHeartReactionWaiting = true;
  }
}

void handleHeartReactionMousePressed() {
  if (isHeartReactionWaiting && isMouseOverApple()) {
    startHeartReaction();
  }
}

void resetHeartReaction() {
  isHeartReactionPlaying = false;
  isHeartReactionWaiting = false;
  heartReactionStartedAt = 0;
}
