@isTest
public class EnquiryServiceTest {

    @isTest
    static void testBeforeInsertAfterInsertAndBeforeUpdate() {

        // Create Valid Enquiry
        Enquiry__c enq = new Enquiry__c(
            Customer_Name__c = 'John Doe',
            Email__c = 'john@test.com',
            Phone__c = '9876543210',
            Customer_Budget__c = 5000,
            Heard_About_SparkNest__c = 'Website'
        );

        Test.startTest();
        insert enq;
        Test.stopTest();

        // Verify Default Status
        enq = [
            SELECT Id, Name, Status__c, OwnerId, Closed_Date__c
            FROM Enquiry__c
            WHERE Id = :enq.Id
        ];

        System.assertEquals('New', enq.Status__c);

        // Verify Task Created
        Task t = [
            SELECT Subject, OwnerId, WhatId
            FROM Task
            WHERE WhatId = :enq.Id
            LIMIT 1
        ];

        System.assertEquals('Follow up: ' + enq.Name, t.Subject);
        System.assertEquals(enq.OwnerId, t.OwnerId);

        // Verify Closed Date
        enq.Status__c = 'Closed';

        Test.startTest();
        update enq;
        Test.stopTest();

        enq = [
            SELECT Closed_Date__c
            FROM Enquiry__c
            WHERE Id = :enq.Id
        ];

        System.assertEquals(Date.today(), enq.Closed_Date__c);
    }

    @isTest
    static void testBudgetLessThan1000() {

        Enquiry__c enq = new Enquiry__c(
            Customer_Name__c = 'Low Budget',
            Email__c = 'low@test.com',
            Phone__c = '9999999999',
            Customer_Budget__c = 500,
            Heard_About_SparkNest__c = 'Website'
        );

        Test.startTest();

        try {
            insert enq;
            System.assert(false);
        } catch (DmlException e) {
            System.assert(
                e.getMessage().contains('Customer budget must be at least')
            );
        }

        Test.stopTest();
    }

    @isTest
    static void testBudgetRequired() {

        Enquiry__c enq = new Enquiry__c(
            Customer_Name__c = 'No Budget',
            Email__c = 'nobudget@test.com',
            Phone__c = '8888888888',
            Heard_About_SparkNest__c = 'Website'
        );

        Test.startTest();

        try {
            insert enq;
            System.assert(false);
        } catch (DmlException e) {
            System.assert(
                e.getMessage().contains('Customer Budget is required')
            );
        }

        Test.stopTest();
    }
}