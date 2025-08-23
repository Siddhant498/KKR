public class ArchivePermissions implements Queueable {
public List<CT_PE__Permission__c> deletedPermissions;
	public ArchivePermissions (List<CT_PE__Permission__c> permissions) {
		this.deletedPermissions = permissions;
	}
    public void execute(QueueableContext context) {    
		List<Deleted_Permissions__c> listdps= new List<Deleted_Permissions__c>();
        for(CT_PE__Permission__c perRec:deletedPermissions){
			System.debug('perRec'+perRec);
			Deleted_Permissions__c delperrec= new Deleted_Permissions__c();
			delperrec.Active__c = perRec.CT_PE__Active__c ;
			delperrec.Alert_on_Mailing__c = perRec.Alert_on_Mailing__c ;
			delperrec.Alert_Status__c = perRec.CT_PE__Alert_Status__c;
			delperrec.Alerts__c = perRec.CT_PE__Alerts__c ;
			delperrec.Account__c = perRec.CT_PE__Account__c ;
			delperrec.Company_Investor_Company_Str__c = perRec.Company_Investor_Company__c ;
			delperrec.Company_External_Id_Str__c = perRec.Company_External_Id__c ;
			delperrec.Company_Str__c = String.Valueof(perRec.CT_PE__Account__c);
			delperrec.Composite_Id__c = perRec.Composite_Id__c ;
			delperrec.Contact__c = perRec.CT_PE__Contact__c ;
			delperrec.Contact_External_Id_Str__c = perRec.Contact_External_Id__c ;
			delperrec.Contact_ID_Str__c = perRec.Contact_ID__c ;
			delperrec.Contact_Str__c = String.Valueof(perRec.CT_PE__Contact__c) ;
			delperrec.Contact_Type_Str__c = perRec.Contact_Type__c ;
			delperrec.Created_by_TBA__c = perRec.Created_by_TBA__c ;
			delperrec.Data_Governance_Log__c = perRec.Data_Governance_Log__c ;
			delperrec.Data_Governance_Log_Str__c =String.Valueof(perRec.Data_Governance_Log__c) ;
			delperrec.End_Date__c = perRec.CT_PE__End_Date__c ;
			delperrec.Fund__c = perRec.CT_PE_Fund_Vehicle__c ;
			delperrec.Fund_Str__c = String.Valueof(perRec.CT_PE_Fund_Vehicle__c) ;
			delperrec.Fund_Investment_Fund_Str__c = perRec.Fund_Investment_Fund__c ;
			delperrec.Fund_External_Id_Str__c = perRec.Fund_External_Id__c ;
			delperrec.Fund_ID__c = perRec.Fund_ID__c ;
			delperrec.Fund_Type__c = perRec.Fund_Type__c ;
			delperrec.Investment__c = perRec.CT_PE__Investment__c ;
			delperrec.Investment_Str__c = String.Valueof(perRec.CT_PE__Investment__c) ;
			delperrec.Investment_Account__c = perRec.CT_PE__Investment_Account__c ;
			delperrec.Investment_Account_Str__c = String.Valueof(perRec.CT_PE__Investment_Account__c);
			delperrec.Investment_Vehicle__c = perRec.CT_PE__Account_Vehicle__c ;
			delperrec.Investor_Str__c = String.Valueof(perRec.CT_PE__Account_Vehicle__c);
			delperrec.Investor_Investment_Investor_Str__c = perRec.Investor_Investment_Investor__c ;
			delperrec.Investor_External_Id__c = perRec.Investor_External_Id__c ;
			delperrec.Investor_Type__c = perRec.Investor_Type__c ;
			delperrec.IRIS_ID__c = perRec.IRIS_ID__c ;
			delperrec.Is_Deleted__c = perRec.Is_Deleted__c ;
			delperrec.Last_Modified_By__c = perRec.LastModifiedById ;
			delperrec.LPAC_Membership__c = perRec.LPAC_Membership__c ;
			delperrec.LPAC_Membership_Str__c = String.Valueof(perRec.LPAC_Membership__c) ;
			delperrec.LPAC_Membership_External_Id_Str__c = perRec.LPAC_Membership_External_Id__c ;
			delperrec.Migration_Id__c = perRec.Migration_Id__c ;
			delperrec.Migration_Source__c = perRec.Migration_Source__c;
			delperrec.Partnership__c = perRec.Partnership__c ;
			delperrec.Partnership_Str__c = String.Valueof(perRec.Partnership__c) ;
			delperrec.Permission_Company_InvestorCompany_Str__c = perRec.Permission_Company_Investor_Company__c ;
			delperrec.Permission_Created__c = perRec.CreatedbyID ;
			delperrec.Permission_Createddate__c = perRec.createddate ;
			delperrec.Permission_Id_18_Str__c = perRec.Permission_Id_18__c ;
			delperrec.Permission_Last_Modified_Date__c = perRec.lastmodifieddate ;
			delperrec.Permission_Type__c = perRec.CT_PE__Permission_Type__c ;
			delperrec.Permission_Type_External_Id_Str__c = perRec.Permission_Type_External_Id__c ;
			delperrec.Permission_Type_Str__c = String.Valueof(perRec.CT_PE__Permission_Type__c) ;
			delperrec.Product__c = perRec.CT_PE__Fund__c ;
			delperrec.Product_Str__c = String.Valueof(perRec.CT_PE__Fund__c) ;
			delperrec.Running_User_Bypass_Validation_Str__c = perRec.Running_User_Bypass_Validation__c ;
			delperrec.SFDC_Composite_Id__c = perRec.SFDC_Composite_Id__c;
			delperrec.Shadow_Subscription__c = perRec.Shadow_Subscription__c ;
			delperrec.Shadow_Subscription_Str__c = String.Valueof(perRec.Shadow_Subscription__c) ;
			delperrec.Start_Date__c = perRec.CT_PE__Start_Date__c;
			delperrec.Status__c = perRec.CT_PE__Status__c ;
			listdps.add(delperrec);
        }
		if(!listdps.isEmpty()){
			insert listdps;
		}
        
    }
}