package JDBC;

import java.sql.Connection;
import java.sql.DriverManager;

public class JdbcConnection {
    static Connection con = null;
    public static Connection getConnection(){
        try{
            // loading drivers
            Class.forName("com.mysql.cj.jdbc.Driver");
            // linking
            con = DriverManager.getConnection("jdbc:mysql://localhost:3306/bankingapp","root","root");
        }catch(Exception e){
            System.out.println(e);
        }

        return con;
    }
}
