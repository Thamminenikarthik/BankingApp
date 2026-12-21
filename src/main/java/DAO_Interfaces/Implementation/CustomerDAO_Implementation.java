package DAO_Interfaces.Implementation;

import DAO_Interfaces.CustomerDAOInterface;
import JDBC.JdbcConnection;
import Model.Customer;
import java.sql.*;

public class CustomerDAO_Implementation implements CustomerDAOInterface {
	String status = "fail";
	private Customer map(ResultSet r) throws SQLException {
		Customer c = new Customer();
		c.setCustomerName(r.getString("customerName"));
		c.setCustomerEmail(r.getString("customerEmail"));
		c.setMobile(r.getString(""));
		c.setCustomerPasswordHash(r.getString("customerPasswordHash"));
		c.setTransactionPin(r.getString("transaction_pin"));
		return c;
	}

	public String createCustomer(Customer c) {
		String q = "INSERT INTO customers(customer_name,customer_email,mobile_number,customer_password) VALUES(?,?,?,?)";
		try {
			Connection con = JdbcConnection.getConnection();
			PreparedStatement ps = con.prepareStatement(q);
			ps.setString(1,c.getCustomerName());
			ps.setString(2, c.getCustomerEmail());
			ps.setString(3,c.getMobile());
			ps.setString(4,c.getCustomerPasswordHash());
			int n  = ps.executeUpdate();
		
			if(n >= 1) {
				status = "success";
			}
		}catch(Exception e) {
			System.out.println(e);
		}
		return status;
	}

	public Customer findById(int id) {
		return one("SELECT * FROM customers WHERE customer_id=?", id, null);
	}

	public Customer findByEmail(String email) {
		return one("SELECT * FROM customers WHERE customer_email=?", 0, email);
	}

	private Customer one(String q, int id, String email) {
		try (Connection x = JdbcConnection.getConnection(); PreparedStatement p = x.prepareStatement(q)) {
			if (email == null)
				p.setInt(1, id);
			else
				p.setString(1, email);
			try (ResultSet r = p.executeQuery()) {
				return r.next() ? map(r) : null;
			}
		} catch (SQLException e) {
			System.out.println("Find customer: " + e.getMessage());
			return null;
		}
	}

	public boolean customerIsExist(int id) {
		try (Connection x = JdbcConnection.getConnection();
				PreparedStatement p = x.prepareStatement("SELECT 1 FROM customers WHERE customer_id=?")) {
			p.setInt(1, id);
			try (ResultSet r = p.executeQuery()) {
				return r.next();
			}
		} catch (SQLException e) {
			System.out.println(e.getMessage());
			return false;
		}
	}

	public boolean emailExists(String email) {
		try (Connection x = JdbcConnection.getConnection();
				PreparedStatement p = x.prepareStatement("SELECT 1 FROM customers WHERE customer_email=?")) {
			p.setString(1, email);
			try (ResultSet r = p.executeQuery()) {
				return r.next();
			}
		} catch (SQLException e) {
			System.out.println(e.getMessage());
			return false;
		}
	}

	public boolean updatePasswordHash(int id, String hash) {
		return update("UPDATE customers SET customer_password=? WHERE customer_id=?", hash, id);
	}

	public boolean updateTransactionPinHash(int id, String hash) {
		return update("UPDATE customers SET transaction_pin=? WHERE customer_id=?", hash, id);
	}

	private boolean update(String q, String s, int id) {
		try (Connection x = JdbcConnection.getConnection(); PreparedStatement p = x.prepareStatement(q)) {
			p.setString(1, s);
			p.setInt(2, id);
			return p.executeUpdate() == 1;
		} catch (SQLException e) {
			System.out.println(e.getMessage());
			return false;
		}
	}

	@Override
	public Customer loginIsValid(String identifier, String password) {
		String query;
		
		if(identifier.contains("@")) {
		 query = "select * from customers where customer_email = ? and customer_password = ?";
		}
		else {
		 query = "select * from customers where customer_id = ? and customer_password = ?";
		}
		
		try {
			Connection con = JdbcConnection.getConnection();
			
			PreparedStatement ps = con.prepareStatement(query);
			
			ps.setString(1,identifier);
			ps.setString(2,password);
			
			ResultSet rs = ps.executeQuery();
			
			
				
			if(rs.next()) {
				Customer cs = new Customer();
					cs.setCustomerName(rs.getString("customer_name"));
					cs.setCustomerId(Integer.parseInt(rs.getString("customer_id")));
				
			return cs;
			}
		}catch(Exception e) {
			System.out.println(e);
		}
		
		return null;
	}
}
