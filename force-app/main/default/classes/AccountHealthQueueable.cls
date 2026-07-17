public class AccountHealthQueueable implements Queueable {

    private Id accountId;

    public AccountHealthQueueable(Id accountId) {
        this.accountId = accountId;
    }

    public void execute(QueueableContext context) {

        Integer oppCount = [SELECT COUNT() FROM Opportunity WHERE AccountId = :accountId];
        Integer contactCount = [SELECT COUNT() FROM Contact WHERE AccountId = :accountId];

        AggregateResult amountResult = [
            SELECT SUM(Amount) totalAmt 
            FROM Opportunity 
            WHERE AccountId = :accountId
        ];
        Decimal totalAmount = (Decimal) amountResult.get('totalAmt');
        if (totalAmount == null) {
            totalAmount = 0;
        }

        String healthStatus;

        if (totalAmount > 1000000 && contactCount > 5) {
            healthStatus = 'Excellent';
        } else if (totalAmount > 500000 && contactCount > 3) {
            healthStatus = 'Good';
        } else if (totalAmount > 100000 || oppCount > 0) {
            healthStatus = 'Average';
        } else {
            healthStatus = 'Poor';
        }

        Account accToUpdate = new Account(Id = accountId);
        accToUpdate.Health_Status__c = healthStatus;
        update accToUpdate;
    }
}