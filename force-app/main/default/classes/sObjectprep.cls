public class sObjectprep {
    public void training(){
        List<Account> acc=new List<Account>();
        acc=[Select Id,Name From Account limit 2];
        Set<Id>ids=new Set<Id>();
        Map<Id, Account> idtoname= new Map<Id, Account>(acc);
        if(!acc.isEmpty()){
            for(Account test:acc){
                ids.add(test.id);
            }
        }
        if(!ids.isEmpty()){
            for(Id test:ids){
                if(idtoname.containskey(test)){
                    System.debug(idtoname.get(test));
                }
            }
        }
        System.debug(acc);
        System.debug(ids);
    }
}