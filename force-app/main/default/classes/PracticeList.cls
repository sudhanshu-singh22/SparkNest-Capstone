public class PracticeList {
    public void listMethod(){
        list<String> country= new list<String>();
        list<String> state=new list<String>();
        
        //Adding Value
        country.add('USA');
        country.add('India');
        
        //Adding Value at Index
        country.add(1,'China');
        state.add('Uttar Pradesh');
        state.add('Punjab');
        
        //Adding one list into Another
        country.addAll(state);
        System.debug('Country=>'+country);
        
        //Clone Country List
        List<String> Country1= country.clone();
        
        //checking this value contains or not
        Boolean res= Country1.contains('India');
        System.debug(res);
        
        //Checking both list have same number of item
        res=country.equals(state);
        System.debug(res);
        
        //Get value from list
        System.debug(state.get(0));
        
        
       //sObj Type  it show type is Account
       sObject obj=[SELECT Name, id from Account limit 1];
       System.debug(obj.getSObjectType());
        
        //Show index at which India is Present is give first occurance only
        System.debug(country.indexOf('India'));
        
        //Checking list is Empty
         System.debug(country.isEmpty());
        
        //Remove value using Index
        System.debug(country.remove(0));
        
        //Sort the list
         country.sort();
         System.debug(country);
        
         //Clear Value of list
        country.clear();
        System.debug(Country1);
        System.debug(country);
        
        //Retrive Object data in list
        List<Account> acc= new List<Account>();
        acc=[SELECT id , Name FROM Account Limit 5];
        System.debug('Account data ==>'+acc);
    }
}