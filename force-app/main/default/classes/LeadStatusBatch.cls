global class LeadStatusBatch implements Database.Batchable<sObject>, Database.Stateful {

    global Integer Total_Updated = 0;

    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator(
            'SELECT Id, Status, Rating FROM Lead WHERE Rating = \'Warm\''
        );
    }

    global void execute(Database.BatchableContext bc, List<Lead> scope) {

        for (Lead ld : scope) {
            ld.Status = 'Working';
        }

        update scope;

        Total_Updated += scope.size();
    }

    global void finish(Database.BatchableContext bc) {

        Exception_Log__c log = new Exception_Log__c();
        log.Lead_Updated__c = Total_Updated;
        insert log;
    }
}