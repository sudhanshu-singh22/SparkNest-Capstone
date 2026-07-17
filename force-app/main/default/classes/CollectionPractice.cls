public with sharing class CollectionPractice {
    public void CollectionPractice() {

      List<String> customerName= new List<String>();
      customerName.add('Sudhanshu');
      customerName.add('Rahul');
      customerName.add('Shyam');
      customerName.add('Mohan');
      customerName.add('Preetam');
      System.debug('Customer Name:- ');
      for(String name:customerName){
        System.debug(name);
      }

      Set<String> customerEmail=new set<String>();
      customerEmail.add('rahul@gmail.com');
      customerEmail.add('shyam@gmail.com');
      customerEmail.add('rahul@gmail.com');
      customerEmail.add('mohan@gmail.com');
      customerEmail.add('preet@gmail.com');
      System.debug('Set:- ');
      System.debug(customerEmail);


      Map<Integer, String> IdtoName= new Map<Integer, String>();
      IdtoName.put(1,'Sudhashu');
      IdtoName.put(2,'Shyam');
      IdtoName.put(3,'Bhanu');
      System.debug('Map: ');
      System.debug(IdtoName);

    }
}