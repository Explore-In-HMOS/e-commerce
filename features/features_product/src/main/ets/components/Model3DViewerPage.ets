import { Camera, SceneResourceFactory, Scene, Node } from '@kit.ArkGraphics3D';
import { AppConstants } from 'commons_lib';

interface Model3DViewerParams {
  productId: number;
  productTitle: string;
  modelPath: string;
}

@Component
export struct Model3DViewerPage {
  scene: Scene | null = null;
  @State sceneOpt: SceneOptions | null = null;
  @State isLoading: boolean = true;
  @State loadError: boolean = false;
  @State productId: number = 0;
  @State productTitle: string = '';
  @State modelPath: string = '';
  cam: Camera | null = null;
  rootNode: Node | null = null;
  @Consume('pageInfos') pageInfos: NavPathStack;

  // Camera orbit parameters
  @State orbitRadius: number = 5;
  @State orbitTheta: number = 0;
  @State orbitPhi: number = 90;

  // Gesture previous values
  private lastTheta: number = 0;
  private lastPhi: number = 90;
  private lastRadius: number = 5;

  loadModel(): void {
    if (this.scene === null && this.productId > 0) {
      this.isLoading = true;
      this.loadError = false;

      const modelPath = this.modelPath || `images/products/${this.productId}/model.glb`;

      Scene.load($rawfile(modelPath))
        .then(async (result: Scene) => {
          this.scene = result;
          const rf: SceneResourceFactory = this.scene.getResourceFactory();

          this.cam = await rf.createCamera({ 'name': 'Camera' });
          this.cam.enabled = true;

          if (this.scene.root) {
            this.rootNode = this.scene.root;
          }

          this.resetCamera();
          this.sceneOpt = { scene: this.scene, modelType: ModelType.SURFACE } as SceneOptions;
          this.isLoading = false;
        })
        .catch((error: Error) => {
          console.error(`3D Model load failed: ${error.message}`);
          this.isLoading = false;
          this.loadError = true;
        });
    }
  }

  updateCamera(): void {
    if (this.cam) {
      const phi = this.orbitPhi * Math.PI / 180;
      const theta = this.orbitTheta * Math.PI / 180;

      this.cam.position.x = this.orbitRadius * Math.sin(phi) * Math.sin(theta);
      this.cam.position.y = this.orbitRadius * Math.cos(phi);
      this.cam.position.z = this.orbitRadius * Math.sin(phi) * Math.cos(theta);

      this.cam.rotation.y = this.orbitTheta * Math.PI / 180;
      this.cam.rotation.x = (this.orbitPhi - 90) * Math.PI / 180;
    }
  }

  resetCamera(): void {
    this.orbitRadius = 5;
    this.orbitTheta = 0;
    this.orbitPhi = 90;
    this.updateCamera();
  }

  build() {
    NavDestination() {
      Column() {
        // Header
        Row() {
          Button() {
            Text('<')
              .fontSize(18)
              .fontColor(Color.White)
          }
          .width(36)
          .height(36)
          .backgroundColor('#1A1A2E')
          .borderRadius(18)
          .onClick(() => {
            this.pageInfos.pop();
          })

          Text('3D View')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          Button() {
            Text('Reset')
              .fontSize(12)
              .fontColor(AppConstants.PRIMARY_COLOR)
          }
          .width(50)
          .height(36)
          .backgroundColor('transparent')
          .onClick(() => {
            this.resetCamera();
          })
        }
        .width('100%')
        .padding({ left: 12, right: 12, top: 8, bottom: 8 })
        .backgroundColor('#0D0D0D')

        // Product title
        if (this.productTitle) {
          Text(this.productTitle)
            .fontSize(12)
            .fontColor('#888888')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })
            .width('100%')
            .backgroundColor('#1A1A2E')
        }

        // 3D Viewer
        Column() {
          if (this.isLoading) {
            Column() {
              LoadingProgress()
                .width(48)
                .height(48)
                .color(AppConstants.PRIMARY_COLOR)

              Text('Loading 3D Model...')
                .fontSize(12)
                .fontColor('#888888')
                .margin({ top: 16 })
            }
            .width('100%')
            .height('100%')
            .justifyContent(FlexAlign.Center)
          } else if (this.loadError) {
            Column() {
              Text('X')
                .fontSize(48)
                .fontColor('#E74C3C')

              Text('3D Model not available')
                .fontSize(16)
                .fontColor('#888888')
                .margin({ top: 16 })

              Text('This product does not have a 3D model yet')
                .fontSize(12)
                .fontColor('#666666')
                .margin({ top: 8 })

              Button('Go Back')
                .fontSize(14)
                .fontColor('#0D0D0D')
                .backgroundColor(AppConstants.PRIMARY_COLOR)
                .borderRadius(20)
                .height(40)
                .margin({ top: 24 })
                .onClick(() => {
                  this.pageInfos.pop();
                })
            }
            .width('100%')
            .height('100%')
            .justifyContent(FlexAlign.Center)
          } else if (this.sceneOpt) {
            Column() {
              // Camera info
              Text(`Zoom: ${this.orbitRadius.toFixed(1)} | H: ${this.orbitTheta.toFixed(0)}deg | V: ${this.orbitPhi.toFixed(0)}deg`)
                .fontSize(10)
                .fontColor('#666666')
                .padding(8)

              // 3D Component
              Component3D(this.sceneOpt)
                .width('100%')
                .layoutWeight(1)
                .gesture(
                  GestureGroup(GestureMode.Parallel,
                    // Rotation - single finger drag
                    PanGesture({ fingers: 1 })
                      .onActionStart(() => {
                        this.lastTheta = this.orbitTheta;
                        this.lastPhi = this.orbitPhi;
                      })
                      .onActionUpdate((event: GestureEvent) => {
                        if (event) {
                          this.orbitTheta = this.lastTheta + event.offsetX * 0.3;
                          const newPhi = this.lastPhi + event.offsetY * 0.3;
                          this.orbitPhi = Math.max(10, Math.min(170, newPhi));
                          this.updateCamera();
                        }
                      }),

                    // Zoom - pinch gesture
                    PinchGesture()
                      .onActionStart(() => {
                        this.lastRadius = this.orbitRadius;
                      })
                      .onActionUpdate((event: GestureEvent) => {
                        if (event) {
                          this.orbitRadius = this.lastRadius / event.scale;
                          this.orbitRadius = Math.max(1, Math.min(20, this.orbitRadius));
                          this.updateCamera();
                        }
                      })
                  )
                )
            }
            .width('100%')
            .height('100%')
          }
        }
        .width('100%')
        .layoutWeight(1)
        .backgroundColor('#1A1A2E')

        // Instructions
        if (this.sceneOpt && !this.isLoading && !this.loadError) {
          Column() {
            Text('Drag to rotate | Pinch to zoom')
              .fontSize(11)
              .fontColor('#888888')
          }
          .width('100%')
          .padding(12)
          .backgroundColor('#0D0D0D')
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#0D0D0D')
    }
    .hideTitleBar(true)
    .onReady((context: NavDestinationContext) => {
      const params = context.pathInfo.param as Model3DViewerParams;
      if (params) {
        this.productId = params.productId;
        this.productTitle = params.productTitle || '';
        this.modelPath = params.modelPath || '';
      }
      console.info(`Model3DViewerPage ready, productId: ${this.productId}`);
      this.loadModel();
    })
  }
}
