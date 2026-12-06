PImage appleImage;
PImage[] fallPitFrames = new PImage[19];
int fallPitFrameIndex = 0;
int lastFallPitFrameTime = 0;
boolean isFallPitAnimationPlaying = false;
final int FALL_PIT_FRAME_DURATION_MS = 80;

void setup() {
  size(800, 600);
  smooth();
  appleImage = loadImage("apple_face/normal_apple.PNG");
  if (appleImage == null) {
    throw new RuntimeException("画像を読み込めません: data/apple_face/normal_apple.PNG");
  }

  for (int i = 0; i < fallPitFrames.length; i++) {
    String framePath = "fall_pit_animation/pit" + (i + 1) + ".PNG";
    fallPitFrames[i] = loadImage(framePath);
    if (fallPitFrames[i] == null) {
      throw new RuntimeException("画像を読み込めません: data/" + framePath);
    }
  }
}

void draw() {
  background(255);
  imageMode(CENTER);

  if (isFallPitAnimationPlaying) {
    // Scale and offset the square frames to align their visible bounds with the normal apple.
    image(fallPitFrames[fallPitFrameIndex], 395, 302, 531, 531);

    if (millis() - lastFallPitFrameTime >= FALL_PIT_FRAME_DURATION_MS) {
      lastFallPitFrameTime = millis();
      fallPitFrameIndex++;
      if (fallPitFrameIndex >= fallPitFrames.length) {
        fallPitFrameIndex = 0;
        isFallPitAnimationPlaying = false;
      }
    }
  } else {
    image(appleImage, 400, 300, 560, 420);
  }
}

void keyPressed() {
  if ((key == 'd' || key == 'D') && !isFallPitAnimationPlaying) {
    fallPitFrameIndex = 0;
    lastFallPitFrameTime = millis();
    isFallPitAnimationPlaying = true;
  }
}