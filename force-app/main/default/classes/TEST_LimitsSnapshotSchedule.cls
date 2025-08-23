@isTest
public with sharing class TEST_LimitsSnapshotSchedule {
  @isTest
  static void testSchedule() {
    LimitsSnapshotSchedule lss = new LimitsSnapshotSchedule();
    // Just execute the schedulable class for test coverage
    lss.execute(null);
  }
}