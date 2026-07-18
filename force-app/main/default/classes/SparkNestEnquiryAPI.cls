@RestResource(urlMapping='/SparkNestEnquiryAPI/*')
global with sharing class SparkNestEnquiryAPI {

global class RequestWrapper {
    public String customerName;
    public String email;
    public String phone;
    public Decimal budget;
    public String message;
    public Id productId;
    public String heardAboutSparkNest;
}

    global class ResponseWrapper {
        public Boolean success;
        public String message;
        public Id contactId;
        public Id enquiryId;
    }

    @HttpPost
    global static ResponseWrapper createEnquiry() {

        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;

        ResponseWrapper response = new ResponseWrapper();

        RequestWrapper input =
            (RequestWrapper)JSON.deserialize(
                req.requestBody.toString(),
                RequestWrapper.class
            );

        // Validate Email
        if(String.isBlank(input.email)){

            res.statusCode = 400;

            response.success = false;
            response.message = 'Email is required';

            return response;
        }

        Contact con;

        List<Contact> contactList = [

            SELECT Id

            FROM Contact

            WHERE Email = :input.email

            LIMIT 1
        ];

        if(contactList.isEmpty()){

            con = new Contact(
                LastName = input.customerName,
                Email = input.email,
                Phone = input.phone
            );

            insert con;

        }else{

            con = contactList[0];
        }
Enquiry__c enq = new Enquiry__c(
    Customer_Name__c = input.customerName,
    Email__c = input.email,
    Phone__c = input.phone,
    Customer_Budget__c = input.budget,
    Message__c = input.message,
    Products__c = input.productId,
    Heard_About_SparkNest__c = input.heardAboutSparkNest
);

        insert enq;

        response.success = true;
        response.message = 'Enquiry Created Successfully';
        response.contactId = con.Id;
        response.enquiryId = enq.Id;

        return response;
    }
}