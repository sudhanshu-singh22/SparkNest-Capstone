/**
 * Test class covering SparkNest business logic:
 * - Assignment 2: Lead default field population
 * - Assignment 3: Auto-created follow-up Task
 * - Assignment 4: Duplicate Email validation on Lead
 * - Assignment 5: Case Priority based on Contact's Annual Care Plan
 *
 * Demonstrates: test data creation, Test.startTest()/stopTest(),
 * System.assertEquals(), and negative-path (exception) testing.
 */
@isTest
private class SparkNestTriggerTests {
    @isTest
    static void testLeadDefaultFieldsPopulated() {
        Lead testLead = new Lead(
            LastName = 'Sharma',
            Company  = '',
            Email    = 'sharma.test@example.com'
        );

        Test.startTest();
        insert testLead;
        Test.stopTest();

        Lead result = [
            SELECT LeadSource, Rating, Company
            FROM Lead
            WHERE Id = :testLead.Id
        ];

        System.assertEquals('Website', result.LeadSource,
            'Lead Source should default to Website');
        System.assertEquals('Warm', result.Rating,
            'Rating should default to Warm');
        System.assertEquals('SparkNest Customer', result.Company,
            'Company should default to SparkNest Customer when left blank');
    }

    @isTest
    static void testLeadCompanyNotOverwrittenWhenProvided() {
        Lead testLead = new Lead(
            LastName = 'Verma',
            Company  = 'Verma Traders',
            Email    = 'verma.test@example.com'
        );

        Test.startTest();
        insert testLead;
        Test.stopTest();

        Lead result = [SELECT Company FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals('Verma Traders', result.Company,
            'Existing Company value should be preserved, not overwritten');
    }

    // =========================================================
    // ASSIGNMENT 3: Auto-created follow-up Task
    // =========================================================
    @isTest
    static void testFollowUpTaskCreatedOnLeadInsert() {
        Lead testLead = new Lead(
            LastName = 'Kapoor',
            Company  = 'Kapoor Enterprises',
            Email    = 'kapoor.test@example.com'
        );

        Test.startTest();
        insert testLead;
        Test.stopTest();

        List<Task> tasks = [
            SELECT Subject, Priority, Status, ActivityDate, WhoId
            FROM Task
            WHERE WhoId = :testLead.Id
        ];

        System.assertEquals(1, tasks.size(),
            'Exactly one follow-up Task should be created per new Lead');

        Task t = tasks[0];
        System.assertEquals('Follow up with Customer', t.Subject,
            'Task subject should match business requirement');
        System.assertEquals('Normal', t.Priority,
            'Task priority should be Normal');
        System.assertEquals('Not Started', t.Status,
            'Task status should be Not Started');
        System.assertEquals(Date.today().addDays(2), t.ActivityDate,
            'Task due date should be Today + 2 days');
    }

    @isTest
    static void testFollowUpTaskCreatedInBulk() {
        // Bulk test: verify trigger handles multiple records correctly
        List<Lead> leadsToInsert = new List<Lead>();
        for (Integer i = 0; i < 50; i++) {
            leadsToInsert.add(new Lead(
                LastName = 'BulkLead' + i,
                Company  = 'BulkCo' + i,
                Email    = 'bulklead' + i + '@example.com'
            ));
        }

        Test.startTest();
        insert leadsToInsert;
        Test.stopTest();

        List<Task> tasks = [SELECT Id FROM Task WHERE Subject = 'Follow up with Customer'];
        System.assertEquals(50, tasks.size(),
            'One Task should be created for each of the 50 Leads inserted');
    }

    // =========================================================
    // ASSIGNMENT 4: Duplicate Email validation
    // =========================================================
    @isTest
    static void testDuplicateEmailIsBlocked() {
        // First Lead — should save successfully
        Lead firstLead = new Lead(
            LastName = 'Original',
            Company  = 'Test Co',
            Email    = 'duplicate.check@example.com'
        );
        insert firstLead;

        // Second Lead with same Email — should be blocked
        Lead duplicateLead = new Lead(
            LastName = 'Copycat',
            Company  = 'Another Co',
            Email    = 'duplicate.check@example.com'
        );

        Boolean exceptionThrown = false;
        String errorMessage = '';

        Test.startTest();
        try {
            insert duplicateLead;
        } catch (DmlException e) {
            exceptionThrown = true;
            errorMessage = e.getMessage();
        }
        Test.stopTest();

        System.assertEquals(true, exceptionThrown,
            'Inserting a Lead with a duplicate Email should throw a DmlException');
        System.assert(errorMessage.contains('Lead already exists with this Email Address.'),
            'Error message should match the business requirement text');
    }

    @isTest
    static void testUniqueEmailIsAllowed() {
        // Negative case: different emails should NOT trigger the validation
        Lead firstLead = new Lead(
            LastName = 'Person One',
            Company  = 'Test Co',
            Email    = 'unique.one@example.com'
        );
        insert firstLead;

        Lead secondLead = new Lead(
            LastName = 'Person Two',
            Company  = 'Test Co',
            Email    = 'unique.two@example.com'
        );

        Test.startTest();
        insert secondLead; // should NOT throw
        Test.stopTest();

        List<Lead> results = [SELECT Id FROM Lead WHERE Email IN
            ('unique.one@example.com', 'unique.two@example.com')];
        System.assertEquals(2, results.size(),
            'Both Leads with unique emails should be saved successfully');
    }

    @isTest
    static void testDuplicateEmailWithinSameBatchIsBlocked() {
        // Bulk edge case: two NEW leads in the same insert with the same email
        Lead leadA = new Lead(LastName = 'BatchA', Company = 'Co A', Email = 'batch.dupe@example.com');
        Lead leadB = new Lead(LastName = 'BatchB', Company = 'Co B', Email = 'batch.dupe@example.com');

        List<Lead> leads = new List<Lead>{ leadA, leadB };

        Test.startTest();
        Database.SaveResult[] results = Database.insert(leads, false);
        Test.stopTest();

        System.assertEquals(true, results[0].isSuccess(),
            'The first Lead in the batch should save successfully');
        System.assertEquals(false, results[1].isSuccess(),
            'The second Lead in the same batch with a duplicate email should fail');
    }

    // =========================================================
    // ASSIGNMENT 5: Case Priority based on Annual Care Plan
    // =========================================================
    @isTest
    static void testCasePriorityHighForAnnualCarePlanContact() {
        Contact carePlanContact = new Contact(
            LastName = 'CarePlan Holder',
            Annual_Care_Plan__c = true
        );
        insert carePlanContact;

        Case testCase = new Case(
            ContactId = carePlanContact.Id,
            Subject   = 'Flight rebooking issue'
        );

        Test.startTest();
        insert testCase;
        Test.stopTest();

        Case result = [SELECT Priority FROM Case WHERE Id = :testCase.Id];
        System.assertEquals('High', result.Priority,
            'Case Priority should be High when Contact has an Annual Care Plan');
    }

    @isTest
    static void testCasePriorityMediumForNonCarePlanContact() {
        Contact regularContact = new Contact(
            LastName = 'Regular Customer',
            Annual_Care_Plan__c = false
        );
        insert regularContact;

        Case testCase = new Case(
            ContactId = regularContact.Id,
            Subject   = 'General enquiry'
        );

        Test.startTest();
        insert testCase;
        Test.stopTest();

        Case result = [SELECT Priority FROM Case WHERE Id = :testCase.Id];
        System.assertEquals('Medium', result.Priority,
            'Case Priority should be Medium when Contact has no Annual Care Plan');
    }

    @isTest
    static void testCasePriorityMediumWhenNoContactLinked() {
        // Edge case: Case created without a ContactId at all
        Case testCase = new Case(Subject = 'Anonymous enquiry');

        Test.startTest();
        insert testCase;
        Test.stopTest();

        Case result = [SELECT Priority FROM Case WHERE Id = :testCase.Id];
        System.assertEquals('Medium', result.Priority,
            'Case Priority should default to Medium when no Contact is linked');
    }
}