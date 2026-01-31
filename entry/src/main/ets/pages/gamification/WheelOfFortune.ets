// Wheel of Fortune Gamification Component using Canvas2D
// Users can spin the wheel to win discounts and prizes

import { AppConstants } from 'commons_lib';
import { cryptoFramework } from '@kit.CryptoArchitectureKit';

// Prize segment interface
interface PrizeSegment {
  label: string;
  value: number;
  color: string;
  textColor: string;
}

@Component
export struct WheelOfFortune {
  @State rotation: number = 0;
  @State isSpinning: boolean = false;
  @State hasSpun: boolean = false;
  @State wonPrize: PrizeSegment | null = null;
  @State showResult: boolean = false;
  @State spinsRemaining: number = 3;
  private canvasContext: CanvasRenderingContext2D | null = null;
  private canvasSettings: RenderingContextSettings = new RenderingContextSettings(true);
  onClose: () => void = () => {
  };

  onPrizeWon: (prize: PrizeSegment) => void = () => {
  };

  // Prize segments configuration
  private readonly prizes: PrizeSegment[] = [
    {
      label: '5%',
      value: 5,
      color: '#FF6B00',
      textColor: '#FFFFFF'
    },
    {
      label: '10%',
      value: 10,
      color: '#4CAF50',
      textColor: '#FFFFFF'
    },
    {
      label: 'Try Again',
      value: 0,
      color: '#666666',
      textColor: '#FFFFFF'
    },
    {
      label: '15%',
      value: 15,
      color: '#2196F3',
      textColor: '#FFFFFF'
    },
    {
      label: '20%',
      value: 20,
      color: '#9C27B0',
      textColor: '#FFFFFF'
    },
    {
      label: 'Free Ship',
      value: 100,
      color: '#FFD700',
      textColor: '#000000'
    },
    {
      label: '25%',
      value: 25,
      color: '#F44336',
      textColor: '#FFFFFF'
    },
    {
      label: '50%',
      value: 50,
      color: '#E91E63',
      textColor: '#FFFFFF'
    }
  ];

  // Canvas dimensions
  private readonly wheelSize: number = 200;
  private readonly centerX: number = 100;
  private readonly centerY: number = 100;
  private readonly radius: number = 90;

  build() {
    Stack() {
      Column() {
        // Header
        Row() {
          Button() {
            Image($r('app.media.icon_close'))
              .width(20)
              .height(20)
              .fillColor(AppConstants.TEXT_PRIMARY)
          }
          .width(32)
          .height(32)
          .backgroundColor(Color.Transparent)
          .onClick(() => {
            this.onClose();
          })

          Text('Spin to Win!')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppConstants.TEXT_PRIMARY)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)

          Column().width(32)
        }
        .width('100%')
        .padding(8)

        // Spins remaining
        Text(`Spins remaining: ` + this.spinsRemaining)
          .fontSize(12)
          .fontColor(AppConstants.TEXT_SECONDARY)
          .margin({ top: 4 })

        // Wheel Container
        Stack({ alignContent: Alignment.Top }) {

          Column() {
            Polygon({ width: 20, height: 24 })
              .points([[10, 0], [0, 24], [20, 24]])
              .fill('#FF6B00')
              .stroke(Color.White)
              .strokeWidth(2)
          }
          .zIndex(10)
          .margin({ top: -5 })

          // Wheel Canvas
          Canvas(this.canvasContext)
            .width(this.wheelSize)
            .height(this.wheelSize)
            .onReady(() => {
              this.canvasContext = new CanvasRenderingContext2D(this.canvasSettings);
              this.drawWheel();
            })
            .rotate({ angle: this.rotation })
            .margin({ top: 15 })
        }
        .width(this.wheelSize)
        .height(this.wheelSize + 20)
        .margin({ top: 8 })

        // Spin Button
        Button(this.isSpinning ? 'Spinning...' : 'SPIN!')
          .width(120)
          .height(44)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .backgroundColor(this.canSpin() ? AppConstants.PRIMARY_COLOR : AppConstants.TEXT_SECONDARY)
          .fontColor(Color.White)
          .borderRadius(22)
          .margin({ top: 16 })
          .enabled(this.canSpin())
          .onClick(() => {
            this.spinWheel();
          })

        // Instructions
        Text('Win discounts on your next purchase!')
          .fontSize(11)
          .fontColor(AppConstants.TEXT_SECONDARY)
          .margin({ top: 12 })
      }
      .width('100%')
      .height('100%')
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Start)
      .padding({ top: 8 })

      // Result Dialog
      if (this.showResult && this.wonPrize) {
        Column() {
          Column() {
            // Prize icon
            if (this.wonPrize.value > 0) {
              Text('🎉')
                .fontSize(40)

              Text('Congratulations!')
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppConstants.TEXT_PRIMARY)
                .margin({ top: 8 })

              Text(`You won ` + this.wonPrize.label + ` OFF!`)
                .fontSize(16)
                .fontColor(AppConstants.PRIMARY_COLOR)
                .margin({ top: 4 })

              if (this.wonPrize.value === 100) {
                Text('Free Shipping on your next order!')
                  .fontSize(12)
                  .fontColor(AppConstants.TEXT_SECONDARY)
                  .margin({ top: 4 })
              }
            } else {
              Text('😔')
                .fontSize(40)

              Text('Better luck next time!')
                .fontSize(16)
                .fontColor(AppConstants.TEXT_PRIMARY)
                .margin({ top: 8 })
            }

            // Close button
            Button('Continue Shopping')
              .width('100%')
              .height(40)
              .fontSize(14)
              .backgroundColor(AppConstants.PRIMARY_COLOR)
              .fontColor(Color.White)
              .borderRadius(20)
              .margin({ top: 16 })
              .onClick(() => {
                this.showResult = false;
                if (this.wonPrize && this.wonPrize.value > 0) {
                  this.onPrizeWon(this.wonPrize);
                }
              })

            if (this.spinsRemaining > 0) {
              Button('Spin Again')
                .width('100%')
                .height(40)
                .fontSize(14)
                .backgroundColor(Color.Transparent)
                .fontColor(AppConstants.PRIMARY_COLOR)
                .borderRadius(20)
                .margin({ top: 8 })
                .onClick(() => {
                  this.showResult = false;
                })
            }
          }
          .width('85%')
          .padding(20)
          .backgroundColor(AppConstants.SURFACE_COLOR)
          .borderRadius(16)
        }
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.8)')
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppConstants.BACKGROUND_COLOR)
  }

  canSpin(): boolean {
    return !this.isSpinning && this.spinsRemaining > 0;
  }

  drawWheel(): void {
    if (!this.canvasContext) {
      return;
    }

    const ctx = this.canvasContext;
    const segmentAngle = (2 * Math.PI) / this.prizes.length;

    // Clear canvas
    ctx.clearRect(0, 0, this.wheelSize, this.wheelSize);

    // Draw segments
    for (let i = 0; i < this.prizes.length; i++) {
      const startAngle = i * segmentAngle - Math.PI / 2;
      const endAngle = startAngle + segmentAngle;

      // Draw segment
      ctx.beginPath();
      ctx.moveTo(this.centerX, this.centerY);
      ctx.arc(this.centerX, this.centerY, this.radius, startAngle, endAngle);
      ctx.closePath();
      ctx.fillStyle = this.prizes[i].color;
      ctx.fill();

      // Draw border
      ctx.strokeStyle = '#FFFFFF';
      ctx.lineWidth = 2;
      ctx.stroke();

      // Draw text
      ctx.save();
      ctx.translate(this.centerX, this.centerY);
      ctx.rotate(startAngle + segmentAngle / 2);
      ctx.textAlign = 'right';
      ctx.fillStyle = this.prizes[i].textColor;
      ctx.font = 'bold 11px sans-serif';
      ctx.fillText(this.prizes[i].label, this.radius - 10, 4);
      ctx.restore();
    }

    // Draw center circle
    ctx.beginPath();
    ctx.arc(this.centerX, this.centerY, 15, 0, 2 * Math.PI);
    ctx.fillStyle = '#1A1A1A';
    ctx.fill();
    ctx.strokeStyle = '#FF6B00';
    ctx.lineWidth = 3;
    ctx.stroke();
  }

  spinWheel(): void {
    if (!this.canSpin()) {
      return;
    }

    this.isSpinning = true;
    this.spinsRemaining--;

    // Random number of full rotations (3-5) plus random segment
    const fullRotations = 3 + getRandomValue() * 2;
    const randomSegment = Math.floor(getRandomValue() * this.prizes.length);
    const segmentAngle = 360 / this.prizes.length;
    const targetAngle = fullRotations * 360 + randomSegment * segmentAngle + segmentAngle / 2;

    // Determine won prize (opposite of pointer position)
    const prizeIndex = (this.prizes.length - randomSegment - 1) % this.prizes.length;
    this.wonPrize = this.prizes[prizeIndex];

    // Animate rotation
    const duration = 4000;
    const startTime = Date.now();
    const startRotation = this.rotation;

    const animate = () => {
      const elapsed = Date.now() - startTime;
      const progress = Math.min(elapsed / duration, 1);

      // Ease out cubic
      const easeOut = 1 - Math.pow(1 - progress, 3);
      this.rotation = startRotation + targetAngle * easeOut;

      if (progress < 1) {
        setTimeout(animate, 16);
      } else {
        this.isSpinning = false;
        this.hasSpun = true;

        // Show result after a short delay
        setTimeout(() => {
          this.showResult = true;
        }, 500);
      }
    };

    animate();
  }
}

// Entry point for standalone page
@Entry
@Component
struct WheelOfFortunePage {
  build() {
    Column() {
      WheelOfFortune({
        onClose: () => {
          // Navigate back
        },
        onPrizeWon: (prize: PrizeSegment) => {
          console.info(`Prize won: ` + prize.label);
        }
      })
    }
  }
}

function getRandomValue(): number {
  try {
    const random = cryptoFramework.createRandom();
    const randomBytes = random.generateRandomSync(4);
    const view = new DataView(randomBytes.data.buffer);
    const randomUint32 = view.getUint32(0, false);
    return randomUint32 / 4294967296;
  } catch (error) {
    console.error('Random generation error:', error);
    return 1;
  }
}
