package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

import DAO_Interfaces.CustomerDAOInterface;
import DAO_Interfaces.Implementation.CustomerDAO_Implementation;
import Model.Customer;

@WebServlet("/registerController")
public class registerController extends HttpServlet {
	private static final long serialVersionUID = 1L;
       
    public registerController() {
        super();

    }

	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		System.out.println("registration requested");

		String name  =  request.getParameter("customer_name");
		String email = request.getParameter("customer_email");
		String mobile = request.getParameter("mobile_number");
		String customer_password = request.getParameter("customer_password");
		
		Customer cs = new Customer();
		cs.setCustomerName(name);
		cs.setCustomerEmail(email);
		cs.setMobile(mobile);
		cs.setCustomerPasswordHash(customer_password);
		System.out.println(name);
		System.out.println(email);
		System.out.println(mobile);
		System.out.println(customer_password);
		CustomerDAOInterface csDao = new CustomerDAO_Implementation();
		
		String result = csDao.createCustomer(cs);
		
		if(result.equals("success")) {
			System.out.println("registration succeeded");
			response.sendRedirect("login.jsp");
		}else {
			System.out.println("registration not succeeded");
			  request.setAttribute("errorMessage", result);
			    request.getRequestDispatcher("register.jsp")
			           .forward(request, response);
		}
	}

}
