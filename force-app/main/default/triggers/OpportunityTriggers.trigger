trigger OpportunityTriggers on Opportunity (after insert, after update) {
    Set<Id> accountIds = new Set<Id>();
    for (Opportunity opp : Trigger.new) {
        if (opp.AccountId != null) {
            accountIds.add(opp.AccountId);
        }
    }
    for (Id accId : accountIds) {
        System.enqueueJob(new AccountHealthQueueable(accId));
    }
}