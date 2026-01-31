import { vibrator } from '@kit.SensorServiceKit';
import {ConfettiPiece,
  DEFAULT_CONFETTI_PIECES,
  DEFAULT_SEGMENTS,
  SavedPromoCode,
  WheelSegment
} from './SpinWheelData';

import {getLabelPosition,
  getSegmentAnglesDegrees,
  getSegmentCenterAngle,
  getSegmentLabelText,
  pickSegmentIndexByWeight
} from './SpinWheelUtils';

@CustomDialog
export struct SpinWheelDialog {
  controller?: CustomDialogController;
  onPrizeWon?: (prize: string) => void;
  @State rotation: number = 0;
  @State isSpinning: boolean = false;
  @State hasSpun: boolean = false;
  @State wonPrize: string = '';
  @State showPrize: boolean = false;
  @State pulseScale: number = 1;
  @State bounceScale: number = 1;
  @State confettiOffset: number = -20;
  @State confettiOpacity: number = 0;
  @State confettiSpin: number = 0;
  shineOffset: number = -120;
  shineOpacity: number = 0;
  shineDx: number = 0;
  shineDy: number = 0;
  shineAngle: number = 0;
  @State confettiDrift: number = 0;
  private wheelCanvasSettings: RenderingContextSettings = new RenderingContextSettings(true);
  private wheelContext: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.wheelCanvasSettings);
  private pulseTimer: number = -1;
  private readonly wheelSize: number = 170;
  private confettiPieces: ConfettiPiece[] = DEFAULT_CONFETTI_PIECES;
  private segments: WheelSegment[] = DEFAULT_SEGMENTS;

  aboutToAppear(): void {
    this.startPulse();
  }

  aboutToDisappear(): void {
    this.stopPulse();
  }

  private startPulse(): void {
    this.stopPulse();
    this.pulseTimer = setInterval(() => {
      if (this.isSpinning || this.hasSpun) {
        this.pulseScale = 1;
        return;
      }
      this.pulseScale = this.pulseScale === 1 ? 1.06 : 1;
    }, 700);
  }

  private stopPulse(): void {
    if (this.pulseTimer >= 0) {
      clearInterval(this.pulseTimer);
      this.pulseTimer = -1;
    }
  }

  private triggerBounce(): void {
    this.bounceScale = 0.96;
    setTimeout(() => {
      this.bounceScale = 1.04;
    }, 100);
    setTimeout(() => {
      this.bounceScale = 1;
    }, 200);
  }

  private startConfetti(): void {
    this.confettiOffset = -20;
    this.confettiOpacity = 1;
    this.confettiDrift = -12;
    this.confettiSpin = 0;
    this.getUIContext()?.animateTo({
      duration: 1800,
      curve: Curve.EaseOut
    }, () => {
      this.confettiOffset = 180;
      this.confettiOpacity = 0;
      this.confettiDrift = 18;
      this.confettiSpin = 180;
    });
  }

  private drawWheel(): void {
    const ctx = this.wheelContext;
    const size = this.wheelSize;
    const center = size / 2;
    const radius = center - 2;
    const angles = getSegmentAnglesDegrees(this.segments);
    const startOffset = -Math.PI / 2;
    ctx.clearRect(0, 0, size, size);
    let currentAngle = startOffset;
    for (let i = 0; i < angles.length; i++) {
      const arc = (angles[i] * Math.PI) / 180;
      const start = currentAngle;
      const end = currentAngle + arc;
      ctx.beginPath();
      ctx.moveTo(center, center);
      ctx.arc(center, center, radius, start, end);
      ctx.closePath();
      ctx.fillStyle = this.segments[i].color;
      ctx.fill();
      currentAngle = end;
    }
    ctx.strokeStyle = '#FFFFFF';
    ctx.lineWidth = 2;
    let lineAngle = startOffset;
    for (let i = 0; i < angles.length; i++) {
      ctx.beginPath();
      ctx.moveTo(center, center);
      ctx.lineTo(center + Math.cos(lineAngle) * radius, center + Math.sin(lineAngle) * radius);
      ctx.stroke();
      console.info(i.toString(), angles[i]);
      lineAngle += (angles[i] * Math.PI) / 180;
    }
  }

  private savePrize(segment: WheelSegment): void {
    if (!segment.value) {
      return;
    }
    let codes: SavedPromoCode[] = [];
    try {
      const raw = AppStorage.get('savedPromoCodes') as string;
      if (raw) {
        const parsed = JSON.parse(raw) as SavedPromoCode[];
        if (Array.isArray(parsed)) {
          codes = parsed.filter(item =>
          item && typeof item.code === 'string' && typeof item.discountPercent === 'number'
          );
        }
      }
    } catch (err) {
      codes = [];
    }
    const exists = codes.some(item => item.code.toLowerCase() === segment.value.toLowerCase());
    if (!exists) {
      codes.unshift({
        code: segment.value,
        discountPercent: segment.discountPercent,
        description: segment.description
      });
      AppStorage.setOrCreate('savedPromoCodes', JSON.stringify(codes));
    }
  }

  spin(): void {
    if (this.isSpinning || this.hasSpun) {
      return;
    }
    this.isSpinning = true;
    try {
      vibrator.startVibration({
        type: 'time',
        duration: 50
      }, { id: 0, usage: 'touch' });
    } catch (err) {
      console.info('Vibration not available');
    }
    const randomSegment = pickSegmentIndexByWeight(this.segments);
    const centerAngle = getSegmentCenterAngle(this.segments, randomSegment);
    const targetRotation = 360 * 5 + (360 - centerAngle);
    this.getUIContext()?.animateTo({
      duration: 4000,
      curve: Curve.EaseOut,
      onFinish: () => {
        this.isSpinning = false;
        this.hasSpun = true;
        this.wonPrize = this.segments[randomSegment].value;
        this.savePrize(this.segments[randomSegment]);
        try {
          vibrator.startVibration({
            type: 'time',
            duration: 200
          }, { id: 0, usage: 'alarm' });
        } catch (err) {
          console.info('Vibration not available');
        }
        setTimeout(() => {
          this.showPrize = true;
          this.startConfetti();
        }, 500);
      }
    }, () => {
      this.rotation = targetRotation;
    });
  }

  build() {
    Column() {
      Scroll() {
        Column() {
          if (!this.showPrize) {
            Column() {
              Column() {
                Button({ type: ButtonType.Circle }) {
                  Text('X')
                    .fontSize(14)
                    .fontColor('#888888')
                }
                .width(12)
                .height(12)
                .backgroundColor('#1A1A2E')
                .onClick(() => {
                  this.controller?.close();
                })
              }
              .width('70%')

              Stack() {
                // Wheel container
                Stack() {
                  Canvas(this.wheelContext)
                    .width(this.wheelSize)
                    .height(this.wheelSize)
                    .onReady(() => {
                      this.drawWheel();
                    })
                  ForEach(this.segments, (segment: WheelSegment, index: number) => {
                    Text(getSegmentLabelText(segment))
                      .fontSize(10)
                      .fontWeight(FontWeight.Bold)
                      .fontColor(Color.White)
                      .position({
                        x: getLabelPosition(this.segments, index, this.wheelSize).x,
                        y: getLabelPosition(this.segments, index, this.wheelSize).y
                      })
                      .backgroundColor('#80000000')
                      .borderRadius(8)
                      .padding({
                        left: 4,
                        right: 4,
                        top: 2,
                        bottom: 2
                      })
                  }, (item: string, index: number) => item)
                }
                .width(this.wheelSize)
                .height(this.wheelSize)
                .rotate({ angle: this.rotation })
                .borderRadius(this.wheelSize / 2)
                .clip(true)

                // Outer ring
                Stack()
                  .width(this.wheelSize + 10)
                  .height(this.wheelSize + 10)
                  .borderRadius((this.wheelSize + 10) / 2)
                  .border({ width: 4, color: '#F1C40F', style: BorderStyle.Solid })
                  .shadow({
                    radius: 10,
                    color: '#40F59E0B',
                    offsetX: 0,
                    offsetY: 4
                  })
                  .position({ x: -5, y: -5 })
                // Center button
                Button({ type: ButtonType.Circle }) {
                  Text(this.isSpinning ? '...' : 'SPIN')
                    .fontSize(12)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(Color.White)
                }
                .width(54)
                .height(54)
                .backgroundColor('#E67E22')
                .shadow({
                  radius: 8,
                  color: '#40000000',
                  offsetX: 0,
                  offsetY: 4
                })
                .enabled(!this.isSpinning && !this.hasSpun)
                .scale({ x: this.pulseScale * this.bounceScale, y: this.pulseScale * this.bounceScale })
                .animation({ duration: 350, curve: Curve.EaseInOut })
                .onClick(() => {
                  this.triggerBounce();
                  this.spin();
                })

                // Pointer
                Stack() {
                  Polygon()
                    .width(16)
                    .height(24)
                    .points([[8, 0], [0, 24], [16, 24]])
                    .fill('#E67E22')
                }
                .position({ x: (this.wheelSize / 2) - 8, y: this.wheelSize - 12 })
                .rotate({ angle: 180, centerX: 8, centerY: 12 })
              }
              .width(this.wheelSize)
              .height(this.wheelSize)
              .margin({ top: 16 })

              Text('Tap SPIN to try your luck!')
                .fontSize(10)
                .fontColor('#666666')
                .margin({ top: 14 })
            }
            .width('100%')
          } else {
            Stack() {
              // Confetti layer
              ForEach(this.confettiPieces, (piece: ConfettiPiece) => {
                Stack()
                  .width(piece.size)
                  .height(piece.size)
                  .backgroundColor(piece.color)
                  .rotate({ angle: 45 + this.confettiSpin })
                  .position({ x: piece.x, y: piece.y })
                  .translate({ x: this.confettiDrift, y: this.confettiOffset })
                  .opacity(this.confettiOpacity)
              }, (item: string, index: number) => item)
              Column() {
                if (this.wonPrize) {
                  Text('GIFT')
                    .fontSize(20)
                    .margin({ bottom: 5 })
                  Text('Congratulations!')
                    .fontSize(18)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#E67E22')
                  Text('You won a discount!')
                    .fontSize(12)
                    .fontColor('#888888')
                    .margin({ top: 6 })
                  Column() {
                    Text('Your code:')
                      .fontSize(10)
                      .fontColor('#666666')
                    Text(this.wonPrize)
                      .fontSize(24)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#E67E22')
                      .margin({ top: 4 })
                  }
                  .width('100%')
                  .padding(14)
                  .margin({ top: 6 })
                  .backgroundColor('#2D1A0D')
                  .borderRadius(12)
                  .border({ width: 2, color: '#E67E22', style: BorderStyle.Dashed })

                  Button('Copy & Close')
                    .width('100%')
                    .height(42)
                    .backgroundColor('#E67E22')
                    .fontColor(Color.White)
                    .borderRadius(22)
                    .margin({ top: 8 })
                    .onClick(() => {
                      this.onPrizeWon && this.onPrizeWon(this.wonPrize);
                      this.controller?.close();
                    })
                } else {
                  Text(':(')
                    .fontSize(40)
                    .margin({ bottom: 10 })
                  Text('Better luck next time!')
                    .fontSize(16)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#888888')
                  Text('Come back tomorrow for another spin')
                    .fontSize(11)
                    .fontColor('#666666')
                    .margin({ top: 6 })
                  Button('Close')
                    .width('100%')
                    .height(42)
                    .backgroundColor('#1A1A2E')
                    .fontColor(Color.White)
                    .borderRadius(22)
                    .margin({ top: 18 })
                    .onClick(() => {
                      this.controller?.close();
                    })
                }
              }
              .width('100%')
            }
            .width('100%')
          }
        }
        .width('100%')
        .padding(16)
      }
      .scrollable(ScrollDirection.None)
      .scrollBar(BarState.Off)
    }
    .width('98%')
    .height('98%')
    .backgroundColor('#0D0D0D')
    .borderRadius(20)
    .shadow({
      radius: 16,
      color: '#40000000',
      offsetX: 0,
      offsetY: 8
    })
  }
}
