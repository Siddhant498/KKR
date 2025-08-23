public class RIOFlagFalseContactCleanup implements Queueable {
public List<Contact> rcos;
    public RIOFlagFalseContactCleanup (List<Contact> cos) {
        this.rcos = cos;
    }
    public void execute(QueueableContext context) { 
        set<id> conids=new set<id>();
        for(Contact con:rcos){
            conids.add(con.id);
        }
    
        //RIO should remove Contact from all LPAC Membership records
        system.debug('conids'+conids);
        list<LPAC_Membership__c>  ulrs=new list<LPAC_Membership__c>();
        list<LPAC_Membership__c> lpacs=  [SELECT Id, Contact__c FROM LPAC_Membership__c WHERE Contact__c IN :conids];
        for(LPAC_Membership__c lr: lpacs){
            lr.Contact__c=null;
            ulrs.add(lr);
        }
        system.debug('ulrs'+ulrs);

        if(!ulrs.isEmpty()){
        system.debug('delete urls');

            update ulrs;
        }
        
        //Delete ‘Alternates/Interested Parties’ records
        list<Interested_Parties__c> ips=     [SELECT Id, Contact__c FROM Interested_Parties__c  WHERE Contact__c IN :conids];
        system.debug('ips'+ips);

        if(!ips.isEmpty()){
        system.debug('Deete ips');

            delete ips;
        }
        
        //RIO should delete all group Contact Association records
       list<Contact_Association__c> cas=     [SELECT Id, Individual_Contact__c FROM Contact_Association__c  WHERE Individual_Contact__c IN :conids];
       system.debug('cas'+cas);

        if(!cas.isEmpty()){
        system.debug('Delete cas');

            delete cas;
        }
    }
}