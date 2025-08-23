/* Bhargava V created for ks1-3000 Feb-17-2025.
  This is created as a controller forlwc component  
  */
public with sharing class KcsTerritorysplitLwcCtrl {
   

     // Define an Invocable method for Flow
     //@AuraEnabled
     @InvocableMethod(label='Save Territory split records' description='Save Territory split records based on input JSON')
     public static void saveTerritorysplitFlow(List<SaveterritoryspiltInput> inputList) {
        
         if (inputList.isEmpty()  || String.isBlank(inputList[0].territoryspiltrecs) ) {
             return; // Exit if no input data provided
         }
         
         SaveterritoryspiltInput inputData = inputList[0];
         
         // Deserialize JSON input
         List<territoryspiltwrapper> Savetrspiltrecs = (List<territoryspiltwrapper>) JSON.deserialize(
             inputData.territoryspiltrecs, List<territoryspiltwrapper>.class);

         // Create Territoyspilt records 
         List<Pipeline_Regional_Split__c> Territoyspiltrecs = new List<Pipeline_Regional_Split__c>();
         List<String> Territorylist = new List<String>();
         
         for (territoryspiltwrapper Savetrspilt : Savetrspiltrecs) {

            Territoyspiltrecs.add(new Pipeline_Regional_Split__c(
                Pipeline__c = inputData.opportunityId,
                Sales_Channel__c = Savetrspilt.SalesChannel,
                Territory__c = Savetrspilt.Territory
             ));
             Territorylist.add(Savetrspilt.Territory);
        }
 
       /* Territorylist.sort();
        string oppterritory;
        for(string terr:Territorylist)
        {
            if(oppterritory!=null)
            {
                oppterritory=oppterritory+';'+terr;
            }
            else {
                oppterritory=terr;
            }
            

        }
         */
         
  // Opportunity opptytoupdate=new Opportunity(Id=inputData.opportunityId,KCS_Territory__c=oppterritory);
         // Insert records
         try{
             if (!Territoyspiltrecs.isEmpty()) {
             	insert Territoyspiltrecs;
         	}
      /*      
         if(opptytoupdate!=null)
            {
                update opptytoupdate;
            }
			*/
         }
         Catch(Exception ex){
            KCSExceptionHandler.logException(ex,'KcsTerritorysplitLwcCtrl','Apex Controller');
        }
         
     }
     
         // Inner class to represent the structure of input JSON
         public class territoryspiltwrapper {
            public String SalesChannel;
            public String Territory;
        }
    
        // Wrapper class for Invocable method inputs
        public class SaveterritoryspiltInput {
            @InvocableVariable(required=true)
            public Id opportunityId;
    
            @InvocableVariable(required=true)
            public String territoryspiltrecs; // JSON string of territory spilt recs
        }
 

}