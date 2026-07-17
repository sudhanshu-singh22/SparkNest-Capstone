public class LeadDuplicateCheckQueueable implements Queueable {

    private Id leadId;
    private String leadEmail;

    public LeadDuplicateCheckQueueable(Id leadId, String leadEmail) {
        this.leadId = leadId;
        this.leadEmail = leadEmail;
    }

    public void execute(QueueableContext context) {
        if (String.isBlank(leadEmail)) {
            return;
        }

        List<Lead> duplicates = [
            SELECT Id 
            FROM Lead 
            WHERE Email = :leadEmail 
            AND Id != :leadId 
            LIMIT 1
        ];

        Lead ldToUpdate = new Lead(Id = leadId);
        ldToUpdate.Duplicate_Status__c = duplicates.isEmpty() 
            ? 'Unique Lead Found' 
            : 'Duplicate Lead Found';

        update ldToUpdate;
    }
}