public with sharing class LeadTriggerHandler {
    public static void beforeInsert(List<Lead> newLeads) {
        LeadTriggerHelper.setDefaultFields(newLeads);     
        LeadTriggerHelper.validateDuplicateEmail(newLeads); 
    }

    public static void afterInsert(List<Lead> newLeads) {
        LeadTriggerHelper.createFollowUpTasks(newLeads);   
    }
}