/* Bhargava V Ness Digital created for ks1-3179 April-08-2025.
 * 
  This is to be called form lwc componet to get the default sales channel and territory based on Account terrirtory. 
  */
public with sharing class KcsTerritorysplitmtdCtrl {
    //ks1-3719 This is to be called form lwc componet to get the default sales channel and territory based on Account terrirtory. 
      @AuraEnabled(cacheable=true)
      public static string getterritorysplitdefault(String accountId) {
          
          string displaystring='';//to retrun null if no value is found.
          String  accTerritory;
          list<Account> acclist=[Select Territory__c,id from Account where  Id=:accountId];
          if(!acclist.isEmpty())
          {
              accTerritory= acclist[0].Territory__c;
          }
          
         try{
                
          if(!String.isBlank(accTerritory))
          {
            list<Pipeline_Territory_Split_Mapping__mdt> territoryscmapinglist=[select Account_API_Name__c,Sales_channel__c,Territory__c,Sales_Channel_API__c,Territory_API__c from Pipeline_Territory_Split_Mapping__mdt
                                                                   where Account_API_Name__c=:accTerritory ];
          
              if(!territoryscmapinglist.isEmpty())
              {
                 displaystring= territoryscmapinglist[0].Sales_channel__c+';'+territoryscmapinglist[0].Territory__c+';'+territoryscmapinglist[0].Sales_Channel_API__c+';'+territoryscmapinglist[0].Territory_API__c ;
               //   displaystring= territoryscmapinglist[0].Sales_channel__c+';'+territoryscmapinglist[0].Territory__c ;
              }
              
             
          }
          
            return displaystring;
            
        }
         Catch(Exception ex){
           //  KCSExceptionHandler.logException(ex,'KcsTerritorysplitmtdCtrl','Apex Controller');
             return displaystring;
        }
         
      }


}