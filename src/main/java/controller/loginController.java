package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

import DAO_Interfaces.CustomerDAOInterface;
import DAO_Interfaces.Implementation.CustomerDAO_Implementation;
import Model.Customer;

@WebServlet("/loginController")
public class loginController extends HttpServlet {
	private static final long serialVersionUID = 1L;

	public loginController() {
		super();
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		System.out.println("login requested");

		String identifier = request.getParameter("identifier");
		String password = request.getParameter("password");

		if (identifier == null || identifier.trim().isEmpty() || password == null) {
			HttpSession session = request.getSession(true);
			session.setAttribute("error", "Invalid login credentials!");
			response.sendRedirect(request.getContextPath() + "/login.jsp");
			return;
		}

		identifier = identifier.trim();

		Customer cs = new Customer();
		if (identifier.contains("@")) {
			cs.setCustomerEmail(identifier);
		} else {
			try {
				cs.setCustomerId(Integer.parseInt(identifier));
			} catch (NumberFormatException e) {
				HttpSession session = request.getSession(true);
				session.setAttribute("error", "Invalid login credentials!");
				response.sendRedirect(request.getContextPath() + "/login.jsp");
				return;
			}
		}
		cs.setCustomerPasswordHash(password);

		CustomerDAOInterface cDao = new CustomerDAO_Implementation();
		Customer resultCs = cDao.loginIsValid(identifier, password);

		if (resultCs != null) {
			System.out.println("exist");
			System.out.println("Retrieved Customer: " + resultCs);
			System.out.println("Retrieved Name: " + resultCs.getCustomerName());

			HttpSession session = request.getSession(true);
			session.setAttribute("customer", resultCs);
			session.setAttribute("customerName", resultCs.getCustomerName());

			response.sendRedirect(request.getContextPath() + "/accountsController");
			return;
		} else {
			HttpSession session = request.getSession(true);
			session.setAttribute("error", "Invalid login credentials!");
			response.sendRedirect(request.getContextPath() + "/login.jsp");
			return;
		}
	}
}