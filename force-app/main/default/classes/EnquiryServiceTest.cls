@isTest
private class EnquiryServiceTest {

    @testSetup
    static void setupData() {
        Product2 p = new Product2(
            Name = 'Test Product',
            ProductCode = 'TP-001',
            IsActive = true
        );
        insert p;
    }

    // Cached so we don't re-query Product2 on every call (important inside loops)
    private static Id cachedProductId;

    private static Id getTestProductId() {
        if (cachedProductId == null) {
            cachedProductId = [SELECT Id FROM Product2 WHERE Name = 'Test Product' LIMIT 1].Id;
        }
        return cachedProductId;
    }

    // Helper to build a valid Enquiry__c record (auto-links the mandatory Product)
    private static Enquiry__c buildEnquiry(Decimal budget, String status) {
        Enquiry__c e = new Enquiry__c();
        e.Customer_Name__c = 'Test Customer';
        e.Email__c = 'test@example.com';
        e.Customer_Budget__c = budget;
        e.Products__c = getTestProductId();
        e.Heard_About_SparkNest__c = 'Website'; // satisfies Regular_Plan_Must_have_SparkNest validation rule
        if (status != null) {
            e.Status__c = status;
        }
        return e;
    }

    @isTest
    static void testBeforeInsert_DefaultsStatusToNew() {
        Enquiry__c e = buildEnquiry(5000, null); // Status blank

        Test.startTest();
        insert e;
        Test.stopTest();

        Enquiry__c result = [SELECT Id, Status__c FROM Enquiry__c WHERE Id = :e.Id];
        System.assertEquals('New', result.Status__c, 'Status should default to New when blank');
    }

    @isTest
    static void testBeforeInsert_DoesNotOverrideExistingStatus() {
        Enquiry__c e = buildEnquiry(5000, 'In Progress');

        Test.startTest();
        insert e;
        Test.stopTest();

        Enquiry__c result = [SELECT Id, Status__c FROM Enquiry__c WHERE Id = :e.Id];
        System.assertEquals('In Progress', result.Status__c, 'Existing status should not be overridden');
    }

    @isTest
    static void testBeforeInsert_BudgetBelowMinimum_ThrowsError() {
        Enquiry__c e = buildEnquiry(500, 'New'); // Below 1000

        Test.startTest();
        Boolean errorThrown = false;
        String errorMessage = '';
        try {
            insert e;
        } catch (DmlException ex) {
            errorThrown = true;
            errorMessage = ex.getMessage();
        }
        Test.stopTest();

        System.assert(errorThrown, 'Expected a DML exception for budget below minimum');
        System.assert(
            errorMessage.contains('Customer budget must be at least'),
            'Error message should mention minimum budget requirement'
        );
    }

    @isTest
    static void testBeforeInsert_BudgetNull_NoError() {
        Enquiry__c e = buildEnquiry(null, 'New'); // Null budget should not trigger the check

        Test.startTest();
        insert e;
        Test.stopTest();

        Enquiry__c result = [SELECT Id, Customer_Budget__c FROM Enquiry__c WHERE Id = :e.Id];
        System.assertEquals(null, result.Customer_Budget__c, 'Null budget should be inserted without error');
    }

    @isTest
    static void testAfterInsert_CreatesFollowUpTask() {
        Enquiry__c e = buildEnquiry(2000, 'New');

        Test.startTest();
        insert e;
        Test.stopTest();

        // e.Name (Auto Number) is not populated on the in-memory variable after insert,
        // so we requery the record to get its actual Name before comparing.
        Enquiry__c insertedEnquiry = [SELECT Id, Name FROM Enquiry__c WHERE Id = :e.Id];

        List<Task> tasks = [
            SELECT Id, Subject, ActivityDate, OwnerId, WhatId, Status
            FROM Task
            WHERE WhatId = :e.Id
        ];

        System.assertEquals(1, tasks.size(), 'Exactly one follow-up task should be created');
        Task t = tasks[0];
        System.assertEquals('Follow up: ' + insertedEnquiry.Name, t.Subject, 'Task subject should reference enquiry name');
        System.assertEquals(System.today().addDays(3), t.ActivityDate, 'Task due date should be 3 days from today');
        System.assertEquals(e.OwnerId, t.OwnerId, 'Task should be assigned to the enquiry owner');
        System.assertEquals('Not Started', t.Status, 'Task status should be Not Started');
    }

    @isTest
    static void testBeforeUpdate_StatusChangedToClosed_StampsClosedDate() {
        Enquiry__c e = buildEnquiry(3000, 'New');
        insert e;

        e.Status__c = 'Closed';

        Test.startTest();
        update e;
        Test.stopTest();

        Enquiry__c result = [SELECT Id, Status__c, Closed_Date__c FROM Enquiry__c WHERE Id = :e.Id];
        System.assertEquals('Closed', result.Status__c);
        System.assertEquals(System.today(), result.Closed_Date__c, 'Closed Date should be stamped with today\'s date');
    }

    @isTest
    static void testBeforeUpdate_StatusNotChangedToClosed_DoesNotStampDate() {
        Enquiry__c e = buildEnquiry(3000, 'New');
        insert e;

        e.Customer_Name__c = 'Updated Name'; // unrelated field update, status stays New

        Test.startTest();
        update e;
        Test.stopTest();

        Enquiry__c result = [SELECT Id, Status__c, Closed_Date__c FROM Enquiry__c WHERE Id = :e.Id];
        System.assertEquals('New', result.Status__c);
        System.assertEquals(null, result.Closed_Date__c, 'Closed Date should remain null when status is not Closed');
    }

    @isTest
    static void testBulkInsert_HandlesMultipleRecords() {
        List<Enquiry__c> enquiries = new List<Enquiry__c>();
        for (Integer i = 0; i < 50; i++) {
            enquiries.add(buildEnquiry(1500 + i, null));
        }

        Test.startTest();
        insert enquiries;
        Test.stopTest();

        List<Enquiry__c> results = [SELECT Id, Status__c FROM Enquiry__c WHERE Id IN :enquiries];
        System.assertEquals(50, results.size());
        for (Enquiry__c r : results) {
            System.assertEquals('New', r.Status__c);
        }

        List<Task> tasks = [SELECT Id FROM Task WHERE WhatId IN :enquiries];
        System.assertEquals(50, tasks.size(), 'One follow-up task should be created per enquiry');
    }
}