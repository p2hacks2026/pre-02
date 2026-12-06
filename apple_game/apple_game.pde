PImage appleImage;

void setup() {
  size(800, 600);
  smooth();
  appleImage = loadImage("apple_face/normal_apple.PNG");
  if (appleImage == null) {
    throw new RuntimeException("画像を読み込めません: data/apple_face/normal_apple.PNG");
  }
}

void draw() {
  background(255);
  imageMode(CENTER);
  image(appleImage, 400, 300, 560, 420);
}