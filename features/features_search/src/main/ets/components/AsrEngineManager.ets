import { speechRecognizer } from '@kit.CoreSpeechKit';
import { i18n } from '@kit.LocalizationKit';

export class AsrEngineManager {
  private asrEngine: speechRecognizer.SpeechRecognitionEngine | null = null;
  private sessionId: string = '123456';

  getSessionId(): string {
    return this.sessionId;
  }

  getEngine(): speechRecognizer.SpeechRecognitionEngine | null {
    return this.asrEngine;
  }

  getSpeechLanguage(): string {
    try {
      const locale = i18n.System.getSystemRegion();
      if (locale && locale.trim().length > 0) {
        const normalized = locale.replace('_', '-');
        const parts = normalized.split('-');
        const lang = parts[0].toLowerCase();

        if (lang === 'zh') {
          return 'zh-CN';
        } else if (lang === 'en') {
          return 'en-US';
        }
      }
    } catch (err) {
      console.info('Unable to read system locale');
    }
    return 'en-US';
  }

  async createEngine(): Promise<boolean> {
    if (this.asrEngine) {
      try {
        this.asrEngine.shutdown();
      } catch (e) {
        console.error(`Shutdown error: ` + JSON.stringify(e));
      }
      this.asrEngine = null;
    }

    const language = this.getSpeechLanguage();
    try {
      this.asrEngine = await this.initAsrEngine(language);
      return true;
    } catch (error) {
      console.error(`Failed to create ASR engine: ` + JSON.stringify(error));
      return false;
    }
  }

  private initAsrEngine(language: string): Promise<speechRecognizer.SpeechRecognitionEngine> {
    return new Promise((resolve, reject) => {
      const candidates: string[] = language === 'zh-CN' ? ['zh-CN', 'en-US'] : ['en-US', 'zh-CN'];
      this.tryCreateEngine(candidates, 0, resolve, reject);
    });
  }

  private tryCreateEngine(
    candidates: string[],
    index: number,
    resolve: (engine: speechRecognizer.SpeechRecognitionEngine) => void,
    reject: (error: Error) => void
  ): void {
    if (index >= candidates.length) {
      reject(new Error('ASR engine init failed for all candidate languages'));
      return;
    }

    const candidate = candidates[index];
    const locate = candidate === 'zh-CN' ? 'CN' : 'US';

    const extraParam: Record<string, Object> = { 'locate': locate, 'recognizerMode': 'short' };
    const initParamsInfo: speechRecognizer.CreateEngineParams = {
      language: candidate,
      online: 1,
      extraParams: extraParam
    };

    try {
      speechRecognizer.createEngine(initParamsInfo, (err, engine) => {
        if (!err && engine) {
          resolve(engine);
        } else {
          this.tryOfflineEngine(candidate, locate, candidates, index, resolve, reject);
        }
      });
    } catch (error) {
      this.tryCreateEngine(candidates, index + 1, resolve, reject);
    }
  }

  private tryOfflineEngine(
    candidate: string,
    locate: string,
    candidates: string[],
    index: number,
    resolve: (engine: speechRecognizer.SpeechRecognitionEngine) => void,
    reject: (error: Error) => void
  ): void {
    const extraParam: Record<string, Object> = { 'locate': locate, 'recognizerMode': 'short' };
    const offlineParams: speechRecognizer.CreateEngineParams = {
      language: candidate,
      online: 0,
      extraParams: extraParam
    };

    try {
      speechRecognizer.createEngine(offlineParams, (err, engine) => {
        if (!err && engine) {
          resolve(engine);
        } else {
          this.tryCreateEngine(candidates, index + 1, resolve, reject);
        }
      });
    } catch (error) {
      this.tryCreateEngine(candidates, index + 1, resolve, reject);
    }
  }

  setListener(listener: speechRecognizer.RecognitionListener): void {
    this.asrEngine?.setListener(listener);
  }

  startListening(): void {
    const audioParam: speechRecognizer.AudioInfo = {
      audioType: 'pcm',
      sampleRate: 16000,
      soundChannel: 1,
      sampleBit: 16
    };

    const recognizerParams: speechRecognizer.StartParams = {
      sessionId: this.sessionId,
      audioInfo: audioParam
    };

    this.asrEngine?.startListening(recognizerParams);
  }

  writeAudio(sessionId: string, data: Uint8Array): void {
    this.asrEngine?.writeAudio(sessionId, data);
  }

  finish(): void {
    try {
      this.asrEngine?.finish(this.sessionId);
    } catch (err) {
      console.error(`Finish failed: ` + JSON.stringify(err));
    }
  }

  shutdown(): void {
    if (this.asrEngine) {
      try {
        this.asrEngine.shutdown();
      } catch (error) {
        console.error(`Failed to shutdown ASR engine: ` + JSON.stringify(error));
      }
      this.asrEngine = null;
    }
  }
}
