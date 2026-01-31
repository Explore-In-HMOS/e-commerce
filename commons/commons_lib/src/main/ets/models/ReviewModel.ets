// Review and Rating model and manager

export interface Review {
  id: string;
  productId: number;
  userId: string;
  userName: string;
  rating: number; // 1-5
  title: string;
  comment: string;
  date: string;
  helpful: number;
  images: string[];
  verified: boolean;
}

export interface ProductRating {
  productId: number;
  averageRating: number;
  totalReviews: number;
  ratingDistribution: number[]; // [1-star count, 2-star, 3-star, 4-star, 5-star]
}

// Review Manager singleton
export class ReviewManager {
  private static instance: ReviewManager;
  private reviews: Map<number, Review[]> = new Map();
  private userReviews: Map<string, Review[]> = new Map();

  private constructor() {
    this.initializeSampleReviews();
  }

  static getInstance(): ReviewManager {
    if (!ReviewManager.instance) {
      ReviewManager.instance = new ReviewManager();
    }
    return ReviewManager.instance;
  }

  private initializeSampleReviews(): void {
    // Sample reviews for demonstration
    const sampleReviews: Review[] = [
      {
        id: 'rev_001',
        productId: 1,
        userId: 'user_1',
        userName: 'John D.',
        rating: 5,
        title: 'Amazing product!',
        comment: 'Exceeded my expectations. Fast delivery and great quality.',
        date: 'Jan 15, 2025',
        helpful: 12,
        images: [],
        verified: true
      },
      {
        id: 'rev_002',
        productId: 1,
        userId: 'user_2',
        userName: 'Sarah M.',
        rating: 4,
        title: 'Good value',
        comment: 'Nice product for the price. Would recommend.',
        date: 'Jan 10, 2025',
        helpful: 8,
        images: [],
        verified: true
      },
      {
        id: 'rev_003',
        productId: 1,
        userId: 'user_3',
        userName: 'Mike R.',
        rating: 3,
        title: 'Decent',
        comment: 'It works but could be better. Average quality.',
        date: 'Jan 5, 2025',
        helpful: 3,
        images: [],
        verified: false
      }
    ];

    this.reviews.set(1, sampleReviews);
  }

  getReviewsForProduct(productId: number): Review[] {
    return this.reviews.get(productId) ?? [];
  }

  getProductRating(productId: number): ProductRating {
    const productReviews = this.getReviewsForProduct(productId);

    if (productReviews.length === 0) {
      return {
        productId: productId,
        averageRating: 0,
        totalReviews: 0,
        ratingDistribution: [0, 0, 0, 0, 0]
      };
    }

    const distribution: number[] = [0, 0, 0, 0, 0];
    let totalRating = 0;

    productReviews.forEach((review: Review) => {
      totalRating += review.rating;
      if (review.rating >= 1 && review.rating <= 5) {
        distribution[review.rating - 1]++;
      }
    });

    return {
      productId: productId,
      averageRating: totalRating / productReviews.length,
      totalReviews: productReviews.length,
      ratingDistribution: distribution
    };
  }

  addReview(
    productId: number,
    userId: string,
    userName: string,
    rating: number,
    title: string,
    comment: string
  ): Review {
    const review: Review = {
      id: `rev_${Date.now()}`,
      productId: productId,
      userId: userId,
      userName: userName,
      rating: Math.min(5, Math.max(1, rating)),
      title: title,
      comment: comment,
      date: this.formatDate(new Date()),
      helpful: 0,
      images: [],
      verified: true
    };

    const productReviews = this.reviews.get(productId) ?? [];
    productReviews.unshift(review);
    this.reviews.set(productId, productReviews);

    return review;
  }

  markHelpful(reviewId: string, productId: number): void {
    const productReviews = this.reviews.get(productId);
    if (productReviews) {
      const review = productReviews.find(r => r.id === reviewId);
      if (review) {
        review.helpful++;
      }
    }
  }

  hasUserReviewed(productId: number, userId: string): boolean {
    const productReviews = this.reviews.get(productId) ?? [];
    return productReviews.some(r => r.userId === userId);
  }

  private formatDate(date: Date): string {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return `${months[date.getMonth()]} ${date.getDate()}, ${date.getFullYear()}`;
  }
}
