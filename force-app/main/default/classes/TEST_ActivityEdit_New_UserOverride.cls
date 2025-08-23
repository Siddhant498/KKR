@isTest
private class TEST_ActivityEdit_New_UserOverride {
	private static String aeSettingMetaJSONString = '{"attributes":{"type":"Activity_Edit_Setting__mdt","url":"/services/data/v61.0/sobjects/Activity_Edit_Setting__mdt/m0U7c000000CeJ2"},"Label":"Default","MasterLabel":"Default","SystemModstamp":"2024-08-14T17:28:26.000+0000","Language":"en_US","QualifiedApiName":"Default","Id":"m0U7c000000CeJ2","Use_Fallback_Save_For_Interactions__c":false,"DeveloperName":"Default","SmartButton_Group_Override__c":"Activity","NamespacePrefix":null}';
	@isTest
	static void getCustomSmartButtonGroupNamePositive() {
		insert new CT_UI__ApplicationConfiguration__c(
			SetupOwnerId = UserInfo.getProfileId(),
			SmartButton_Override_Setting__c = 'Default'
		);
		Activity_Edit_Setting__mdt aeEditSetting = (Activity_Edit_Setting__mdt)JSON.deserialize(aeSettingMetaJSONString, Activity_Edit_Setting__mdt.class);
		ActivityEdit_New_UserOverride.testOverride = aeEditSetting;
		Test.startTest();
			String buttonNeeded = ActivityEdit_New_UserOverride.getCustomSmartButtonGroupName();
		Test.stopTest();
		Assert.areEqual('Activity', buttonNeeded, 'Button needed should be Activity');
	}

	@isTest
	static void getCustomSmartButtonGroupNameFailNoAppConfig() {
		Activity_Edit_Setting__mdt aeEditSetting = (Activity_Edit_Setting__mdt)JSON.deserialize(aeSettingMetaJSONString, Activity_Edit_Setting__mdt.class);
		ActivityEdit_New_UserOverride.testOverride = aeEditSetting;
		Test.startTest();
			try{
				String buttonNeeded = ActivityEdit_New_UserOverride.getCustomSmartButtonGroupName();
				Assert.fail('Method should fail with no CT_UI__ApplicationConfiguration__c OWD inserted');
			} catch (Exception e) {
				Assert.areEqual('NO_AE_SETTINGS', e.getMessage(), 'Exception should be thrown of NO_AE_SETTINGS');
			}
		Test.stopTest();
	}

	@isTest
	static void getCustomSmartButtonGroupNameFailAppConfigNoSetting() {
		insert new CT_UI__ApplicationConfiguration__c(
			SetupOwnerId = UserInfo.getProfileId(),
			SmartButton_Override_Setting__c = ''
		);

		Activity_Edit_Setting__mdt aeEditSetting = (Activity_Edit_Setting__mdt)JSON.deserialize(aeSettingMetaJSONString, Activity_Edit_Setting__mdt.class);
		ActivityEdit_New_UserOverride.testOverride = aeEditSetting;
		Test.startTest();
			try{
				String buttonNeeded = ActivityEdit_New_UserOverride.getCustomSmartButtonGroupName();
				Assert.fail('Method should fail with no SmartButton_Group_Override__c set');
			} catch (Exception e) {
				Assert.areEqual('NO_AE_SETTINGS', e.getMessage(), 'Exception should be thrown of NO_AE_SETTINGS');
			}
		Test.stopTest();
	}

	@isTest
	static void getCustomSmartButtonGroupNameFailNoMatchingAEMeta() {
		insert new CT_UI__ApplicationConfiguration__c(
			SetupOwnerId = UserInfo.getProfileId(),
			SmartButton_Override_Setting__c = 'ERROR'
		);

		Activity_Edit_Setting__mdt aeEditSetting = (Activity_Edit_Setting__mdt)JSON.deserialize(aeSettingMetaJSONString, Activity_Edit_Setting__mdt.class);
		ActivityEdit_New_UserOverride.testOverride = aeEditSetting;
		Test.startTest();
			try{
				String buttonNeeded = ActivityEdit_New_UserOverride.getCustomSmartButtonGroupName();
				Assert.fail('Method should fail with no matching Activity_Edit_Setting__mdt found');
			} catch (Exception e) {
				Assert.areEqual('NO_OVERRIDE', e.getMessage(), 'Exception should be thrown of NO_OVERRIDE');
			}
		Test.stopTest();
	}
}