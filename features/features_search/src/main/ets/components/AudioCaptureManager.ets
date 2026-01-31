import { audio } from '@kit.AudioKit';

export class AudioCaptureManager {
  private audioCapturer: audio.AudioCapturer | null = null;
  private audioReadCallback: ((buffer: ArrayBuffer) => void) | null = null;
  private canCapture: boolean = false;

  async init(): Promise<void> {
    const audioStreamInfo: audio.AudioStreamInfo = {
      samplingRate: audio.AudioSamplingRate.SAMPLE_RATE_16000,
      channels: audio.AudioChannel.CHANNEL_1,
      sampleFormat: audio.AudioSampleFormat.SAMPLE_FORMAT_S16LE,
      encodingType: audio.AudioEncodingType.ENCODING_TYPE_RAW
    };

    const audioCapturerInfo: audio.AudioCapturerInfo = {
      source: audio.SourceType.SOURCE_TYPE_MIC,
      capturerFlags: 0
    };

    const audioCapturerOptions: audio.AudioCapturerOptions = {
      streamInfo: audioStreamInfo,
      capturerInfo: audioCapturerInfo
    };

    this.audioCapturer = await audio.createAudioCapturer(audioCapturerOptions);
    this.audioCapturer.on('audioInterrupt', () => {});
  }

  async startCapture(sessionId: string, writeAudio: (sessionId: string, data: Uint8Array) => void): Promise<boolean> {
    const capturer = this.audioCapturer;
    if (!capturer) {
      return false;
    }

    const validStates: audio.AudioState[] = [
      audio.AudioState.STATE_PREPARED,
      audio.AudioState.STATE_PAUSED,
      audio.AudioState.STATE_STOPPED
    ];

    if (!validStates.includes(capturer.state)) {
      return false;
    }

    this.canCapture = true;

    if (this.audioReadCallback) {
      capturer.off('readData', this.audioReadCallback);
    }

    this.audioReadCallback = (buffer: ArrayBuffer) => {
      if (!this.canCapture) {
        return;
      }
      const uint8Array = new Uint8Array(buffer);
      writeAudio(sessionId, uint8Array);
    };

    capturer.on('readData', this.audioReadCallback);
    await capturer.start();
    return true;
  }

  async cleanup(): Promise<void> {
    this.canCapture = false;
    const capturer = this.audioCapturer;

    if (capturer) {
      try {
        if (this.audioReadCallback) {
          capturer.off('readData', this.audioReadCallback);
          this.audioReadCallback = null;
        }
        const state = capturer.state;
        if (state === audio.AudioState.STATE_RUNNING || state === audio.AudioState.STATE_PAUSED) {
          await capturer.stop();
        }
        await capturer.release();
      } catch (error) {
        console.error(`Error cleaning up AudioCapturer: ` + JSON.stringify(error));
      } finally {
        this.audioCapturer = null;
      }
    }
  }

  stopCapture(): void {
    this.canCapture = false;
  }
}
