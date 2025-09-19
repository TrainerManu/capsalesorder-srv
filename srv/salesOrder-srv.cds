using { sap.cap.salesOrders as orders } from '../db/SalesOrder';

using { API_BUSINESS_PARTNER as external } from './external/API_BUSINESS_PARTNER';


service BusinessPartner {
     entity A_BusinessPartners as projection on external.A_BusinessPartner { 
       key BusinessPartner as ID, Supplier, Customer, FirstName, LastName, Industry, '' as Newpropperty:String(20)
      }
}



service SalesOrderService {
  
  entity Orders as projection on orders.SalesOrders;
  entity OrderItems as projection on orders.OrderItems;

  entity OrderStatuses as projection on orders.OrderStatus;

  entity BusinessPartners as projection on orders.BusinessPartners;
  entity BusinessPartnerAddresses as projection on orders.BusinessPartnerAddresses;

  // Actions
  action confirmOrderQuery(ID: Orders:ID) returns String;
  action confirmOrderTransaction(ID: Orders:ID) returns String;     
  event OrderReport: {status: String; totalAmount: Decimal(15,2); notes:String(1000)};
  action cancelOrder(ID: Orders:ID) returns Boolean;


 // Business Partner entities from SAP Standard API

  // @cds.persistence : { table, skip : false }  // to remove peristance isssue 
 
  // @readonly entity BusinessPartners as projection on external.A_BusinessPartner;

  // @cds.persistence : { table, skip : false }  // to remove peristance isssue
 
  // @readonly entity BusinessPartnerAddresses as projection on external.A_BusinessPartnerAddress;


     // Actions for Business Partner integration
  action syncBusinessPartnerData(customerID: String(20)) returns Boolean;
  action validateBusinessPartner(BusinessPartner: String(20)) returns Boolean;
  action getBusinessPartnerDetails(BusinessPartner: String(20)) returns {
    businessPartnerID: String(20);
    name: String(100);
    address: String(200);
    city: String(50);
    country: String(50);
    postalCode: String(10);
    phone: String(20);
    email: String(100);
  };

}

// Extend the Orders projection with Business Partner associations 
extend projection SalesOrderService.Orders{
  businessPartner        : Association to SalesOrderService.BusinessPartners
                           on businessPartner.BusinessPartner = customerID,
  businessPartnerAddress : Association to SalesOrderService.BusinessPartnerAddresses
                           on businessPartnerAddress.BusinessPartner = customerID
  
}

