trigger EnquiryTrigger on Enquiry__c (

    before insert,
    after insert,
    before update,
    after update

){

    TriggerDispatcher.run();

}