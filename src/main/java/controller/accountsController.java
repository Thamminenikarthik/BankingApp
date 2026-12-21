package controller;

import java.io.IOException;
import java.util.List;

import DAO_Interfaces.AccountDAOInterface;
import DAO_Interfaces.Implementation.AccountDAO_Implementation;
import Model.Account;
import Model.Customer;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/accountsController")
public class accountsController extends HttpServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {

		HttpSession session = request.getSession(false);
		Customer cu = (session != null) ? (Customer) session.getAttribute("customer") : null;

		if (cu == null) {
			response.sendRedirect(request.getContextPath() + "/login.jsp");
			return;
		}

		AccountDAOInterface aDAO = new AccountDAO_Implementation();
		List<Account> accountList = aDAO.findByCustomerId(cu.getCustomerId());

		System.out.println("accountsController doGet -> customerId=" + cu.getCustomerId()
				+ ", count=" + (accountList != null ? accountList.size() : -1));

		request.setAttribute("accounts", accountList);
		request.getRequestDispatcher("/accounts.jsp").forward(request, response);
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		doGet(request, response);
	}
}