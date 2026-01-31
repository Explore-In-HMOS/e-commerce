// Animation constants and configurations for the app

export class AnimationConstants {
  // Duration constants (in milliseconds)
  static readonly DURATION_FAST: number = 150;
  static readonly DURATION_NORMAL: number = 300;
  static readonly DURATION_SLOW: number = 500;
  static readonly DURATION_VERY_SLOW: number = 800;

  // Spring animation configurations
  static readonly SPRING_BOUNCE: AnimateParam = {
    duration: 400,
    curve: Curve.EaseOut,
    iterations: 1,
    playMode: PlayMode.Normal
  };

  static readonly SPRING_SMOOTH: AnimateParam = {
    duration: 300,
    curve: Curve.EaseInOut,
    iterations: 1,
    playMode: PlayMode.Normal
  };

  // Fade animations
  static readonly FADE_IN: AnimateParam = {
    duration: 250,
    curve: Curve.EaseIn,
    iterations: 1,
    playMode: PlayMode.Normal
  };

  static readonly FADE_OUT: AnimateParam = {
    duration: 200,
    curve: Curve.EaseOut,
    iterations: 1,
    playMode: PlayMode.Normal
  };

  // Scale animations for buttons
  static readonly BUTTON_PRESS: AnimateParam = {
    duration: 100,
    curve: Curve.EaseOut,
    iterations: 1,
    playMode: PlayMode.Normal
  };

  // Slide animations
  static readonly SLIDE_IN: AnimateParam = {
    duration: 300,
    curve: Curve.EaseOut,
    iterations: 1,
    playMode: PlayMode.Normal
  };

  // Badge bounce animation
  static readonly BADGE_BOUNCE: AnimateParam = {
    duration: 400,
    curve: Curve.EaseOut,
    iterations: 1,
    playMode: PlayMode.Normal
  };

  // Loading pulse animation
  static readonly PULSE: AnimateParam = {
    duration: 1000,
    curve: Curve.EaseInOut,
    iterations: -1,
    playMode: PlayMode.Alternate
  };

  // Success checkmark animation
  static readonly SUCCESS: AnimateParam = {
    duration: 500,
    curve: Curve.EaseOut,
    iterations: 1,
    playMode: PlayMode.Normal
  };
}

// Animation helper functions
export function createBounceAnimation(scale: number = 1.2): AnimateParam {
  return {
    duration: 300,
    curve: Curve.EaseOut,
    iterations: 1,
    playMode: PlayMode.Normal
  };
}

export function createShakeAnimation(): AnimateParam {
  return {
    duration: 500,
    curve: Curve.Linear,
    iterations: 1,
    playMode: PlayMode.Normal
  };
}
