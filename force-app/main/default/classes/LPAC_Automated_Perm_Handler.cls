public with sharing class LPAC_Automated_Perm_Handler 
{
	public LPAC_Automated_Perm_Handler(){
    }
    
    public List<LPAC_Investment__c> getLPACInvestments(Id lpacMembershipId)
    {
        List<LPAC_Investment__c> existingInvs = [SELECT Id,       
                                                 Investment__r.CT_PE__Account_Vehicle__c,
                                                 Investment__r.CT_PE__Fund_Vehicle__c,
                                                 Investment__r.CT_PE__Account_Vehicle__r.CT_PE__Account__c,
                                                 Investment__r.CT_PE__Account_Vehicle__r.IRIS_Id__c,
                                                 Investment__r.CT_PE__Account_Vehicle__r.CT_PE__Account__r.CKA_Id__c,
                                                 Investment__r.CT_PE__Fund_Vehicle__r.PCMS_Id__c
                                                 FROM LPAC_Investment__c
                                                 WHERE LPAC_Membership__r.Id =: lpacMembershipId];            
        return existingInvs;
    }

	public List<Id> getLPACContacts(Id lpacMembershipId)
    {
        List<Id> lpacContacts = new List<Id>();   
        
        List<CT_PE__Permission__c> foo = [SELECT ID
                                         FROM CT_PE__Permission__c
                                         WHERE CT_PE__Contact__c IN : lpacContacts];

		lpacContacts.Add([SELECT Contact__c
                            FROM LPAC_Membership__c
                            WHERE Id =: lpacMembershipId].Contact__c);
        
        List<Interested_Parties__c> intParties = [SELECT Contact__c
                                                  FROM Interested_Parties__c
                                                  WHERE LPAC_Membership__c =: lpacMembershipId];
        
        for(Interested_Parties__c ip: intParties)
            lpacContacts.Add(ip.Contact__c);
        
        return lpacContacts;
    }    
    
    public List<CT_PE__Permission__c> createLPACPerm(LPAC_Investment__c lpacInv, List<Id> contactIds)
    {
        List<CT_PE__Permission__c> newPerms = new List<CT_PE__Permission__c>();
        for(Id contactId : contactIds)
        {
            newPerms.Add(createLPACPerm(lpacInv, contactId));
        }
		
		return newPerms; 
    }
    public CT_PE__Permission__c createLPACPerm(LPAC_Investment__c lpacInv, Id contactId)
    {
        CT_PE__Finaccount__c foundInv = [SELECT Id,
                                        CT_PE__Fund_Vehicle__c,
                                        CT_PE__Account_Vehicle__c,
                                        CT_PE__Account_Vehicle__r.CT_PE__Account__c
                                        FROM CT_PE__Finaccount__c 
                                        WHERE Id =: lpacInv.Investment__c];
        
        System.debug('Fund Id: ' + foundInv.CT_PE__Fund_Vehicle__c);
        System.debug('Investor Id: ' + foundInv.CT_PE__Account_Vehicle__c);
        System.debug('Company Id: ' + foundInv.CT_PE__Account_Vehicle__r.CT_PE__Account__c);
        System.debug('Investment Id: ' + lpacInv.Investment__c);
        System.debug('Permission Type Id: ' + [SELECT Id FROM CT_PE__Permission_Type__c WHERE Migration_Id__c = '20051'].Id);
        System.debug('Contact Id: ' + contactId);
        
        
        
        return new CT_PE__Permission__c
                        (
                            CT_PE_Fund_Vehicle__c = foundInv.CT_PE__Fund_Vehicle__c,
                            CT_PE__Account_Vehicle__c = foundInv.CT_PE__Account_Vehicle__c,
                            CT_PE__Account__c = foundInv.CT_PE__Account_Vehicle__r.CT_PE__Account__c,
                            CT_PE__Investment__c = lpacInv.Investment__c,
                            CT_PE__Contact__c = contactId,
                            CT_PE__Permission_Type__c = [SELECT Id FROM CT_PE__Permission_Type__c WHERE Migration_Id__c = '20051'].Id,
                            CT_PE__Alert_Status__c = 'Active',
                            CT_PE__Status__c = 'Active'
                        );
    }
    
    public List<CT_PE__Permission__c> getLPACPerm(Id fundId, Id investorId, Id contactId)
    {
        return [SELECT Id
                FROM CT_PE__Permission__c
                WHERE CT_PE_Fund_Vehicle__c =: fundId
                AND CT_PE__Account_Vehicle__c =: investorId
                AND CT_PE__Contact__c =: contactId
                AND CT_PE__Permission_Type__r.Migration_Id__c = '20051'];
        
    }
    
    public List<CT_PE__Permission__c> getLPACPerm(Id fundId, Id investorId, List<Id> contactId)
    {
        return [SELECT Id
                FROM CT_PE__Permission__c
                WHERE CT_PE_Fund_Vehicle__c =: fundId
                AND CT_PE__Account_Vehicle__c =: investorId
                AND CT_PE__Contact__c IN: contactId
                AND CT_PE__Permission_Type__r.Migration_Id__c = '20051'];
        
    }
    
    
    //Interested Parties
    //UPDATE
    public void altIntPartyUpdate(Map<Id,Interested_Parties__c> newMap, Map<Id,Interested_Parties__c> oldMap)
    {
        for(Interested_Parties__c ip : newMap.values())
        {
            //Not possible with given field read levels
            //Change in both Contact and LPAC
            /*if((ip.Contact__c != oldMap.get(ip.Id).Contact__c) && (ip.LPAC_Membership__c != oldMap.get(ip.Id).LPAC_Membership__c))
            {
                altIntPartyInsert(newMap);
                altIntPartyDelete(oldMap);
            }*/
            //Change in Contact (but same LPAC)
            //else if(ip.Contact__c != oldMap.get(ip.Id).Contact__c)
            if(ip.Contact__c != oldMap.get(ip.Id).Contact__c)
            {
                List<CT_PE__Permission__c> existPerms = new List<CT_PE__Permission__c>();                
            	List<CT_PE__Permission__c> newPerms = new List<CT_PE__Permission__c>();
                
                //Find all Investments in LPAC Membership
                List<LPAC_Investment__c> existingInvs = getLPACInvestments(ip.LPAC_Membership__c);
                                
                for(LPAC_Investment__c existingInv : existingInvs)
                {
                    //Delete all perms pointing to old contact
                    existPerms.AddAll(getLPACPerm(existingInv.Investment__r.CT_PE__Fund_Vehicle__c,
                                                  existingInv.Investment__r.CT_PE__Account_Vehicle__c,
                                                  oldMap.get(ip.Id).Contact__c));                      
                    
                    //Create perm pointing to new contact
                    newPerms.Add(createLPACPerm(existingInv, ip.Contact__c));
                   
                }                
                
                DELETE existPerms;
                INSERT newPerms;
           
            }
            /*
            //Change in LPAC Membership (but same Contact)
            else if(ip.LPAC_Membership__c != oldMap.get(ip.Id).LPAC_Membership__c)
            {
           		
           		List<CT_PE__Permission__c> existPerms = new List<CT_PE__Permission__c>();                
            	List<CT_PE__Permission__c> newPerms = new List<CT_PE__Permission__c>();
                
                //Find all Investments in OLD LPAC Membership                
                for(LPAC_Investment__c existingInv : getLPACInvestments(oldMap.get(ip.Id).LPAC_Membership__c))
                {
                    //Delete all perms pointing to Investment
                    existPerms.AddAll(getLPACPerm(existingInv.Investment__r.CT_PE__Fund_Vehicle__c,
                                               	  existingInv.Investment__r.CT_PE__Account_Vehicle__c,
                                       			  ip.Contact__c));  
                }
                //Find all Investments in new LPAC Membership        
                for(LPAC_Investment__c newInv: getLPACInvestments(ip.LPAC_Membership__c))
                {
                    //Create perms for investments from new LPAC
                    newPerms.Add(createLPACPerm(newInv, ip.Contact__c));                    
                }
                
                DELETE existPerms;
                INSERT newPerms;
            }*/
        }
    }
    
    //INSERT
    public void altIntPartyInsert(Map<Id,Interested_Parties__c> newMap)
    {
        for(Interested_Parties__c ip : newMap.values())
        {                         
            List<CT_PE__Permission__c> newPerms = new List<CT_PE__Permission__c>();            
            
            //Add permissions for each investment in LPAC Membership
            for(LPAC_Investment__c existingInv : getLPACInvestments(ip.LPAC_Membership__c))
            {
                newPerms.Add(createLPACPerm(existingInv, ip.Contact__c));
            }                
            
            INSERT newPerms;           
        }
    }
    
    //DELETE
    public void altIntPartyDelete(Map<Id,Interested_Parties__c> newMap)
    {
        if(newMap != null)
        {
            for(Interested_Parties__c ip : newMap.values())
            {
                List<CT_PE__Permission__c> existPerms = new List<CT_PE__Permission__c>();        
                
                //Find all Investments in LPAC Membership
                for(LPAC_Investment__c existingInv : getLPACInvestments(ip.LPAC_Membership__c))
                {
                    //Delete all perms pointing to old contact
                    existPerms.AddAll(getLPACPerm(existingInv.Investment__r.CT_PE__Fund_Vehicle__c,
                                                  existingInv.Investment__r.CT_PE__Account_Vehicle__c,
                                                  ip.Contact__c));   
                }                
                DELETE existPerms;
            }
        }
    }
    
    
    //LPAC Investment
    //UPDATE
    /*public void lpacInvestUpdate(Map<Id,LPAC_Investment__c> newMap, Map<Id,LPAC_Investment__c> oldMap)
    {
        for(LPAC_Investment__c lpacInv : newMap.values())
        {
			//Change in both Investment and LPAC
			if((lpacInv.Investment__c != oldMap.get(lpacInv.Id).Investment__c) && (lpacInv.LPAC_Membership__c != oldMap.get(lpacInv.Id).LPAC_Membership__c)) 
            {
                lpacInvestInsert(newMap);
                lpacInvestDelete(oldMap);
            }
            //Change in Investment
            else if(lpacInv.Investment__c != oldMap.get(lpacInv.Id).Investment__c)
            {
                //Get contacts from LPAC
                List<Id> lpacContacts = getLPACContacts(lpacInv.LPAC_Membership__c);
                
                //Delete permissions from old Investment
                DELETE getLPACPerm(oldMap.get(lpacInv.Id).Investment__r.CT_PE__Fund_Vehicle__c,
                                   oldMap.get(lpacInv.Id).Investment__r.CT_PE__Account_Vehicle__c,
                                   lpacContacts);                        
                
                //INSERT permission for new Investment
                INSERT createLPACPerm(lpacInv, lpacContacts);   
                
            }
            
            //Change in LPAC
            //else if(lpacInv.LPAC_Membership__c != oldMap.get(lpacInv.Id).LPAC_Membership__c)
            if(lpacInv.LPAC_Membership__c != oldMap.get(lpacInv.Id).LPAC_Membership__c)
            {
                //Get contacts for old and new LPAC
                List<Id> lpacContactsOld = getLPACContacts(oldMap.get(lpacInv.Id).LPAC_Membership__c);
                List<Id> lpacContactsNew = getLPACContacts(lpacInv.LPAC_Membership__c);
                
                //Delete permissions for old LPAC
                DELETE getLPACPerm(oldMap.get(lpacInv.Id).Investment__r.CT_PE__Fund_Vehicle__c,
                                   oldMap.get(lpacInv.Id).Investment__r.CT_PE__Account_Vehicle__c,
                                   lpacContactsOld);    
                
                
                //INSERT permission for new LPAC
                INSERT createLPACPerm(lpacInv, lpacContactsNew);   
            }
        }
    }*/
    
    //INSERT
    public void lpacInvestInsert(Map<Id,LPAC_Investment__c> newMap)
    {
        for(LPAC_Investment__c lpacInv : newMap.values())
        {   
            if(lpacInv != null)
            	INSERT createLPACPerm(lpacInv, getLPACContacts(lpacInv.LPAC_Membership__c));
        }
    }
    
    //DELETE
    public void lpacInvestDelete(Map<Id,LPAC_Investment__c> newMap)
    {
        for(LPAC_Investment__c lpacInv : newMap.values())
        {   
            CT_PE__Finaccount__c foundInv = [SELECT ID,
                                         CT_PE__Fund_Vehicle__c,
                                         CT_PE__Account_Vehicle__c
                                         FROM CT_PE__Finaccount__c
                                         WHERE Id =:lpacInv.Investment__c];
            
            DELETE getLPACPerm(foundInv.CT_PE__Fund_Vehicle__c,
                               foundInv.CT_PE__Account_Vehicle__c,
                               getLPACContacts(lpacInv.LPAC_Membership__c));   
        }
    }
    
    //LPAC Membership
    //Only need to evaluate contact value for LPAC Membership trigger
    //UPDATE
    public void lpacMembershipUpdate(Map<Id,LPAC_Membership__c> newMap, Map<Id,LPAC_Membership__c> oldMap)
    {
        for(LPAC_Membership__c lpac : newMap.values())
        {            
            //Change in Contact
            if(lpac.Contact__c != oldMap.get(lpac.Id).Contact__c)
            {
                //Old Contact exists
                if(oldMap.get(lpac.Id).Contact__c != null)
                	lpacMembershipDelete(oldMap.get(lpac.Id));
                
                //New Contact saved exists
                if(lpac.Contact__c != null)
                    lpacMembershipInsert(lpac);
            }
        }
    }
    
    public void beforeLPACInsert(Map<Id,LPAC_Membership__c> newMap)
    {
        if(newMap != null)
        {
            for(LPAC_Membership__c lpac : newMap.values())
            {
                updateLPACName(lpac);
            }
        }
    }
    
    public void beforeLPACUpdate(Map<Id,LPAC_Membership__c> newMap, Map<Id,LPAC_Membership__c> oldMap)
    {
        for(LPAC_Membership__c lpac : newMap.values())
        {            
            //Change in Contact
            if(lpac.Contact__c != oldMap.get(lpac.Id).Contact__c)
            {
                updateLPACName(lpac);
            }
        }
    }
    public void updateLPACName(LPAC_Membership__c lpac)
    {
        if(lpac.Contact__c != null && lpac.Fund_Product__c != null)
        {
            string contactName = [SELECT Full_Name__c  FROM Contact where Id =: lpac.Contact__c].Full_Name__c ;
            string productName = [SELECT Name FROM CT_PE__Fund__c where Id =: lpac.Fund_Product__c].Name;   
            lpac.Name = contactName + ' - ' + productName;            
        }
    }
    
    public void lpacMembershipInsert(LPAC_Membership__c lpac)
    {
        System.debug('LPAC Membership Insert');
        if(lpac.Contact__c != null)
        {
            List<CT_PE__Permission__c> newPerms = new List<CT_PE__Permission__c>();
            
            System.debug(lpac.Id);
            for(LPAC_Investment__c lpacInv: getLPACInvestments(lpac.Id))
            {
    			System.debug('Contact ID: ' + lpac.Contact__c);
                System.debug(lpacInv);
                newPerms.Add(createLPACPerm(lpacInv, lpac.Contact__c));
            }
            
            System.debug(newPerms);
            INSERT newPerms;
            System.debug('LPAC Membership Permissions Upserted');
        }     
    }
    //INSERT
    public void lpacMembershipInsert(Map<Id,LPAC_Membership__c> newMap)
    {
        for(LPAC_Membership__c lpac : newMap.values())
        {
            lpacMembershipInsert(lpac);
        }
    }
    
    public void lpacMembershipDelete(LPAC_Membership__c lpac)
    {
        System.debug('LPAC Membership Delete');
        List<CT_PE__Permission__c> existPerms = new List<CT_PE__Permission__c>();
        for(LPAC_Investment__c lpacInv: getLPACInvestments(lpac.Id))
        {
            System.debug('Contact ID: ' + lpac.Contact__c);
            System.debug(lpacInv);
            CT_PE__Finaccount__c foundInv = [SELECT ID,
                                         CT_PE__Fund_Vehicle__c,
                                         CT_PE__Account_Vehicle__c
                                         FROM CT_PE__Finaccount__c
                                         WHERE Id =: lpacInv.Investment__c];
            
            existPerms.AddAll(getLPACPerm(foundInv.CT_PE__Fund_Vehicle__c,
                                          foundInv.CT_PE__Account_Vehicle__c,
                                          getLPACContacts(lpac.Id)));
        }
        
        System.debug('LPAC Membership Permissions Deleted');
        DELETE existPerms;
    }
    //DELETE
    public void lpacMembershipDelete(Map<Id,LPAC_Membership__c> newMap)
    {
        for(LPAC_Membership__c lpac : newMap.values())
        {
        	lpacMembershipDelete(lpac);
        }
    }
}