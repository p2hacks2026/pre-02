PImage[] fallPitFrames = new PImage[19];
int fallPitFrameIndex = 0;
int lastFallPitFrameTime = 0;
boolean isFallPitAnimationPlaying = false;
final int FALL_PIT_FRAME_DURATION_MS = 80;

PImage[] vanishFrames = new PImage[7];
int vanishFrameIndex = 0;
int lastVanishFrameTime = 0;
boolean isVanishAnimationPlaying = false;
final int VANISH_FRAME_DURATION_MS = 80;

final int DOOR_REACTION_NONE = 0;
final int DOOR_REACTION_OPENING = 1;
final int DOOR_REACTION_OPEN_HOLD = 2;
final int DOOR_REACTION_OPENING_REVERSE = 3;
final int DOOR_REACTION_WAITING_FOR_CLICK = 4;
final int DOOR_REACTION_BUG_OPENING = 5;
final int DOOR_REACTION_BUG_HOLD = 6;
final int DOOR_REACTION_BUG_OPENING_REVERSE = 7;
final int DOOR_REACTION_COMPLETE = 8;
final int DOOR_REACTION_REOPENING = 9;
final int DOOR_REACTION_FRAME_DURATION_MS = 80;
final int DOOR_REACTION_HOLD_DURATION_MS = 500;

PImage[] doorFrames = new PImage[5];
PImage[] openFrames = new PImage[2];
PImage[] bugFrames = new PImage[5];
int doorReactionStage = DOOR_REACTION_NONE;
int doorReactionFrameIndex = 0;
int lastDoorReactionFrameTime = 0;
int doorReactionStageStartedAt = 0;

void loadAppleReactionAssets() {
  for (int i = 0; i < fallPitFrames.length; i++) {
    String framePath = "fall_pit_animation/pit" + (i + 1) + ".PNG";
    fallPitFrames[i] = loadRequiredImage(framePath);
  }

  for (int i = 0; i < vanishFrames.length; i++) {
    String framePath = "vanish/vanish" + (i + 1) + ".PNG";
    vanishFrames[i] = loadRequiredImage(framePath);
  }

  for (int i = 0; i < doorFrames.length; i++) {
    doorFrames[i] = loadRequiredImage("door_annimation/door" + (i + 1) + ".PNG");
    bugFrames[i] = loadRequiredImage("door_annimation/bug" + (i + 1) + ".PNG");
  }
  for (int i = 0; i < openFrames.length; i++) {
    openFrames[i] = loadRequiredImage("door_annimation/open" + (i + 1) + ".PNG");
  }
}

void handleAppleReactionKey(char pressedKey) {
  char reactionKey = Character.toUpperCase(pressedKey);
  if (reactionKey != 'A' && reactionKey != 'B' && reactionKey != 'E' && reactionKey != 'D' && reactionKey != 'V' && reactionKey != 'O') {
    return;
  }
  if (!beginGameAction()) {
    return;
  }

  if (reactionKey == 'A') {
    appleIsAngry = true;
  } else if (reactionKey == 'B') {
    appleIsBlue = true;
  } else if (reactionKey == 'E') {
    appleHasEyes = true;
    appleEyeRotation = atan2(mouseY - height / 2.0, mouseX - width / 2.0);
  } else if (reactionKey == 'D') {
    fallPitFrameIndex = 0;
    lastFallPitFrameTime = millis();
    isFallPitAnimationPlaying = true;
  } else if (reactionKey == 'V') {
    appleIsVisible = true;
    vanishFrameIndex = 0;
    lastVanishFrameTime = millis();
    isVanishAnimationPlaying = true;
  } else if (reactionKey == 'O') {
    doorReactionStage = DOOR_REACTION_OPENING;
    doorReactionFrameIndex = 0;
    lastDoorReactionFrameTime = millis();
  }
}

void handleAppleReactionMousePressed() {
  if (doorReactionStage != DOOR_REACTION_WAITING_FOR_CLICK && doorReactionStage != DOOR_REACTION_COMPLETE) {
    return;
  }

  float appleLeft = width / 2.0 - GAME_APPLE_WIDTH / 2.0;
  float appleRight = width / 2.0 + GAME_APPLE_WIDTH / 2.0;
  float appleTop = height / 2.0 - GAME_APPLE_HEIGHT / 2.0;
  float appleBottom = height / 2.0 + GAME_APPLE_HEIGHT / 2.0;
  if (mouseX < appleLeft || mouseX > appleRight || mouseY < appleTop || mouseY > appleBottom) {
    return;
  }

  doorReactionStage = doorReactionStage == DOOR_REACTION_WAITING_FOR_CLICK
    ? DOOR_REACTION_BUG_OPENING
    : DOOR_REACTION_REOPENING;
  doorReactionFrameIndex = 0;
  lastDoorReactionFrameTime = millis();
}

void updateAppleReaction() {
  if (appleHasEyes) {
    appleEyeRotation = atan2(mouseY - height / 2.0, mouseX - width / 2.0);
  }
}

void drawFallPitAnimation() {
  image(fallPitFrames[fallPitFrameIndex], 395, 302, 531, 531);

  if (millis() - lastFallPitFrameTime >= FALL_PIT_FRAME_DURATION_MS) {
    lastFallPitFrameTime = millis();
    fallPitFrameIndex++;
    if (fallPitFrameIndex >= fallPitFrames.length) {
      resetAppleReactionState();
    }
  }
}

void drawDoorReaction() {
  image(
    getDoorReactionFrame(),
    width / 2.0,
    height / 2.0,
    GAME_APPLE_WIDTH,
    GAME_APPLE_WIDTH
  );

  if (doorReactionStage == DOOR_REACTION_WAITING_FOR_CLICK || doorReactionStage == DOOR_REACTION_COMPLETE) {
    return;
  }

  if (doorReactionStage == DOOR_REACTION_OPEN_HOLD || doorReactionStage == DOOR_REACTION_BUG_HOLD) {
    if (millis() - doorReactionStageStartedAt >= DOOR_REACTION_HOLD_DURATION_MS) {
      doorReactionStage = doorReactionStage == DOOR_REACTION_OPEN_HOLD
        ? DOOR_REACTION_OPENING_REVERSE
        : DOOR_REACTION_BUG_OPENING_REVERSE;
      doorReactionFrameIndex = 1;
      lastDoorReactionFrameTime = millis();
    }
    return;
  }

  if (millis() - lastDoorReactionFrameTime < DOOR_REACTION_FRAME_DURATION_MS) {
    return;
  }

  lastDoorReactionFrameTime = millis();
  if (doorReactionStage == DOOR_REACTION_OPENING || doorReactionStage == DOOR_REACTION_REOPENING) {
    doorReactionFrameIndex++;
    int openSequenceFrameCount = doorReactionStage == DOOR_REACTION_OPENING
      ? doorFrames.length + openFrames.length
      : 3;
    if (doorReactionFrameIndex >= openSequenceFrameCount) {
      doorReactionStage = DOOR_REACTION_OPEN_HOLD;
      doorReactionStageStartedAt = millis();
    }
  } else if (doorReactionStage == DOOR_REACTION_OPENING_REVERSE) {
    doorReactionFrameIndex++;
    if (doorReactionFrameIndex >= 3) {
      doorReactionStage = DOOR_REACTION_WAITING_FOR_CLICK;
      doorReactionFrameIndex = 0;
    }
  } else if (doorReactionStage == DOOR_REACTION_BUG_OPENING) {
    doorReactionFrameIndex++;
    if (doorReactionFrameIndex >= bugFrames.length) {
      doorReactionStage = DOOR_REACTION_BUG_HOLD;
      doorReactionStageStartedAt = millis();
    }
  } else if (doorReactionStage == DOOR_REACTION_BUG_OPENING_REVERSE) {
    doorReactionFrameIndex++;
    if (doorReactionFrameIndex >= 5) {
      doorReactionStage = DOOR_REACTION_COMPLETE;
      doorReactionFrameIndex = 0;
    }
  }
}

PImage getDoorReactionFrame() {
  if (doorReactionStage == DOOR_REACTION_OPENING) {
    if (doorReactionFrameIndex < doorFrames.length) {
      return doorFrames[doorReactionFrameIndex];
    }
    return openFrames[doorReactionFrameIndex - doorFrames.length];
  }
  if (doorReactionStage == DOOR_REACTION_REOPENING) {
    if (doorReactionFrameIndex == 0) {
      return doorFrames[doorFrames.length - 1];
    }
    return openFrames[doorReactionFrameIndex - 1];
  }
  if (doorReactionStage == DOOR_REACTION_OPEN_HOLD) {
    return openFrames[openFrames.length - 1];
  }
  if (doorReactionStage == DOOR_REACTION_OPENING_REVERSE) {
    if (doorReactionFrameIndex == 1) {
      return openFrames[0];
    }
    return doorFrames[doorFrames.length - 1];
  }
  if (doorReactionStage == DOOR_REACTION_WAITING_FOR_CLICK || doorReactionStage == DOOR_REACTION_COMPLETE) {
    return doorFrames[doorFrames.length - 1];
  }
  if (doorReactionStage == DOOR_REACTION_BUG_OPENING) {
    return bugFrames[doorReactionFrameIndex];
  }
  if (doorReactionStage == DOOR_REACTION_BUG_HOLD) {
    return bugFrames[bugFrames.length - 1];
  }
  if (doorReactionStage == DOOR_REACTION_BUG_OPENING_REVERSE) {
    if (doorReactionFrameIndex == 1) {
      return bugFrames[2];
    }
    if (doorReactionFrameIndex == 2) {
      return bugFrames[1];
    }
    if (doorReactionFrameIndex == 3) {
      return bugFrames[0];
    }
    return doorFrames[doorFrames.length - 1];
  }

  throw new IllegalStateException("ドアリアクションの状態が不正です: " + doorReactionStage);
}

void drawVanishAnimation() {
  if (appleIsVisible) {
    drawApple();
  }
  image(
    vanishFrames[vanishFrameIndex],
    width / 2.0,
    height / 2.0,
    GAME_APPLE_WIDTH * 1.2,
    GAME_APPLE_WIDTH * 1.2
  );

  if (millis() - lastVanishFrameTime >= VANISH_FRAME_DURATION_MS) {
    lastVanishFrameTime = millis();
    if (vanishFrameIndex == vanishFrames.length - 2) {
      appleIsVisible = false;
    }

    vanishFrameIndex++;
    if (vanishFrameIndex >= vanishFrames.length) {
      vanishFrameIndex = 0;
      isVanishAnimationPlaying = false;
    }
  }
}
