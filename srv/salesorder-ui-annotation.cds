using { SalesOrderService } from './salesOrder-srv';

// Orders List Report
annotate SalesOrderService.Orders with @(
  UI: {
    HeaderInfo: {
      TypeName: 'Order',
      TypeNamePlural: 'Orders',
      Title: { $Type: 'UI.DataField', Value: ID },
      Description: { $Type: 'UI.DataField', Value: customerName }
    },
    
    SelectionFields: [ ID, customerName, customerID, status, currency_code, orderDate ],
    
    LineItem: [
      { $Type: 'UI.DataField', Value: ID, Label: '{i18n>orderId}' },   // keep all the text in i18n folder/files
      { $Type: 'UI.DataField', Value: customerName, Label: 'Customer' },
      { $Type: 'UI.DataField', Value: status, Label: 'Status' },
      { $Type: 'UI.DataField', Value: totalAmount, Label: 'Total Amount' },
      { $Type: 'UI.DataField', Value: currency_code, Label: 'Currency' },
      { $Type: 'UI.DataField', Value: orderDate, Label: 'Order Date' }
    ],
    
    Facets: [
      { $Type: 'UI.ReferenceFacet', Label: 'Order Details', Target: '@UI.FieldGroup#OrderDetails' },
      { $Type: 'UI.ReferenceFacet', Label: 'Order Items', Target: 'items/@UI.LineItem' }
    ],
    
    FieldGroup #OrderDetails: {
      $Type: 'UI.FieldGroupType',
      Data: [
        { $Type: 'UI.DataField', Value: ID, Label: 'Order ID' },
        { $Type: 'UI.DataField', Value: customerName, Label: 'Customer Name' },
        { $Type: 'UI.DataField', Value: status, Label: 'Status' },
        { $Type: 'UI.DataField', Value: totalAmount, Label: 'Total Amount' },
        { $Type: 'UI.DataField', Value: currency, Label: 'Currency' },
        { $Type: 'UI.DataField', Value: orderDate, Label: 'Order Date' },
        { $Type: 'UI.DataField', Value: deliveryDate, Label: 'Delivery Date' },
        { $Type: 'UI.DataField', Value: notes, Label: 'Notes' }
      ]
    }
  }
);

// Order Items
annotate SalesOrderService.OrderItems with @(
  UI: {
    LineItem: [
      { $Type: 'UI.DataField', Value: product, Label: 'Product' },
      { $Type: 'UI.DataField', Value: quantity, Label: 'Quantity' },
      { $Type: 'UI.DataField', Value: price, Label: 'Price' },
      { $Type: 'UI.DataField', Value: lineAmount, Label: 'Line Amount' },
      { $Type: 'UI.DataField', Value: unit, Label: 'Unit' }
    ]
  }
);

// Value Help for Status
annotate SalesOrderService.Orders with {
  status @Common.ValueList: {
    $Type: 'Common.ValueListType',
    CollectionPath: 'OrderStatuses',
    Parameters: [
      { $Type: 'Common.ValueListParameterInOut', LocalDataProperty: status, ValueListProperty: 'text' },
      { $Type: 'Common.ValueListParameterDisplayOnly', ValueListProperty: 'code' }
    ],
     Label: 'Order Status'
  };
};

// Currency formatting
annotate SalesOrderService.Orders with {
  totalAmount @Measures.ISOCurrency: currency;
};

annotate SalesOrderService.OrderItems with {
  price @Measures.ISOCurrency: currency;
  amount @Measures.ISOCurrency: currency;
};