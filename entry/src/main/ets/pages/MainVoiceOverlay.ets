@Component
export struct MainVoiceOverlay {
  @Link voiceInput: string;
  @Prop isListening: boolean = false;
  onClose: () => void = () => {};
  onExecute: () => void = () => {};
  onQuickNav: (page: string) => void = () => {};

  build() {
    Column() {
      Column() {
        Row() {
          Text('Voice Command').fontSize(16).fontWeight(FontWeight.Bold).fontColor(Color.White)
          Blank()
          Button() {
            Text('X').fontSize(14).fontColor('#888888')
          }
          .width(28).height(28).backgroundColor('#1A1A2E').borderRadius(14)
          .onClick(() => { this.onClose(); })
        }.width('100%').margin({ bottom: 16 })

        if (this.isListening) {
          LoadingProgress().width(40).height(40).color('#4ECDC4')
          Text('Listening...').fontSize(12).fontColor(Color.White).margin({ top: 8 })
        }

        TextInput({ placeholder: 'Say: "Go to cart", "Search earbuds"', text: this.voiceInput })
          .fontSize(12)
          .fontColor(Color.White)
          .placeholderColor('#666666')
          .backgroundColor('#1A1A2E')
          .borderRadius(12)
          .width('100%')
          .height(44)
          .margin({ top: 16 })
          .onChange((value: string) => { this.voiceInput = value; })

        Text('Quick Navigate:').fontSize(11).fontColor('#888888')
          .margin({ top: 16, bottom: 8 }).alignSelf(ItemAlign.Start)

        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(['Home', 'Search', 'Cart', 'Orders', 'Favorites', 'Rewards'], (page: string) => {
            Button(page)
              .fontSize(10).fontColor(Color.White).backgroundColor('#1A1A2E')
              .borderRadius(14).height(28).margin({ right: 6, bottom: 6 })
              .onClick(() => { this.onQuickNav(page); })
          }, (item: string) => item)
        }.width('100%')

        Row() {
          Button('Cancel')
            .fontSize(12).fontColor('#888888').backgroundColor('#1A1A2E')
            .borderRadius(16).height(36).layoutWeight(1)
            .onClick(() => { this.onClose(); })
          Button('Execute')
            .fontSize(12).fontColor('#0D0D0D').backgroundColor('#4ECDC4')
            .borderRadius(16).height(36).layoutWeight(1).margin({ left: 8 })
            .onClick(() => { this.onExecute(); })
        }.width('100%').margin({ top: 16 })
      }
      .width('85%')
      .padding(16)
      .backgroundColor('#0D0D0D')
      .borderRadius(16)
      .border({ width: 1, color: '#1A1A2E' })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('rgba(0,0,0,0.7)')
    .justifyContent(FlexAlign.Center)
  }
}
