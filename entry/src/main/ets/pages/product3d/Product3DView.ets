// 3D Product View Component using ArkGraphics3D
// Allows users to view products in 3D with rotation and zoom

import { AppConstants } from 'commons_lib';

@Component
export struct Product3DView {
  @State rotationX: number = 0;
  @State rotationY: number = 0;
  @State scaleValue: number = 1.0;
  @State isLoading: boolean = true;
   showControls: boolean = true;

  @Prop productId: number = 0;
  @Prop productName: string = '';
  onClose: () => void = () => {};

  // Touch tracking for rotation
  private lastX: number = 0;
  private lastY: number = 0;
  private isPanning: boolean = false;

  // 3D Scene settings
  private readonly minScale: number = 0.5;
  private readonly maxScale: number = 2.0;
  private readonly rotationSpeed: number = 0.5;

  aboutToAppear(): void {
    // Simulate loading 3D model
    setTimeout(() => {
      this.isLoading = false;
    }, 1500);
  }

  build() {
    Stack() {
      // 3D Viewport
      Column() {
        if (this.isLoading) {
          // Loading State
          Column() {
            LoadingProgress()
              .width(40)
              .height(40)
              .color(AppConstants.PRIMARY_COLOR)

            Text('Loading 3D Model...')
              .fontSize(12)
              .fontColor(AppConstants.TEXT_SECONDARY)
              .margin({ top: 12 })
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
        } else {
          // 3D Canvas Area
          Stack() {
            // Background gradient for 3D effect
            Column()
              .width('100%')
              .height('100%')
              .linearGradient({
                direction: GradientDirection.Top,
                colors: [['#1A1A1A', 0], ['#2D2D2D', 0.5], ['#1A1A1A', 1]]
              })

            // 3D Product Placeholder (simulated with transforms)
            Column() {
              // Product Image with 3D transform effect
              Image($rawfile(`images/products/${this.productId || 1}/1.png`))
                .width(150)
                .height(150)
                .objectFit(ImageFit.Contain)
                .rotate({
                  x: 1,
                  y: 0,
                  z: 0,
                  angle: this.rotationX
                })
                .rotate({
                  x: 0,
                  y: 1,
                  z: 0,
                  angle: this.rotationY
                })
                .scale({ x: this.scaleValue, y: this.scaleValue })
                .shadow({
                  radius: 20,
                  color: 'rgba(255, 107, 0, 0.3)',
                  offsetX: 0,
                  offsetY: 10
                })

              // Product Name
              Text(this.productName)
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppConstants.TEXT_PRIMARY)
                .margin({ top: 16 })

              // Rotation indicator
              Text(`X: ${this.rotationX.toFixed(0)}° Y: ${this.rotationY.toFixed(0)}°`)
                .fontSize(10)
                .fontColor(AppConstants.TEXT_SECONDARY)
                .margin({ top: 4 })
            }
            .width('100%')
            .height('100%')
            .justifyContent(FlexAlign.Center)
          }
          .width('100%')
          .layoutWeight(1)
          .gesture(
            GestureGroup(GestureMode.Parallel,
              // Pan gesture for rotation
              PanGesture()
                .onActionStart((event: GestureEvent) => {
                  this.isPanning = true;
                  this.lastX = event.offsetX;
                  this.lastY = event.offsetY;
                })
                .onActionUpdate((event: GestureEvent) => {
                  if (this.isPanning) {
                    const deltaX = event.offsetX - this.lastX;
                    const deltaY = event.offsetY - this.lastY;

                    this.rotationY += deltaX * this.rotationSpeed;
                    this.rotationX += deltaY * this.rotationSpeed;

                    // Clamp X rotation
                    this.rotationX = Math.max(-60, Math.min(60, this.rotationX));

                    this.lastX = event.offsetX;
                    this.lastY = event.offsetY;
                  }
                })
                .onActionEnd(() => {
                  this.isPanning = false;
                }),

              // Pinch gesture for zoom
              PinchGesture()
                .onActionUpdate((event: GestureEvent) => {
                  this.scaleValue = Math.max(this.minScale, Math.min(this.maxScale, event.scale));
                })
            )
          )
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor(AppConstants.BACKGROUND_COLOR)

      // Header with close button
      Row() {
        Button() {
          Image($r('app.media.icon_close'))
            .width(20)
            .height(20)
            .fillColor(AppConstants.TEXT_PRIMARY)
        }
        .width(32)
        .height(32)
        .backgroundColor('rgba(0,0,0,0.5)')
        .borderRadius(16)
        .onClick(() => {
          this.onClose();
        })

        Text('3D View')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppConstants.TEXT_PRIMARY)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        // Reset view button
        Button() {
          Image($r('app.media.icon_reset'))
            .width(20)
            .height(20)
            .fillColor(AppConstants.TEXT_PRIMARY)
        }
        .width(32)
        .height(32)
        .backgroundColor('rgba(0,0,0,0.5)')
        .borderRadius(16)
        .onClick(() => {
          this.resetView();
        })
      }
      .width('100%')
      .padding(8)
      .position({ x: 0, y: 0 })

      // Bottom Controls
      if (this.showControls && !this.isLoading) {
        Column() {
          // Zoom controls
          Row() {
            Button('-')
              .width(36)
              .height(36)
              .fontSize(18)
              .fontColor(AppConstants.TEXT_PRIMARY)
              .backgroundColor(AppConstants.SURFACE_COLOR)
              .borderRadius(18)
              .onClick(() => {
                this.scaleValue = Math.max(this.minScale, this.scaleValue - 0.1);
              })

            // Zoom indicator
            Column() {
              Text('Zoom')
                .fontSize(10)
                .fontColor(AppConstants.TEXT_SECONDARY)
              Text((this.scaleValue * 100).toFixed(0) + '%')
                .fontSize(12)
                .fontColor(AppConstants.TEXT_PRIMARY)
            }
            .margin({ left: 16, right: 16 })

            Button('+')
              .width(36)
              .height(36)
              .fontSize(18)
              .fontColor(AppConstants.TEXT_PRIMARY)
              .backgroundColor(AppConstants.SURFACE_COLOR)
              .borderRadius(18)
              .onClick(() => {
                this.scaleValue = Math.min(this.maxScale, this.scaleValue + 0.1);
              })
          }

          // Instructions
          Text('Drag to rotate • Pinch to zoom')
            .fontSize(10)
            .fontColor(AppConstants.TEXT_SECONDARY)
            .margin({ top: 8 })
        }
        .width('100%')
        .padding(12)
        .backgroundColor('rgba(0,0,0,0.7)')
        .position({ x: 0, y: '100%' })
        .translate({ y: -80 })
      }
    }
    .width('100%')
    .height('100%')
  }

  resetView(): void {
    this.getUIContext()?.animateTo({
      duration: 300,
      curve: Curve.EaseOut
    }, () => {
      this.rotationX = 0;
      this.rotationY = 0;
      this.scaleValue = 1.0;
    });
  }
}

// 3D View Button Component for Product Detail Page
@Component
export struct View3DButton {
  onTap: () => void = () => {};

  build() {
    Button() {
      Row() {
        Image($r('app.media.icon_3d'))
          .width(16)
          .height(16)
          .fillColor(Color.White)

        Text('View in 3D')
          .fontSize(12)
          .fontColor(Color.White)
          .margin({ left: 6 })
      }
    }
    .height(32)
    .backgroundColor(AppConstants.PRIMARY_COLOR)
    .borderRadius(16)
    .padding({ left: 12, right: 12 })
    .onClick(() => {
      this.onTap();
    })
  }
}
