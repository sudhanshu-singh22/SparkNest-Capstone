trigger LeadTrigger on Lead (before insert,after insert) {
    
    if (Trigger.isAfter && Trigger.isInsert) {
        for (Lead ld : Trigger.new) {
            if (String.isNotBlank(ld.Email)) {
                System.enqueueJob(new LeadDuplicateCheckQueueable(ld.Id, ld.Email));
            }
        }
    }

    if (Trigger.isAfter && Trigger.isInsert) {
        LeadTriggerHandler.afterInsert(Trigger.new);
    }
}