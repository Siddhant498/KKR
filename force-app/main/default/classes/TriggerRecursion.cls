/**
 * @description       : Class to track set of features ran to prevent recursion.
 * @author            : Sachet Khanal (Cloud Theory)
 * @last modified on  : 07/16/2021
 * @last modified by  : Sachet Khanal (Cloud Theory)
 * Modifications Log
 * Ver   Date         Author                         Modification
 * 1.0   07/16/2021   Sachet Khanal (Cloud Theory)   Initial Version
 **/
public with sharing class TriggerRecursion {
    private static Set<String> features = new Set<String>();

    /**
     * @description Check if feature has already ran
     * @author Sachet Khanal (Cloud Theory) | 07/16/2021
     * @param featureName
     * @return Boolean
     **/
    public static Boolean hasTriggerRun(String featureName) {
        return features.contains(featureName);
    }

    /**
     * @description Add feature to set of features ran
     * @author Sachet Khanal (Cloud Theory) | 07/16/2021
     * @param featureName Name of feature
     **/
    public static void triggerRan(String featureName) {
        features.add(featureName);
    }
}