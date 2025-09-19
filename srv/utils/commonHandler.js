async function validatPayloadData(req) {
    if (!req) {
        // throw new Error("Missing or null request data");
        throw {code:"400", message: `Missing or null request data`};
    }
    if (!req.data.BusinessPartner) {
        // throw new Error(`Missing or null messageId`);
        throw {code:"400", message: `Missing or null BusinessPartner`};
    }
    if(req){
        return req.data;
    }
}

module.exports = { validatPayloadData };