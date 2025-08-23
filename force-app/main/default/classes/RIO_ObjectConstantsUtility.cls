public with sharing class RIO_ObjectConstantsUtility {
    
    public static final string PERMISSION_STATUS_ACTIVE = 'Active';
    
    public static final string PERMISSION_TYPE_ALLPORTAL = 'All Portal';
    public static final string PERMISSION_TYPE_ALLMAILING = 'All Mailing';
    public static final string PERMISSION_TYPE_TAXPROVIDER = 'Tax Provider';
    public static final string PERMISSION_TYPE_INTERNALSET = 'Internal Set';
    
    public static final Set<String> PERMISSION_NAMES = new Set<String>{PERMISSION_TYPE_ALLPORTAL,PERMISSION_TYPE_ALLMAILING,PERMISSION_TYPE_TAXPROVIDER}; 

}