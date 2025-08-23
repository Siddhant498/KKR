global with sharing class RIOContactDeprovision_BatchApex implements Schedulable, Database.Batchable<sObject>,Database.stateful{
 	//This is a scheudle class
    global void execute(schedulableContext sc) {
        database.executebatch(new RIOContactDeprovision_BatchApex());
    }
    
    //This is a Batch class start method
 	global Database.QueryLocator start(Database.BatchableContext BC) {
 		//String[] conList = new string[] {'Internal', 'KKR Provider'};
 		//Fetching RIO Contacts that match the criteria.
 		DateTime threeYearsAgo = System.now().addYears(-3);
        String formattedDate = threeYearsAgo.format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'');
        //String sQuery = 'Select Id, Last_Logged_In__c,Web_Access__c, CreatedDate, Contact_deactivated_on__c,LPAC_Member_Flag__c,Welcome_Email_Sent_Time__c from Contact where RIO_Contact__c = true AND Web_Access__c = true AND LPAC_Member_Flag__c = false and Welcome_Email_Sent_Time__c< LAST_N_YEARS:3 and ( Last_Logged_In__c < LAST_N_YEARS:3 or Last_Logged_In__c =NULL)'; //and PCMS_Contact_Type__c NOT IN: conList';
      	String sQuery = 'SELECT Id, Last_Logged_In__c, Web_Access__c, CreatedDate, Contact_deactivated_on__c, LPAC_Member_Flag__c, Welcome_Email_Sent_Time__c FROM Contact ' +
                'WHERE RIO_Contact__c = true AND Web_Access__c = true AND LPAC_Member_Flag__c = false ' +
                'AND Welcome_Email_Sent_Time__c < ' + formattedDate + ' ' +
                'AND (Last_Logged_In__c < ' + formattedDate + ' OR Last_Logged_In__c = NULL)';
        return Database.getQueryLocator(sQuery);
	}
    //This is a Batch class execute method
    global void execute(Database.BatchableContext BC, List<sObject> listCon){
        system.debug('Sizeof the scope '+listCon.size());
        system.debug('Recordsthe scope '+listCon);
        List<Contact> listContact = listCon;
     	if(!listContact.isEmpty()){
        	for(Contact con  : listContact){
            	//Iterate fetched Contacts, Last_Logged_In morethan 3Years and update Web Access and Contact deactivated on
            	if(con.Welcome_Email_Sent_Time__c != NULL && (System.now().addYears(-3) > con.Welcome_Email_Sent_Time__c) && 
                   ((con.Last_Logged_In__c == NULL) || (system.now().addYears(-3) > con.Last_Logged_In__c))){
                    con.Web_Access__c = false;
                    //con.Contact_deactivated_on__c = system.today();
            	}
        	}
          Database.update(listCon,false);//Update the list of records.
    	}	
    }
    
    global void finish(Database.BatchableContext BC){
        System.debug('Job ran succesfully');
    }
}