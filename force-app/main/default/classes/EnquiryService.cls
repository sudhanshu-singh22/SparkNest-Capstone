public class EnquiryService {

    // Before Insert
    public static void beforeInsert(List<Enquiry__c> enquiries){

        for(Enquiry__c enq : enquiries){

            // Default Status
            if(String.isBlank(enq.Status__c)){
                enq.Status__c = 'New';
            }

           // Budget Validation
				if (enq.Customer_Budget__c == null) {
					enq.Customer_Budget__c.addError(
        			'Customer Budget is required.'
    						);
					} 
            else if (enq.Customer_Budget__c < 1000) {
						enq.Customer_Budget__c.addError(
       					 'Customer budget must be at least ₹1,000'
   					 );
					}
        }
    }

    // After Insert
    public static void afterInsert(List<Enquiry__c> enquiries){

        List<Task> taskList = new List<Task>();

        for(Enquiry__c enq : enquiries){

            Task t = new Task();

            t.Subject = 'Follow up: ' + enq.Name;
            t.OwnerId = enq.OwnerId;
            t.ActivityDate = Date.today().addDays(3);
            t.Status = 'Not Started';
            t.Priority = 'Normal';
            t.WhatId = enq.Id;

            taskList.add(t);
        }

        if(!taskList.isEmpty()){
            insert taskList;
        }
    }

    // Before Update
    public static void beforeUpdate(
        List<Enquiry__c> newList,
        Map<Id,Enquiry__c> oldMap){

        for(Enquiry__c enq : newList){

            Enquiry__c oldEnq = oldMap.get(enq.Id);

            if(oldEnq.Status__c != 'Closed'
               && enq.Status__c == 'Closed'){

                enq.Closed_Date__c = Date.today();
            }
        }
    }

}