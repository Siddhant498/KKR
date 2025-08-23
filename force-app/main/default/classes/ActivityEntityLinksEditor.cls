public class ActivityEntityLinksEditor {

    /*private static String BaseUrl{
        get{
            if(BaseUrl == null){
                BaseUrl__c base = BaseUrl__c.getOrgDefaults();
                BaseUrl = base.Url__c;
            }
            return BaseUrl;
        }
        private set;
    }

    private static String CreateActivityEntityAnchor(String id, String name){
        return '<a class="ActivityEntityLink" id="' + id + '" href="'+ BaseUrl + '/' + id + '" >' + name + '</a>';
    }

    private static String BuildEntityLinkQuery(List<Schema.DescribeFieldResult> fieldsToReturn, String linkBUField,
            string objectName, string linkedObjectName, string idKeySet){
        Set<String> fieldsNoDupes = new Set<String>{'Id', 'Name', objectName};
        for(Schema.DescribeFieldResult dfr : fieldsToReturn)
        {
            fieldsNoDupes.add(dfr.getName());
            fieldsNoDupes.add(dfr.getRelationshipName() + '.Name');
        }

        if( linkBUField != null )
            fieldsNoDupes.add(linkBUField);

        String soql =
                'SELECT ' + String.join(new List<String>(fieldsNoDupes), ',') +
                        ' FROM ' + linkedObjectName + ' WHERE ' + objectName + ' IN :' + idKeySet;
        system.debug( '!!!!!DEBUG: soql looks like ' + soql );
        return soql;
    }

    public static void RebuildEntityLinks(List<Company_News__c> cns, Map<Schema.DescribeFieldResult, Schema.DescribeFieldResult> LinkFieldToActivityField)
    {

        system.debug('!!!!!DEBUG: inside ActivityEntityLinksEditor.RebuildEntityLinks for company news');
        system.debug( '!!!!!DEBUG: cns looks like ' + cns );
        if( cns == null || cns[ 0 ].id == null) //new entry
            return;
        Map<Id, Company_News__c> cnMap = new Map<Id,Company_News__c>(cns);
        Set<Id> companyNewsIds = cnMap.keySet(); //This seems useless but it's for the query dynamic binding. Don't remove it.
        Map<Id, List<Company_News_Link__c>> cnIdToLinks = new Map<Id, List<Company_News_Link__c>>();

        list<Company_News_Link__c> cnlinkList = Database.Query(
                BuildEntityLinkQuery( new List<Schema.DescribeFieldResult>(LinkFieldToActivityField.keySet()), null,
                        'Company_News__c', 'Company_News_Link__c', 'companyNewsIds'));
        for(Company_News_Link__c cnlink : cnlinkList){
            system.debug('!!!!!DEBUG: this cnlink looks like '+ cnlink );
            if(!cnIdToLinks.containsKey(cnlink.Company_News__c)){
                cnIdToLinks.put(cnlink.Company_News__c, new List<Company_News_Link__c>());
            }
            cnIdToLinks.get(cnlink.Company_News__c).add(cnlink);
        }

        system.debug('!!!!!DEBUG: cnIdToLinks looks like '+ cnIdToLinks );
        for(Id cnId : cnIdToLinks.keySet()){
            Company_News__c thisCompanyNews = cnMap.get(cnId);
            List<Company_News_Link__c> theseActivityLinks = cnIdToLinks.get(cnId);
            system.debug('!!!!!DEBUG: theseActivityLinks looks like '+ theseActivityLinks );
            StringifyEntityLinks(thisCompanyNews, theseActivityLinks, LinkFieldToActivityField);
        }
    }

    public static void RebuildEntityLinks(List<CT_PE__Activity__c> acts, Map<Schema.DescribeFieldResult, Schema.DescribeFieldResult> LinkFieldToActivityField, Schema.DescribeFieldResult BUEntity, Schema.DescribeFieldResult BUEntityField){

        Map<Id, CT_PE__Activity__c> actMap = new Map<Id,CT_PE__Activity__c>(acts);
        Set<Id> ActivityIds = actMap.keySet(); //This seems useless but it's for the query dynamic binding. Don't remove it.
        Map<Id, List<CT_PE__Activity_Link__c>> ActivityIdToLinks = new Map<Id, List<CT_PE__Activity_Link__c>>();

        String BUEntityFieldStringified = BUEntity.getRelationshipName() + '.' + BUEntityField.getName();

        list<CT_PE__Activity_Link__c> actlinkList = Database.Query(BuildEntityLinkQuery( new List<Schema.DescribeFieldResult>(
                LinkFieldToActivityField.keySet()), BUEntityFieldStringified,
                'CT_PE__Activity__c', 'CT_PE__Activity_Link__c', 'ActivityIds' ));
        if(!actlinkList.isEmpty())
        {
            for(CT_PE__Activity_Link__c actlink : actlinkList )
            {
                if(!ActivityIdToLinks.containsKey(actlink.CT_PE__Activity__c)){
                    ActivityIdToLinks.put(actlink.CT_PE__Activity__c, new List<CT_PE__Activity_Link__c>());
                }
                ActivityIdToLinks.get(actlink.CT_PE__Activity__c).add(actlink);
            }
        }
        else
        {
            for(CT_PE__Activity__c activityHere: acts)
            {
                system.debug('give me the entities:'+activityHere);
                if(!ActivityIdToLinks.containsKey(activityHere.Id))
                {
                    ActivityIdToLinks.put(activityHere.Id, new List<CT_PE__Activity_Link__c>());
                }
            }
        }

        for(Id ActId : ActivityIdToLinks.keySet()){
            CT_PE__Activity__c thisActivity = actMap.get(ActId);
            List<CT_PE__Activity_Link__c> theseActivityLinks = ActivityIdToLinks.get(ActId);
            StringifyEntityLinks(thisActivity, theseActivityLinks, LinkFieldToActivityField);
            AddEntityBusinessUnits(thisActivity, theseActivityLinks, BUEntity, BUEntityField);
        }
    }
    static Map<String, Activity_RTF_Field_To_Plain_Text_Field__c> rtfFieldToPlainTextFieldSettings = Activity_RTF_Field_To_Plain_Text_Field__c.getAll();

    private static void StringifyEntityLinks(SObject parent, List<SObject> links, Map<Schema.DescribeFieldResult, Schema.DescribeFieldResult> LinkFieldToActivityField){
        Map<String, List<String> > fieldTextSets = new Map<String, List<String> >();

        Map<String,Activity_RTF_Field_To_Plain_Text_Field__c> rtfFieldToPlainTextField = new Map<String,Activity_RTF_Field_To_Plain_Text_Field__c>();

        String SObjectName = parent.getSobjectType().getDescribe().getName();

        for(Activity_RTF_Field_To_Plain_Text_Field__c fieldMapping : rtfFieldToPlainTextFieldSettings.values() ) {
            if (fieldMapping.SObject__c == SObjectName) {
                if (rtfFieldToPlainTextField.containsKey(fieldMapping.RTF_Field_Name__c)) {
                    throw new ApplicationException ('RTF_Field_Name__c ' + fieldMapping.RTF_Field_Name__c + ' exists multiple times for SObject ' + SObjectName + ' in Activity_RTF_Field_To_Plain_Text_Field__c custom setting.  There should not be multiple records with this same combination.');
                }

                rtfFieldToPlainTextField.put(fieldMapping.RTF_Field_Name__c, fieldMapping);
            }
        }

        string plainTextFieldName;

        for(Schema.DescribeFieldResult dfr : LinkFieldToActivityField.values()){
            fieldTextSets.put(dfr.getName(), new List<String>());

            if (rtfFieldToPlainTextField.containsKey(dfr.getName())) {
                plainTextFieldName = rtfFieldToPlainTextField.get(dfr.getName()).Plain_Text_Field_Name__c;
                fieldTextSets.put(plainTextFieldName, new List<String>());
            }
            else {
                throw new ApplicationException ('RTF field ' + dfr.getName() + ' does not have a value in custom setting Activity_RTF_Field_To_Plain_Text_Field__c to get the plain text name.');
            }
        }

        for(SObject link : links){
            for(Schema.DescribeFieldResult dfr : LinkFieldToActivityField.keySet()){
                if( String.isNotBlank( String.valueOf(link.get( dfr.getSObjectField() ))) ){

                    String htmlEntity = CreateActivityEntityAnchor(String.valueOf(link.get(dfr.getName())), String.valueOf(link.getSObject(dfr.getRelationshipName()).get('Name')));
                    String plaintextEntity = String.valueOf(link.getSObject(dfr.getRelationshipName()).get('Name'));
                    String htmlParentField = LinkFieldToActivityField.get(dfr).getName();
                    String plaintextParentField = rtfFieldToPlainTextField.get(htmlParentField).Plain_Text_Field_Name__c;

                    fieldTextSets.get(htmlParentField).add(htmlEntity);
                    fieldTextSets.get(plaintextParentField).add(plaintextEntity);
                    break;
                }
            }
        }

        for(String fieldName : fieldTextSets.keySet()){
            parent.put(fieldName, String.join(fieldTextSets.get(fieldName), ','));
        }
    }

    private static void AddEntityBusinessUnits(CT_PE__Activity__c act, List<CT_PE__Activity_Link__c> actlinks, Schema.DescribeFieldResult BUEntity, Schema.DescribeFieldResult BUEntityField){
        Set<String> BusinessUnits = new Set<String>();

        for(CT_PE__Activity_Link__c actlink : actlinks){
            if(actlink.get(BUEntity.getName()) != null){
                BusinessUnits.add(String.valueOf(actlink.getSObject(BUEntity.getRelationshipName()).get(BUEntityField.getName())));
            }
        }
        act.CT_PE__Group__c = String.join(new List<String>(BusinessUnits),';');
    }

    public static void CheckResolved(List<CT_PE__Activity__c> acts, Decimal FK){
        Map<String, List<String> > TypeToRequiredFields = new Map<String, List<String> >();

        Map<Id,Schema.RecordTypeInfo> rtMapById = Schema.SObjectType.CT_PE__Activity__c.getRecordTypeInfosById();

        list<ResolveField__c> rulesList = [select ActivityType__c, FieldName__c from ResolveField__c where FunctionalityKey__c = :FK and Required__c = true and FieldName__c != 'Resolved__c'];
        for(ResolveField__c rule : rulesList){
            if(TypeToRequiredFields.containsKey(rule.ActivityType__c)){
                TypeToRequiredFields.get(rule.ActivityType__c).add(rule.FieldName__c);
            }
            else{
                TypeToRequiredFields.put(rule.ActivityType__c, new List<String>{rule.FieldName__c});
            }
        }

        string activityRecordTypeDeveloperName;

        for(CT_PE__Activity__c act: acts){
            if(act.CT_PE__Resolved__c == false){
                activityRecordTypeDeveloperName = rtMapById.get(act.RecordTypeId).getName();
                act.CT_PE__Resolved__c = CheckResolvedSingle(act, TypeToRequiredFields.get(activityRecordTypeDeveloperName));
            }
        }
    }

    public static Boolean CheckResolvedSingle(CT_PE__Activity__c act, List<String> requiredFields){
        if(requiredFields == null || requiredFields.isEmpty()) return false;
        for(String fieldName : requiredFields){
            if(String.isBlank(String.valueOf(act.get(fieldName)))){
                return false;
            }
        }

        return true;
    }

    public static list<String> fetchProfilesToSkipRTSelection(){
        List<string> profilesToSkipRTSelection = new list<string>();
        if(Application_Settings__c.getAll().get('ProfilesToSkipRTSelection') != null){
            for(String profileName : Application_Settings__c.getAll().get('ProfilesToSkipRTSelection').Setting_Value__c.split(';')){
                profilesToSkipRTSelection.add(profileName.trim());
            }
        }
        return profilesToSkipRTSelection;
    }*/

    public static String getLookUpFieldAPIName(String objectName, String recordId) {
        Map<String, String> mapOfObjAndFieldAPI = new Map<String, String>();
        mapOfObjAndFieldAPI.put('project__c', 'CT_PE__Project__c');
        mapOfObjAndFieldAPI.put('account','CT_PE__Account__c');
        if(objectName.toLowerCase() == 'contact') {
            Contact con = [SELECT Id, recordtype.name FROM Contact where Id=:recordId];
            system.debug('recordtype.name: ' +con.recordtype.name);
            if(con.recordtype.name == 'Internal Contact') {
                mapOfObjAndFieldAPI.put('contact','CT_PE__Employee__c');
            } else {
                mapOfObjAndFieldAPI.put('contact','CT_PE__Contact__c');
            }
        }
        mapOfObjAndFieldAPI.put('ct_pe__office__c','Branch__c');
        mapOfObjAndFieldAPI.put('opportunity','CT_PE__Opportunity__c' );

        return mapOfObjAndFieldAPI.get(objectName.toLowerCase());

    }

    public static string getViewAllUrlLink(String objectName, String recordId) {
        Map<String, String> mapOfObjAndViewAllUrl = new Map<String, String>();
        String urlReturned = '/apex/S1SmartList?smartList=';
        mapOfObjAndViewAllUrl.put('project__c', 'Project__cCT_PE__Activity_Link__c');
        mapOfObjAndViewAllUrl.put('account','AccountCT_PE__Activity_Link__c');
        if(objectName.toLowerCase() == 'contact') {
            Contact con = [SELECT Id, recordtype.name FROM Contact where Id=:recordId];
            if(con.recordtype.name == 'External Contact') {
                mapOfObjAndViewAllUrl.put('contact','ContactCT_PE__Activity_Link__c');
            } else if(con.recordtype.name == 'Internal Contact') {
                mapOfObjAndViewAllUrl.put('contact','EmployeeCT_PE__Activity_Link__c');
            }
        }
        mapOfObjAndViewAllUrl.put('ct_pe__office__c','BranchCT_PE__Activity_Link__c' );
        mapOfObjAndViewAllUrl.put('opportunity','OpportunityCT_PE__Activity_Link__c' );
        urlReturned+=mapOfObjAndViewAllUrl.get(objectName.toLowerCase())+'&parentId='+recordId;
        return urlReturned;
    }

}