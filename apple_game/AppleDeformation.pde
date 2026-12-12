final float APPLE_DEFORMATION_DRAG_THRESHOLD = 8;
final float APPLE_DEFORMATION_INFLUENCE_RADIUS_RATIO = 0.35;
final float APPLE_DEFORMATION_MAX_PULL_RATIO = 0.25;
final float APPLE_DEFORMATION_RECOVERY_RATE = 2.0;
final int APPLE_DEFORMATION_BUFFER_DIVISOR = 2;

boolean isAppleDeformationCandidate = false;
boolean isAppleDeforming = false;
boolean isAppleDeformationDragging = false;
float appleDeformationPressX = 0;
float appleDeformationPressY = 0;
PImage appleDeformationBuffer;
ArrayList<AppleDeformationField> appleDeformationFields =
  new ArrayList<AppleDeformationField>();
AppleDeformationField activeAppleDeformationField;

class AppleDeformationField {
  float anchorX;
  float anchorY;
  float pullX;
  float pullY;
  boolean isDragging;
  int lastUpdateAt;

  AppleDeformationField(float anchorX, float anchorY) {
    this.anchorX = anchorX;
    this.anchorY = anchorY;
    isDragging = true;
    lastUpdateAt = millis();
  }
}

boolean isAppleDeformationInputLocked() {
  return isAppleDeformationCandidate || isAppleDeforming;
}

boolean isAppleDeformationAppleVisible() {
  return screenState == GAME_SCREEN
    && appleIsVisible
    && appleBreakStage == 0
    && !appleIsCut
    && !appleIsQuarter
    && !appleQuarterReverseVisible
    && !appleIsRabbit
    && appleColorImage == null
    && !appleIsAngry
    && !appleHasEyes
    && !appleHasStaticEyes
    && !appleHasCrown
    && !appleHasSantaHat
    && !appleHasBeard
    && !appleHasSmile
    && !isAppleCuttingMode
    && !isAppleMoveMode
    && !isAppleZoomMode
    && !isAppleNameMode
    && !isAppleRabbitMoving
    && !isAppleJumpPlaying
    && !isHeartReactionPlaying
    && !isAppleRotationPlaying
    && !isAppleShakePlaying
    && !isExplosionAnimationPlaying
    && !isExplosionCommandComplete
    && !isAppleFlyAnimationPlaying
    && !isAppleFlyAnimationComplete
    && !isFallPitAnimationPlaying
    && !isVanishAnimationPlaying
    && !isWashAnimationPlaying
    && !appleIsCutIntoHalves
    && !isLeftAppleHalfQuartered
    && !isRightAppleHalfQuartered
    && doorReactionStage == DOOR_REACTION_NONE;
}

boolean beginAppleDeformationCandidate(float pressX, float pressY) {
  if (isAppleDeformationCandidate
    || isAppleDeformationDragging
    || (isGameInputLocked && !isAppleDeforming)
    || isCommandPromptOpen
    || isAppleMinigameGameOver
    || !isAppleDeformationAppleVisible()
    || !isAppleDeformationHit(pressX, pressY)) {
    return false;
  }

  isAppleDeformationCandidate = true;
  appleDeformationPressX = pressX;
  appleDeformationPressY = pressY;
  return true;
}

boolean isAppleDeformationHit(float pointX, float pointY) {
  float zoomScale = getAppleZoomScale();
  float imageWidth = GAME_APPLE_WIDTH * zoomScale;
  float imageHeight = GAME_APPLE_HEIGHT * zoomScale;
  float imageLeft = appleCenterX - imageWidth / 2.0;
  float imageTop = appleCenterY - imageHeight / 2.0;
  float maxSourcePull = min(appleImage.width, appleImage.height)
    * APPLE_DEFORMATION_MAX_PULL_RATIO
    * appleDeformationFields.size();
  float expandedImageWidth = imageWidth
    + maxSourcePull * imageWidth / appleImage.width;
  float expandedImageHeight = imageHeight
    + maxSourcePull * imageHeight / appleImage.height;
  if (pointX < appleCenterX - expandedImageWidth / 2.0
    || pointX >= appleCenterX + expandedImageWidth / 2.0
    || pointY < appleCenterY - expandedImageHeight / 2.0
    || pointY >= appleCenterY + expandedImageHeight / 2.0) {
    return false;
  }

  PVector sourcePoint = getAppleDeformationSourcePosition(pointX, pointY);
  if (sourcePoint.x < 0 || sourcePoint.y < 0
    || sourcePoint.x >= appleImage.width
    || sourcePoint.y >= appleImage.height) {
    return false;
  }
  int pixelX = (int)sourcePoint.x;
  int pixelY = (int)sourcePoint.y;
  int pixelAlpha =
    (appleImage.pixels[pixelY * appleImage.width + pixelX] >>> 24) & 0xFF;
  return pixelAlpha > 0;
}

PVector getAppleDeformationSourcePosition(float pointX, float pointY) {
  float zoomScale = getAppleZoomScale();
  float imageWidth = GAME_APPLE_WIDTH * zoomScale;
  float imageHeight = GAME_APPLE_HEIGHT * zoomScale;
  float imageLeft = appleCenterX - imageWidth / 2.0;
  float imageTop = appleCenterY - imageHeight / 2.0;
  float destinationX =
    (pointX - imageLeft) / imageWidth * appleImage.width;
  float destinationY =
    (pointY - imageTop) / imageHeight * appleImage.height;
  float sourceX = destinationX;
  float sourceY = destinationY;
  float influenceRadius = min(appleImage.width, appleImage.height)
    * APPLE_DEFORMATION_INFLUENCE_RADIUS_RATIO;
  float influenceRadiusSquared = influenceRadius * influenceRadius;

  for (int iteration = 0; iteration < 3; iteration++) {
    float displacementX = 0;
    float displacementY = 0;
    for (AppleDeformationField field : appleDeformationFields) {
      float influence = getAppleDeformationInfluence(
        field,
        sourceX,
        sourceY,
        influenceRadiusSquared
      );
      displacementX += field.pullX * influence;
      displacementY += field.pullY * influence;
    }
    sourceX = destinationX - displacementX;
    sourceY = destinationY - displacementY;
  }
  return new PVector(sourceX, sourceY);
}

boolean updateAppleDeformationDrag(float cursorX, float cursorY) {
  if (!isAppleDeformationCandidate) {
    return isAppleDeforming;
  }

  float screenPullX = cursorX - appleDeformationPressX;
  float screenPullY = cursorY - appleDeformationPressY;
  float screenDistance = sqrt(
    screenPullX * screenPullX + screenPullY * screenPullY
  );
  if (!isAppleDeformationDragging
    && screenDistance < APPLE_DEFORMATION_DRAG_THRESHOLD) {
    return true;
  }

  if (!isAppleDeformationDragging) {
    PVector sourcePoint = getAppleDeformationSourcePosition(
      appleDeformationPressX,
      appleDeformationPressY
    );
    float anchorX = constrain(
      sourcePoint.x,
      0,
      appleImage.width - 1
    );
    float anchorY = constrain(
      sourcePoint.y,
      0,
      appleImage.height - 1
    );
    activeAppleDeformationField =
      new AppleDeformationField(anchorX, anchorY);
    appleDeformationFields.add(activeAppleDeformationField);
    isAppleDeforming = true;
    isAppleDeformationDragging = true;
    isGameInputLocked = true;
  }

  setAppleDeformationPull(
    activeAppleDeformationField,
    screenPullX,
    screenPullY
  );
  return true;
}

void setAppleDeformationPull(
  AppleDeformationField field,
  float screenPullX,
  float screenPullY
) {
  float zoomScale = max(0.001, getAppleZoomScale());
  float pullX = screenPullX * appleImage.width
    / (GAME_APPLE_WIDTH * zoomScale);
  float pullY = screenPullY * appleImage.height
    / (GAME_APPLE_HEIGHT * zoomScale);
  float pullMagnitude = sqrt(pullX * pullX + pullY * pullY);
  float maxPull = min(appleImage.width, appleImage.height)
    * APPLE_DEFORMATION_MAX_PULL_RATIO;
  if (pullMagnitude > maxPull) {
    float pullScale = maxPull / pullMagnitude;
    pullX *= pullScale;
    pullY *= pullScale;
  }
  field.pullX = pullX;
  field.pullY = pullY;
}

boolean finishAppleDeformationMouse(float cursorX, float cursorY) {
  if (!isAppleDeformationCandidate && !isAppleDeforming) {
    return false;
  }

  if (isAppleDeformationCandidate) {
    updateAppleDeformationDrag(cursorX, cursorY);
  }

  if (isAppleDeformationCandidate && !isAppleDeformationDragging) {
    isAppleDeformationCandidate = false;
    handleGameMousePressedAt(
      appleDeformationPressX,
      appleDeformationPressY
    );
    return true;
  }

  if (isAppleDeformationCandidate && isAppleDeformationDragging) {
    unlockAppleCatalogEntryByScreenshotPath(
      "screenshots/mouse/drag.png"
    );
  }
  isAppleDeformationCandidate = false;
  isAppleDeformationDragging = false;
  if (activeAppleDeformationField != null) {
    activeAppleDeformationField.isDragging = false;
    activeAppleDeformationField.lastUpdateAt = millis();
    activeAppleDeformationField = null;
  }
  return true;
}

void releaseAppleDeformationForPause() {
  isAppleDeformationCandidate = false;
  isAppleDeformationDragging = false;
  if (activeAppleDeformationField != null) {
    activeAppleDeformationField.isDragging = false;
    activeAppleDeformationField.lastUpdateAt = millis();
    activeAppleDeformationField = null;
  }
}

void updateAppleDeformation() {
  if (appleDeformationFields.isEmpty()) {
    isAppleDeforming = false;
    return;
  }

  for (int i = appleDeformationFields.size() - 1; i >= 0; i--) {
    AppleDeformationField field = appleDeformationFields.get(i);
    if (field.isDragging) {
      continue;
    }

    int now = millis();
    float elapsedSeconds = constrain(
      (now - field.lastUpdateAt) / 1000.0,
      0,
      0.1
    );
    field.lastUpdateAt = now;
    float recoveryScale =
      exp(-APPLE_DEFORMATION_RECOVERY_RATE * elapsedSeconds);
    field.pullX *= recoveryScale;
    field.pullY *= recoveryScale;

    if (field.pullX * field.pullX + field.pullY * field.pullY < 0.25) {
      appleDeformationFields.remove(i);
    }
  }

  isAppleDeforming = !appleDeformationFields.isEmpty();
  if (!isAppleDeforming) {
    isGameInputLocked = false;
  }
}

float getAppleDeformationInfluence(
  AppleDeformationField field,
  float x,
  float y,
  float influenceRadiusSquared
) {
  float offsetX = x - field.anchorX;
  float offsetY = y - field.anchorY;
  float influence = 1
    - (offsetX * offsetX + offsetY * offsetY) / influenceRadiusSquared;
  return influence > 0 ? influence * influence : 0;
}

void drawDeformedApple(
  PImage sourceImage,
  float centerX,
  float centerY,
  float displayWidth,
  float displayHeight
) {
  int bufferWidth = max(
    1,
    sourceImage.width / APPLE_DEFORMATION_BUFFER_DIVISOR
  );
  int bufferHeight = max(
    1,
    sourceImage.height / APPLE_DEFORMATION_BUFFER_DIVISOR
  );
  if (appleDeformationBuffer == null
    || appleDeformationBuffer.width != bufferWidth
    || appleDeformationBuffer.height != bufferHeight) {
    appleDeformationBuffer = createImage(bufferWidth, bufferHeight, ARGB);
  }

  sourceImage.loadPixels();
  appleDeformationBuffer.loadPixels();
  float sourceStepX = sourceImage.width / (float)bufferWidth;
  float sourceStepY = sourceImage.height / (float)bufferHeight;
  float influenceRadius = min(sourceImage.width, sourceImage.height)
    * APPLE_DEFORMATION_INFLUENCE_RADIUS_RATIO;
  float influenceRadiusSquared = influenceRadius * influenceRadius;

  for (int y = 0; y < bufferHeight; y++) {
    float destinationY = (y + 0.5) * sourceStepY - 0.5;
    for (int x = 0; x < bufferWidth; x++) {
      float destinationX = (x + 0.5) * sourceStepX - 0.5;
      float sourceX = destinationX;
      float sourceY = destinationY;

      for (int iteration = 0; iteration < 3; iteration++) {
        float displacementX = 0;
        float displacementY = 0;
        for (AppleDeformationField field : appleDeformationFields) {
          float influence = getAppleDeformationInfluence(
            field,
            sourceX,
            sourceY,
            influenceRadiusSquared
          );
          displacementX += field.pullX * influence;
          displacementY += field.pullY * influence;
        }
        sourceX = destinationX - displacementX;
        sourceY = destinationY - displacementY;
      }

      appleDeformationBuffer.pixels[y * bufferWidth + x] =
        sampleApplePixel(sourceImage, sourceX, sourceY);
    }
  }
  appleDeformationBuffer.updatePixels();
  image(appleDeformationBuffer, centerX, centerY, displayWidth, displayHeight);
}

int sampleApplePixel(PImage sourceImage, float x, float y) {
  if (x < 0 || y < 0 || x > sourceImage.width - 1
    || y > sourceImage.height - 1) {
    return 0;
  }

  int left = (int)x;
  int top = (int)y;
  int right = min(left + 1, sourceImage.width - 1);
  int bottom = min(top + 1, sourceImage.height - 1);
  float horizontalAmount = x - left;
  float verticalAmount = y - top;
  int upperColor = blendApplePixels(
    sourceImage.pixels[top * sourceImage.width + left],
    sourceImage.pixels[top * sourceImage.width + right],
    horizontalAmount
  );
  int lowerColor = blendApplePixels(
    sourceImage.pixels[bottom * sourceImage.width + left],
    sourceImage.pixels[bottom * sourceImage.width + right],
    horizontalAmount
  );
  return blendApplePixels(upperColor, lowerColor, verticalAmount);
}

int blendApplePixels(int firstColor, int secondColor, float amount) {
  float firstAlpha = (firstColor >>> 24) & 0xFF;
  float secondAlpha = (secondColor >>> 24) & 0xFF;
  float alpha = firstAlpha + (secondAlpha - firstAlpha) * amount;
  if (alpha <= 0) {
    return 0;
  }

  float inverseAmount = 1 - amount;
  float red = (
    ((firstColor >>> 16) & 0xFF) * firstAlpha * inverseAmount
    + ((secondColor >>> 16) & 0xFF) * secondAlpha * amount
  ) / alpha;
  float green = (
    ((firstColor >>> 8) & 0xFF) * firstAlpha * inverseAmount
    + ((secondColor >>> 8) & 0xFF) * secondAlpha * amount
  ) / alpha;
  float blue = (
    (firstColor & 0xFF) * firstAlpha * inverseAmount
    + (secondColor & 0xFF) * secondAlpha * amount
  ) / alpha;
  int outputAlpha = constrain((int)(alpha + 0.5), 0, 255);
  int outputRed = constrain((int)(red + 0.5), 0, 255);
  int outputGreen = constrain((int)(green + 0.5), 0, 255);
  int outputBlue = constrain((int)(blue + 0.5), 0, 255);
  return outputAlpha << 24
    | outputRed << 16
    | outputGreen << 8
    | outputBlue;
}

void resetAppleDeformation() {
  isAppleDeformationCandidate = false;
  isAppleDeforming = false;
  isAppleDeformationDragging = false;
  activeAppleDeformationField = null;
  appleDeformationFields.clear();
}
