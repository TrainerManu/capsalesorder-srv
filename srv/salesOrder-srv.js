const cds = require('@sap/cds');

const { executeHttpRequest } = require('@sap-cloud-sdk/http-client');

const { handleDestinationCall } = require ('./utils/commonHandler');

module.exports = cds.service.impl(function () {
  const { Orders } = this.entities;

  // Bounded Action - confirmOrder

//   this.on('confirmOrder', async (req) => {
//     const { ID } = req.data;
//     const order = await SELECT.one.from(Orders).where({ ID: ID });
    
//     if (!order) {
//       req.error(404, `Order ${ID} not found`);
//     }
    
//     if (!order.status) {
//       req.error(400, `Order ${ID} cannot be confirmed. Current status: ${order.status}`);
//     }

    
//     await UPDATE(Orders).set({ status: 'SHIPPED' }).where({ ID: ID });
//     return true;
//   });


this.on('confirmOrder', async (req) => {

  const tx = cds.transaction(req);
  const { ID } = req.data;

  // Fetch the order
  const order = await tx.read(Orders, ID);
  if (!order) return req.error(404, `Order ${ID} not found`);

  // Aggregate totalAmount across all orders
  const [{ totalAmount }] = await tx.run(
    SELECT.from(Orders).columns`sum(totalAmount) as totalAmount`
  ) || [{ totalAmount: 0 }];

  // Emit the defined event name 
  await this.emit('OrderReport', {
    status: order.status,
    totalAmount: Number(totalAmount) || 0,
    notes: `Current status of Order ${ID}: ${order.status}`
  });

  // Update status to "confirm"
  await tx.update(Orders, ID).with({ status: 'CONFIRMED' });

  return `Order ${ID} has been confirmed successfully.`;
});

  // Bunded Event - OrderReport
  
  this.on('OrderReport', async (req) => {
    const tx = cds.transaction(req);
    const orders = await tx.read(Orders);

    const totalOrders = orders.length;
    const totalAmount = orders.reduce((sum, o) => sum + Number(o.totalAmount || 0), 0);

    return `Report: ${totalOrders} orders, Total Amount = ${totalAmount}`;
  });
  
 
  
    // Action: Cancel Order
  this.on('cancelOrder', async (req) => {
    const { ID } = req.data;
    const order = await SELECT.one.from(Orders).where({ ID: ID });
    
    if (!order) {
      req.error(404, `Order ${ID} not found`);
    }
    
    if (['SHIPPED', 'DELIVERED'].includes(order.status)) {
      req.error(400, `Order ${ID} cannot be cancelled. Current status: ${order.status}`);
    }
  
    await UPDATE(Orders).set({ status: 'CANCELLED' }).where({ ID: ID });
    return true;
  });


  // After POST: manipulate data after creation

  this.after('CREATE', 'Orders', (data, req) => {
    console.log(`Order ${data.ID} created for customer: ${data.customer}`);
  });

// Business partner runtime implementations

  const { BusinessPartners, BusinessPartnerAddresses } = this.entities;
  
  
   // Get Business Partner Details
  this.on('getBusinessPartnerDetails', async (req) => {
    const { BusinessPartner } = req.data;

    //let responseData =  await handleDestinationCall(req.data);

     const response = await executeHttpRequest(
                    { destination: 'Northwind' },
                    { 
                        method: 'GET', 
                        url: '/V2/Northwind/Northwind.svc/Products' 
                    }
                );
                return response.data;
    
    try {
      // Read from external service via destination
      const businessPartner = await this.read(BusinessPartners)
        .where({ BusinessPartner: BusinessPartner })
        .limit(1);
      
      if (!businessPartner.length) {
        return req.error(404, `Business Partner ${BusinessPartner} not found`);
      }

      const bp = businessPartner[0];
      
      // Fetch address data
      const address = await this.read(BusinessPartnerAddresses)
        .where({ BusinessPartner: BusinessPartner })
        .limit(1);

      return {
        BusinessPartner: bp.BusinessPartner,
        name: bp.BusinessPartnerName || bp.FirstName + ' ' + bp.LastName,
        address: address.length ? address[0].StreetName + ', ' + address[0].CityName : '',
        city: address.length ? address[0].CityName : '',
        country: address.length ? address[0].Country : '',
        postalCode: address.length ? address[0].PostalCode : '',
        phone: bp.PhoneNumber || '',
        email: bp.EmailAddress || ''
      };
    } catch (error) {
      console.error('Error fetching business partner:', error);
      return req.error(500, 'Failed to fetch business partner data');
    }
  });

  // Validate Business Partner
  this.on('validateBusinessPartner', async (req) => {
    const { BusinessPartner } = req.data;
    
    try {
      const result = await this.read(BusinessPartners)
        .where({ BusinessPartner: BusinessPartner })
        .limit(1);
      
      return result.length > 0;
    } catch (error) {
      console.error('Error validating business partner:', error);
      return false;
    }
  });

  // Sync Business Partner Data
  this.on('syncBusinessPartnerData', async (req) => {
    const { customerID } = req.data;
    
    try {
      const businessPartner = await this.read(BusinessPartners)
        .where({ BusinessPartner: customerID })
        .limit(1);
      
      if (businessPartner.length) {
        // Update local order with business partner data
        await this.update(Orders)
          .where({ customerID })
          .with({
            customerName: businessPartner[0].BusinessPartnerName || 
                         businessPartner[0].FirstName + ' ' + businessPartner[0].LastName
          });
        
        return true;
      }
      
      return false;
    } catch (error) {
      console.error('Error syncing business partner:', error);
      return false;
    }
  });



});


