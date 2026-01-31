import { AppConstants } from 'commons_lib';

@Component
export struct VoiceSearchOverlay {
  @Prop voiceInput: string = '';
  onInputChange: (value: string) => void = () => {};
  onCancel: () => void = () => {};
  onApply: () => void = () => {};

  build() {
    Column() {
      Column() {
        LoadingProgress()
          .width(36)
          .height(36)
          .color(AppConstants.PRIMARY_COLOR)

        Text('Listening...')
          .fontSize(12)
          .fontColor(AppConstants.TEXT_PRIMARY)
          .margin({ top: 8 })

        TextInput({ placeholder: 'Say a command or product name', text: this.voiceInput })
          .fontSize(12)
          .fontColor(AppConstants.TEXT_PRIMARY)
          .placeholderColor(AppConstants.TEXT_SECONDARY)
          .backgroundColor('#F0F0F0')
          .borderRadius(12)
          .width('100%')
          .margin({ top: 12 })
          .onChange((value: string) => {
            this.onInputChange(value);
          })

        Row() {
          Button('Cancel')
            .fontSize(12)
            .fontColor(AppConstants.TEXT_SECONDARY)
            .backgroundColor('#EEEEEE')
            .borderRadius(16)
            .height(32)
            .layoutWeight(1)
            .onClick(() => {
              this.onCancel();
            })

          Button('Use Command')
            .fontSize(12)
            .fontColor(Color.White)
            .backgroundColor(AppConstants.PRIMARY_COLOR)
            .borderRadius(16)
            .height(32)
            .layoutWeight(1)
            .margin({ left: 8 })
            .onClick(() => {
              this.onApply();
            })
        }
        .width('100%')
        .margin({ top: 12 })
      }
      .width('85%')
      .padding(16)
      .backgroundColor(Color.White)
      .borderRadius(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('rgba(0,0,0,0.35)')
    .justifyContent(FlexAlign.Center)
  }
}
