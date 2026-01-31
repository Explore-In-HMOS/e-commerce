// Address model for delivery addresses
@Observed
export class Address {
  id: string;
  label: string;
  fullName: string;
  phone: string;
  street: string;
  city: string;
  state: string;
  zipCode: string;
  country: string;
  isDefault: boolean;

  constructor(
    id: string = '',
    label: string = '',
    fullName: string = '',
    phone: string = '',
    street: string = '',
    city: string = '',
    state: string = '',
    zipCode: string = '',
    country: string = 'USA',
    isDefault: boolean = false
  ) {
    this.id = id;
    this.label = label;
    this.fullName = fullName;
    this.phone = phone;
    this.street = street;
    this.city = city;
    this.state = state;
    this.zipCode = zipCode;
    this.country = country;
    this.isDefault = isDefault;
  }

  getFullAddress(): string {
    return `${this.street}, ${this.city}, ${this.state} ${this.zipCode}`;
  }

  getShortAddress(): string {
    return `${this.city}, ${this.state}`;
  }
}

// Address Manager singleton
export class AddressManager {
  private static instance: AddressManager;
  private addresses: Address[] = [];
  private selectedAddressId: string = '';

  private constructor() {
    this.initializeDefaultAddresses();
  }

  static getInstance(): AddressManager {
    if (!AddressManager.instance) {
      AddressManager.instance = new AddressManager();
    }
    return AddressManager.instance;
  }

  private initializeDefaultAddresses(): void {
    const homeAddress = new Address(
      'addr_home',
      'Home',
      'John Doe',
      '+1 (555) 123-4567',
      '123 Main Street, Apt 4B',
      'New York',
      'NY',
      '10001',
      'USA',
      true
    );

    const workAddress = new Address(
      'addr_work',
      'Work',
      'John Doe',
      '+1 (555) 987-6543',
      '456 Business Ave, Floor 12',
      'New York',
      'NY',
      '10018',
      'USA',
      false
    );

    const otherAddress = new Address(
      'addr_other',
      'Parents',
      'John Doe',
      '+1 (555) 555-1234',
      '789 Family Lane',
      'Los Angeles',
      'CA',
      '90001',
      'USA',
      false
    );

    this.addresses = [homeAddress, workAddress, otherAddress];
    this.selectedAddressId = homeAddress.id;
  }

  getAddresses(): Address[] {
    return this.addresses;
  }

  getSelectedAddress(): Address | null {
    return this.addresses.find(addr => addr.id === this.selectedAddressId) ?? null;
  }

  getDefaultAddress(): Address | null {
    return this.addresses.find(addr => addr.isDefault) ?? this.addresses[0] ?? null;
  }

  selectAddress(addressId: string): void {
    if (this.addresses.some(addr => addr.id === addressId)) {
      this.selectedAddressId = addressId;
    }
  }

  setDefaultAddress(addressId: string): void {
    this.addresses.forEach(addr => {
      addr.isDefault = addr.id === addressId;
    });
  }

  addAddress(address: Address): void {
    if (address.isDefault) {
      this.addresses.forEach(addr => addr.isDefault = false);
    }
    this.addresses.push(address);
  }

  removeAddress(addressId: string): void {
    const index = this.addresses.findIndex(addr => addr.id === addressId);
    if (index >= 0) {
      this.addresses.splice(index, 1);
      if (this.selectedAddressId === addressId && this.addresses.length > 0) {
        this.selectedAddressId = this.addresses[0].id;
      }
    }
  }

  getAddressCount(): number {
    return this.addresses.length;
  }
}
