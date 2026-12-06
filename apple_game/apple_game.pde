void setup() {
  size(800, 600);
  smooth();
}

void draw() {
  background(250, 248, 242); // やわらかいクリーム色の背景

  float cx = width / 2.0;  // 画面中央X (400)
  float cy = height / 2.0 + 15; // 画面中央Y (ヘタを含めて見た目が中央になるよう少し調整)

  noStroke();

  // リンゴの影
  fill(0, 0, 0, 25);
  ellipse(cx, cy + 125, 170, 28);

  // リンゴの本体（左右2つの円を少し重ねてリンゴらしい丸みに）
  fill(220, 48, 42);
  ellipse(cx - 32, cy, 130, 165);
  ellipse(cx + 32, cy, 130, 165);

  // 上部のくぼみ（背景色で少し削ってリンゴ感を出す）
  fill(250, 248, 242);
  ellipse(cx, cy - 82, 34, 24);

  // ツヤ（ハイライト）
  fill(255, 255, 255, 110);
  pushMatrix();
  translate(cx - 52, cy - 22);
  rotate(-radians(25));
  ellipse(0, 0, 24, 55);
  popMatrix();

  // 葉っぱ
  fill(76, 166, 76);
  pushMatrix();
  translate(cx + 36, cy - 92);
  rotate(radians(28));
  beginShape();
  vertex(0, 0);
  bezierVertex(25, -25, 65, -15, 75, 5);
  bezierVertex(50, 22, 20, 18, 0, 0);
  endShape(CLOSE);
  popMatrix();

  // ヘタ（軸）
  stroke(110, 72, 42);
  strokeWeight(9);
  strokeCap(ROUND);
  noFill();
  beginShape();
  vertex(cx, cy - 75);
  bezierVertex(cx - 2, cy - 102, cx + 8, cy - 118, cx + 18, cy - 126);
  endShape();
}