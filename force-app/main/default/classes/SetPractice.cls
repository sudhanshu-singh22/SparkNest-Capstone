public class SetPractice {
    public void SetDemo(){
        set<String> strset= new set<String>();
        set<String> strset1= new set<String>();
        //Adding Item to set
        strset.add('India');
		strset.add('Usa');    
        strset.add('Nepal');
        //Adding one set to another
        strset1.add('China');
        System.debug( strset.addAll(strset1));
        System.debug(strset);
        
        //Clone the set
        set<String> cset=strset.clone();
        System.debug(cset);
        
        //Checking element present in set or not
       System.debug(strset.contains('India'));
        
        //compare the set same value or not strset1 iske saare value strset isme ho
        System.debug(strset.containsAll(strset1));
        
        
        //Compare set contains equal values
        System.debug(strset.equals(strset1));
        
        
        //set is empty or not
        System.debug(strset.isEmpty());
    
        //Remove value from set
        strset.remove('India');
        System.debug(strset);
        
        //retain means only take this value and remove rest value
        strset.retainAll(strset1);
        System.debug(strset);
        
        //clear the item of set
        strset.clear();

		//size of set
		System.debug(strset1.size());        
			        
        System.debug(strset);
    }
}