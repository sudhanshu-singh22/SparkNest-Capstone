public class TriggerDispatcher {

    public static void run(){

        TriggerHandler handler =
            new EnquiryTriggerHandler();

        if(Trigger.isBefore){

            if(Trigger.isInsert){

                handler.beforeInsert(
                    Trigger.new
                );

            }

            else if(Trigger.isUpdate){

                handler.beforeUpdate(
                    Trigger.new,
                    Trigger.oldMap
                );
            }
        }

        if(Trigger.isAfter){

            if(Trigger.isInsert){

                handler.afterInsert(
                    Trigger.new
                );
            }

            else if(Trigger.isUpdate){

                handler.afterUpdate(
                    Trigger.new,
                    Trigger.oldMap
                );
            }
        }
    }

}