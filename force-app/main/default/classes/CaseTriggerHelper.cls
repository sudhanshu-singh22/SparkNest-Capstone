public with sharing class CaseTriggerHelper {
    public static void setPriorityBasedOnCarePlan(List<Case> newCases) {
        Set<Id> contactIds = new Set<Id>();

        for (Case c : newCases) {
            if (c.ContactId != null) {
                contactIds.add(c.ContactId);
            }
        }

        Map<Id, Contact> contactMap = new Map<Id, Contact>();
        if (!contactIds.isEmpty()) {
            contactMap = new Map<Id, Contact>(
                [SELECT Id, Annual_Care_Plan__c FROM Contact WHERE Id IN :contactIds]
            );
        }

        for (Case c : newCases) {
            Boolean hasAnnualPlan = c.ContactId != null
                && contactMap.containsKey(c.ContactId)
                && contactMap.get(c.ContactId).Annual_Care_Plan__c == true;

            c.Priority = hasAnnualPlan ? 'High' : 'Medium';
        }
    }
}