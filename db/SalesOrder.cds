using { cuid, managed, Currency } from '@sap/cds/common';

namespace sap.cap.salesOrders;

entity SalesOrders : managed {
  key ID          : UUID;
  @mandatory customerName    : localized String(100);
  @mandatory customerID      : String(20); 
  @mandatory status          : String(20) default 'OPEN';
  @mandatory totalAmount     : Decimal(15,2);
  @mandatory currency        : Currency;
  orderDate       : Date;
  deliveryDate    : Date;
  notes : String(1000);
  items           : Composition of many OrderItems on items.order = $self;
}

entity OrderItems : managed {
  key ID          : UUID;
  @mandatory order           : Association to SalesOrders;
  @mandatory product         : String(100);
  @mandatory quantity        : Integer;
  @mandatory price           : Decimal(15,2);
  @mandatory currency        : Currency;
  amount      : Decimal(15,2);
  unit            : String(10);
  notes : String(1000);
}


// Entity for value help
entity OrderStatus {
  key  code: String(10);
       text: String(50);
       desc: LargeString;
}

// Mock Business Partner entities ONLY for local development
entity BusinessPartners {
  key BusinessPartner: String(20);
  BusinessPartnerName: String(100);
  FirstName: String(50);
  LastName: String(50);
  PhoneNumber: String(20);
  EmailAddress: String(100);
  StreetName: String(100);
  CityName: String(50);
  Country: String(10);
  PostalCode: String(10);
}

entity BusinessPartnerAddresses {
  key BusinessPartner: String(20);
  key AddressID: String(20);
  StreetName: String(100);
  CityName: String(50);
  Country: String(10);
  PostalCode: String(10);
  Region: String(50);
  POBox: String(20);
}
