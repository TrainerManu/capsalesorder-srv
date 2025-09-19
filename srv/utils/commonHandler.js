
const { executeHttpRequest } = require('@sap-cloud-sdk/http-client');

async function handleDestinationCall( req ) {

    const response = await executeHttpRequest(
                { destinationName: 'API_BUSINESS_PARTNER' },
                { 
                    method: 'GET', 
                    url: '/API_BUSINESS_PARTNER' 
                }
            );
            return response.data;

}