public with sharing class Homepage_CongaLinks_Controller {
    public List<Link__c> links {get;private set;}


    public Homepage_CongaLinks_Controller(){
        loadLinks();
    }

    private void loadLinks(){
        links = new List<Link__c>();
        List<Link__c> masterLinklist = [select id, Name, URL__c, Partner_Server_URL__c, Label__c, Permission_Assignment__c from Link__c order by Order__c ASC];

        for(Link__c l:masterLinklist){
            Boolean hasPermission = false;
            if(String.isBlank(l.Permission_Assignment__c)){
                continue;
            } else {
                for(String permissionName: l.Permission_Assignment__c.split(';')){
                    if(FeatureManagement.checkPermission(permissionName.trim())){
                        system.debug('Adding link: '+ l.Name);
                        hasPermission = true;
                        break;
                    }
                }
            }

            if(hasPermission){
                l.URL__c.replace('{!$Api.Partner_Server_URL_370}', l.Partner_Server_URL__c);
                l.URL__c.replace('{!$User.Id}', UserInfo.getUserId());
                links.add(l);
            }

        }
    }
}