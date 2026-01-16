public with sharing class LicenseDateUtils {
    public static String formatDateIso(Date d) {
        if (d == null) return '';
        Integer y = d.year();
        Integer m = d.month();
        Integer day = d.day();
        String sm = (m < 10) ? ('0' + String.valueOf(m)) : String.valueOf(m);
        String sd = (day < 10) ? ('0' + String.valueOf(day)) : String.valueOf(day);
        return String.valueOf(y) + '-' + sm + '-' + sd;
    }
}