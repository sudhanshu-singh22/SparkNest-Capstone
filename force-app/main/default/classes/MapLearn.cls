public class MapLearn {
    public void trainmap(){
        Map<Integer, String> mname=new Map<Integer, String>();
        //Insert item into Map
        mname.put(1,'Sudhanshu');
        mname.put(2,'Aryan');
        
        //Change value on index
        mname.put(2,'Parth');
        
        //Remove using Key
        mname.remove(2);
        
        //Size of map
        System.debug(mname.size());
        
        //Print only value
        System.debug(mname.values());
        
        //Clone the map
        Map<Integer, String> test= mname.clone();
        System.debug(test);
        
        //checking map is empty or not
        System.debug(test.isEmpty());
        
        //Key store 
           System.debug(test.keyset());
        
        //Clear the map
        test.clear();
        
        //Check key is available or not
        System.debug(test.containskey(2));
        
        //Get value using key
        System.debug(test.get(1));
        
        Map<Id, Account> tname= new Map<Id, Account>([Select Id,Name from Account limit 2]);
        System.debug(tname);
        
        System.debug(mname);
    }
}