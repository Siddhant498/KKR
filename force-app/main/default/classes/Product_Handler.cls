public class Product_Handler {

    public void populateLongname(List<CT_PE__Fund__c > newpro, Map<Id, CT_PE__Fund__c > oldpro){
        for(CT_PE__Fund__c prorec:newpro){            
            if((oldpro!=null && oldpro.get(prorec.id)!= null && oldpro.get(prorec.id).CT_PE__Long_Name__c != prorec.CT_PE__Long_Name__c
               && String.isBlank(oldpro.get(prorec.id).CT_PE__Long_Name__c)) ||  (String.isBlank(prorec.CT_PE__Long_Name__c)) ){
            prorec.CT_PE__Long_Name__c= prorec.name;
        }
    }
    }
  
}