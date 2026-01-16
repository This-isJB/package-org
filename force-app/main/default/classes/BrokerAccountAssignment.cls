public with sharing class BrokerAccountAssignment implements TriggerAction.BeforeInsert{
    public void beforeInsert(List<Account> newLeads){
        List<Account> B2C = new List<Account>();
        for(Account ld : newLeads){
            if(ld.Type == 'Broker'){
                B2C.add(ld);
            }        
        }
        if(B2C.size() > 0 && B2C != null){
            pfxisvs.BrokerAgencyAssignment.roundRobinAssignment(B2C);
        }
    }
}