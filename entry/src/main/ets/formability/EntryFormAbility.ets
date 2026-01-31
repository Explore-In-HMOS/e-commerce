import {
  FormExtensionAbility,
  formBindingData,
  formProvider
} from '@kit.FormKit';
import { Want } from '@kit.AbilityKit';

/* ---------------- Interfaces ---------------- */

interface OrderStatusFormData {
  hasActiveOrder: boolean;
  orderNumber: string;
  orderStatus: string;
  statusColor: string;
  estimatedDelivery: string;
  itemCount: number;
  progressPercent: number;
}

interface QuickActionFormData {
  cartCount: number;
  hasNotification: boolean;
}

interface FlashSaleFormData {
  isActive: boolean;
  hoursRemaining: number;
  minutesRemaining: number;
  discountPercent: number;
  productName: string;
  salePrice: string;
  originalPrice: string;
}

interface FormEventMessage {
  action?: string;
}

type WidgetFormData =
  | OrderStatusFormData
  | QuickActionFormData
  | FlashSaleFormData;

/* ---------------- Ability ---------------- */

export default class EntryFormAbility extends FormExtensionAbility {
  private formIdMap: Map<string, string> = new Map();

  onAddForm(want: Want): formBindingData.FormBindingData {
    const formName: string =
      want.parameters?.['ohos.extra.param.key.form_name'] as string;
    const formId: string =
      (want.parameters?.['ohos.extra.param.key.form_id'] as string) || '';

    if (formId.length > 0) {
      this.formIdMap.set(formId, formName);
    }

    let formData: WidgetFormData;

    if (formName === 'OrderStatusWidget') {
      formData = this.getOrderStatusData();
    } else if (formName === 'QuickActionWidget') {
      formData = this.getQuickActionData();
    } else {
      formData = this.getFlashSaleData();
    }

    return formBindingData.createFormBindingData(formData);
  }

  onUpdateForm(formId: string): void {
    const formName = this.formIdMap.get(formId);
    let formData: WidgetFormData;

    if (formName === 'OrderStatusWidget') {
      formData = this.getOrderStatusData();
    } else if (formName === 'QuickActionWidget') {
      formData = this.getQuickActionData();
    } else {
      formData = this.getFlashSaleData();
    }

    const bindingData =
      formBindingData.createFormBindingData(formData);

    formProvider.updateForm(formId, bindingData).catch(() => {});
  }

  onFormEvent(formId: string, message: string): void {
    let msgObj: FormEventMessage;

    try {
      msgObj = JSON.parse(message) as FormEventMessage;
    } catch {
      return;
    }

    if (msgObj.action === 'openApp') {
      // TODO
    }
  }

  onAcquireFormState(want: Want): number {
    return 0; // READY
  }

  /* ---------------- Data Providers ---------------- */

  private getOrderStatusData(): OrderStatusFormData {
    return {
      hasActiveOrder: true,
      orderNumber: 'ORD-2024-001',
      orderStatus: 'In Transit',
      statusColor: '#2196F3',
      estimatedDelivery: 'Jan 20',
      itemCount: 3,
      progressPercent: 60
    };
  }

  private getQuickActionData(): QuickActionFormData {
    return {
      cartCount: 2,
      hasNotification: true
    };
  }

  private getFlashSaleData(): FlashSaleFormData {
    return {
      isActive: true,
      hoursRemaining: 2,
      minutesRemaining: 0,
      discountPercent: 50,
      productName: 'Wireless Earbuds',
      salePrice: '$44.99',
      originalPrice: '$89.99'
    };
  }
}
