public with sharing class LeadTriggerHelper {
    

    public static void setDefaultFields(List<Lead> newLeads) {
        for (Lead ld : newLeads) {
            ld.LeadSource = 'Website';
            ld.Rating = 'Warm';
            if (String.isBlank(ld.Company)) {
                ld.Company = 'SparkNest Customer';
            }
        }
    }

    public static void validateDuplicateEmail(List<Lead> newLeads) {
        Set<String> emailsToCheck = new Set<String>();

        for (Lead ld : newLeads) {
            if (String.isNotBlank(ld.Email)) {
                emailsToCheck.add(ld.Email.toLowerCase());
            }
        }
        if (emailsToCheck.isEmpty()) return;
        Set<String> existingEmails = new Set<String>();
        for (Lead existingLead : [SELECT Email FROM Lead WHERE Email IN :emailsToCheck]) {
            existingEmails.add(existingLead.Email.toLowerCase());
        }
        Set<String> seenInThisBatch = new Set<String>();

        for (Lead ld : newLeads) {
            if (String.isNotBlank(ld.Email)) {
                String emailKey = ld.Email.toLowerCase();
                if (existingEmails.contains(emailKey) || seenInThisBatch.contains(emailKey)) {
                    ld.Email.addError('Lead already exists with this Email Address.');
                } else {
                    seenInThisBatch.add(emailKey);
                }
            }
        }
    }


    public static void createFollowUpTasks(List<Lead> newLeads) {
        List<Task> tasksToInsert = new List<Task>();

        for (Lead ld : newLeads) {
            tasksToInsert.add(new Task(
                WhoId      = ld.Id,
                Subject    = 'Follow up with Customer',
                Priority   = 'Normal',
                Status     = 'Not Started',
                ActivityDate = Date.today().addDays(2)
            ));
        }

        if (!tasksToInsert.isEmpty()) {
            insert tasksToInsert;
        }
    }
}