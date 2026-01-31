import { AppConstants } from 'commons_lib';

@Component
export struct ProductRating {
  @Prop starScore: number = 0;
  @Prop voteCount: number = 0;
  private starSlots: number[] = [0, 1, 2, 3, 4];

  build() {
    Row() {
      Row() {
        ForEach(this.starSlots, (index: number) => {
          Text(this.starSymbol(index))
            .fontSize(12)
            .fontColor(this.starColor(index))
            .opacity(this.starOpacity(index))
            .margin({ right: 2 })
        }, (index: number) => index.toString())
      }

      Text(`${this.starScore.toFixed(1)} (${this.voteCount} reviews)`)
        .fontSize(12)
        .fontColor(AppConstants.DETAIL_TEXT_SECONDARY)
        .margin({ left: 6 })
    }
    .justifyContent(FlexAlign.Center)
    .margin({ bottom: 24 })
  }

  private starSymbol(index: number): string {
    return this.starScore >= index + 1 ? '*' : ' ';
  }

  private starColor(index: number): string {
    return this.starScore >= index + 1 ? AppConstants.DETAIL_STAR_ACTIVE : AppConstants.DETAIL_STAR_INACTIVE;
  }

  private starOpacity(index: number): number {
    const diff: number = this.starScore - index;
    if (diff >= 1) {return 1;}
    if (diff > 0) {return 0.5;}
    return 1;
  }
}
