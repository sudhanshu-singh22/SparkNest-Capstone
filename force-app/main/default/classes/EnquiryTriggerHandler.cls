public class EnquiryTriggerHandler implements TriggerHandler {

    public void beforeInsert(List<SObject> newRecords){

        EnquiryService.beforeInsert(
            (List<Enquiry__c>)newRecords
        );
    }

    public void afterInsert(List<SObject> newRecords){

        EnquiryService.afterInsert(
            (List<Enquiry__c>)newRecords
        );
    }

    public void beforeUpdate(
        List<SObject> newRecords,
        Map<Id,SObject> oldMap){

        EnquiryService.beforeUpdate(

            (List<Enquiry__c>)newRecords,

            (Map<Id,Enquiry__c>)oldMap
        );
    }

    public void afterUpdate(
        List<SObject> newRecords,
        Map<Id,SObject> oldMap){

        // No logic required
    }

}