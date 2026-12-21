package DAO_Interfaces;
import Model.Customer;
public interface CustomerDAOInterface {
 String createCustomer(Customer customer);
 Customer findById(int customerId); 
 boolean customerIsExist(int customerId);
 Customer findByEmail(String email);
 boolean emailExists(String email); 
 boolean updatePasswordHash(int customerId, String passwordHash); 
 boolean updateTransactionPinHash(int customerId, String pinHash);
 Customer loginIsValid(String identifier,String password);
}
