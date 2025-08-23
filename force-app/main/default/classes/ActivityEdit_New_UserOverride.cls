public with sharing class ActivityEdit_New_UserOverride {
	public class ActivityEditException extends Exception {}
	@TestVisible private static Activity_Edit_Setting__mdt testOverride = new Activity_Edit_Setting__mdt();
	@AuraEnabled
	public static String getCustomSmartButtonGroupName(){
		String smartButtonGroupName = '';
		CT_UI__ApplicationConfiguration__c profileAppSetting = CT_UI__ApplicationConfiguration__c.getInstance(UserInfo.getProfileId());
		if(profileAppSetting == null) {
			profileAppSetting = CT_UI__ApplicationConfiguration__c.getOrgDefaults();
		}

		if(profileAppSetting == null) {
			throw new ActivityEditException('NO_SETTINGS');
		}
		System.debug('profileAppSetting: ' + profileAppSetting);
		String activityEditSettingName = profileAppSetting.SmartButton_Override_Setting__c;
		System.debug('activityEditSettingName: ' + activityEditSettingName);
		if(String.isBlank(activityEditSettingName)) {
			throw new ActivityEditException('NO_AE_SETTINGS');
		}

		List<Activity_Edit_Setting__mdt> metadataList = new List<Activity_Edit_Setting__mdt>();

		if(Test.isRunningTest()) {
			metadataList.add(testOverride);
		} else {
			metadataList = Activity_Edit_Setting__mdt.getAll().values();
		}

		for(Activity_Edit_Setting__mdt aeSetting : metadataList) {
			System.debug('aeSetting Bool: ' + aeSetting.DeveloperName.toLowerCase() == activityEditSettingName.toLowerCase().deleteWhitespace());
			if (aeSetting.DeveloperName.toLowerCase() == activityEditSettingName.toLowerCase().deleteWhitespace()) {
				System.debug('aeSetting Name: ' + aeSetting.DeveloperName);

				System.debug('aeSetting Override: ' + aeSetting.SmartButton_Group_Override__c);
				return aeSetting.SmartButton_Group_Override__c;
			}
		}

		throw new ActivityEditException('NO_OVERRIDE');
	}
}