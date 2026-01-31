import { cryptoFramework } from '@kit.CryptoArchitectureKit';

// Mobile Connection Service - Simulates connection between watch and phone
export enum ConnectionStatus {
  disconnected = 'disconnected',
  connecting = 'connecting',
  connected = 'connected',
  syncing = 'syncing',
  error = 'error'
}

export interface ConnectionInfo {
  status: ConnectionStatus;
  deviceName: string;
  batteryLevel: number;
  lastSyncTime: string;
  signalStrength: number;
}

function getRandomValue(): number {
  try {
    const random = cryptoFramework.createRandom();
    const randomBytes = random.generateRandomSync(4);
    const view = new DataView(randomBytes.data.buffer);
    const randomUint32 = view.getUint32(0, false);
    return randomUint32 / 4294967296;
  } catch (error) {
    console.error('Random generation error:', error);
    return 1;
  }
}

export interface SyncCallback {
  onStatusChange: (status: ConnectionStatus) => void;
  onSyncComplete: () => void;
  onSyncError: (error: string) => void;
}

export class MobileConnectionService {
  private static instance: MobileConnectionService;
  private connectionInfo: ConnectionInfo;
  private callbacks: SyncCallback[] = [];
  private syncIntervalId: number = -1;
  private isSimulating: boolean = false;

  private constructor() {
    this.connectionInfo = {
      status: ConnectionStatus.disconnected,
      deviceName: '',
      batteryLevel: 0,
      lastSyncTime: '',
      signalStrength: 0
    };
  }

  static getInstance(): MobileConnectionService {
    if (!MobileConnectionService.instance) {
      MobileConnectionService.instance = new MobileConnectionService();
    }
    return MobileConnectionService.instance;
  }

  // Simulate connection to phone
  simulateConnect(deviceName: string = 'iPhone 15 Pro'): Promise<boolean> {
    return new Promise((resolve) => {
      this.connectionInfo.status = ConnectionStatus.connecting;
      this.notifyStatusChange(ConnectionStatus.connecting);

      // Simulate connection delay
      setTimeout(() => {
        const success = getRandomValue() > 0.1; // 90% success rate
        if (success) {
          this.connectionInfo = {
            status: ConnectionStatus.connected,
            deviceName: deviceName,
            batteryLevel: Math.floor(getRandomValue() * 60) + 40, // 40-100%
            lastSyncTime: this.getCurrentTimeString(),
            signalStrength: Math.floor(getRandomValue() * 3) + 2 // 2-4 bars
          };
          this.notifyStatusChange(ConnectionStatus.connected);
          this.startPeriodicSync();
          resolve(true);
        } else {
          this.connectionInfo.status = ConnectionStatus.error;
          this.notifyStatusChange(ConnectionStatus.error);
          resolve(false);
        }
      }, 1500);
    });
  }

  // Disconnect from phone
  disconnect(): void {
    this.stopPeriodicSync();
    this.connectionInfo = {
      status: ConnectionStatus.disconnected,
      deviceName: '',
      batteryLevel: 0,
      lastSyncTime: this.connectionInfo.lastSyncTime,
      signalStrength: 0
    };
    this.notifyStatusChange(ConnectionStatus.disconnected);
  }

  // Manual sync trigger
  syncNow(): Promise<boolean> {
    return new Promise((resolve) => {
      if (this.connectionInfo.status !== ConnectionStatus.connected) {
        resolve(false);
        return;
      }

      this.connectionInfo.status = ConnectionStatus.syncing;
      this.notifyStatusChange(ConnectionStatus.syncing);

      setTimeout(() => {
        const success = getRandomValue() > 0.05; // 95% success rate
        if (success) {
          this.connectionInfo.status = ConnectionStatus.connected;
          this.connectionInfo.lastSyncTime = this.getCurrentTimeString();
          this.connectionInfo.batteryLevel = Math.max(
            this.connectionInfo.batteryLevel - Math.floor(getRandomValue() * 3),
            0
          );
          this.notifyStatusChange(ConnectionStatus.connected);
          this.notifySyncComplete();
          resolve(true);
        } else {
          this.connectionInfo.status = ConnectionStatus.connected;
          this.notifyStatusChange(ConnectionStatus.connected);
          this.notifySyncError('Sync failed. Please try again.');
          resolve(false);
        }
      }, 2000);
    });
  }

  // Start periodic sync (every 30 seconds simulated)
  private startPeriodicSync(): void {
    if (this.syncIntervalId >= 0) {
      return;
    }
    this.isSimulating = true;

    // Update signal strength randomly
    this.syncIntervalId = setInterval(() => {
      if (this.connectionInfo.status === ConnectionStatus.connected) {
        this.connectionInfo.signalStrength = Math.max(
          1,
          Math.min(4, this.connectionInfo.signalStrength + (getRandomValue() > 0.5 ? 1 : -1))
        );

        // Random battery drain
        if (getRandomValue() > 0.7) {
          this.connectionInfo.batteryLevel = Math.max(0, this.connectionInfo.batteryLevel - 1);
        }
      }
    }, 10000);
  }

  private stopPeriodicSync(): void {
    if (this.syncIntervalId >= 0) {
      clearInterval(this.syncIntervalId);
      this.syncIntervalId = -1;
    }
    this.isSimulating = false;
  }

  // Get current connection info
  getConnectionInfo(): ConnectionInfo {
    return {
      status: this.connectionInfo.status,
      deviceName: this.connectionInfo.deviceName,
      batteryLevel: this.connectionInfo.batteryLevel,
      lastSyncTime: this.connectionInfo.lastSyncTime,
      signalStrength: this.connectionInfo.signalStrength
    };
  }

  isConnected(): boolean {
    return this.connectionInfo.status === ConnectionStatus.connected ||
      this.connectionInfo.status === ConnectionStatus.syncing;
  }

  getStatusText(): string {
    switch (this.connectionInfo.status) {
      case ConnectionStatus.disconnected:
        return 'Not Connected';
      case ConnectionStatus.connecting:
        return 'Connecting...';
      case ConnectionStatus.connected:
        return `Connected to ${this.connectionInfo.deviceName}`;
      case ConnectionStatus.syncing:
        return 'Syncing...';
      case ConnectionStatus.error:
        return 'Connection Error';
      default:
        return 'Unknown';
    }
  }

  getStatusColor(): string {
    switch (this.connectionInfo.status) {
      case ConnectionStatus.connected:
        return '#4CAF50';
      case ConnectionStatus.connecting:
      case ConnectionStatus.syncing:
        return '#FF9800';
      case ConnectionStatus.error:
        return '#F44336';
      default:
        return '#9E9E9E';
    }
  }

  getSignalBars(): number {
    return this.connectionInfo.signalStrength;
  }

  // Register callbacks
  registerCallback(callback: SyncCallback): void {
    this.callbacks.push(callback);
  }

  unregisterCallback(callback: SyncCallback): void {
    const index = this.callbacks.indexOf(callback);
    if (index >= 0) {
      this.callbacks.splice(index, 1);
    }
  }

  private notifyStatusChange(status: ConnectionStatus): void {
    this.callbacks.forEach(cb => cb.onStatusChange(status));
  }

  private notifySyncComplete(): void {
    this.callbacks.forEach(cb => cb.onSyncComplete());
  }

  private notifySyncError(error: string): void {
    this.callbacks.forEach(cb => cb.onSyncError(error));
  }

  private getCurrentTimeString(): string {
    const now = new Date();
    const hours = now.getHours();
    const minutes = now.getMinutes();
    const ampm = hours >= 12 ? 'PM' : 'AM';
    const displayHours = hours % 12 || 12;
    const displayMinutes = minutes.toString().padStart(2, '0');
    return `${displayHours}:${displayMinutes} ${ampm}`;
  }
}
