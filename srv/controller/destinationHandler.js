const axios = require('axios');
const { executeHttpRequest } = require('@sap-cloud-sdk/http-client');

async function fetchDestinationServiceData() {
    try {
        // For OData services, use GET instead of POST
        let response = await executeHttpRequest(
            { destinationName: "API_BUSINESS_PARTNER" }, 
            {
                method: 'POST',  // Or  POST 
                url: "/API_BUSINESS_PARTNER",  
                headers: {
                    'APIKey': 'epGepewnrBJ2BHf8Qlwz6BzGhtKFu51K',  // API key 
                    'Accept': 'application/json'
                }
            }
        );

        let aDataResponse;
        if (response && !response.data) {
            return '';
        } else {
            aDataResponse = response.data;
        }

        return aDataResponse;
    } catch (oError) {
        console.error('Destination service error:', oError);
        throw oError;
    }
}
  
module.exports = { fetchDestinationServiceData };