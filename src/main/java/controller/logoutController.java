package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
@WebServlet("/logoutController")
public class logoutController extends HttpServlet {
	private static final long serialVersionUID = 1L;
    public logoutController() {
        super();
    }

	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		HttpSession session = request.getSession(false);
		
			if(session != null) {
				session.invalidate();
				response.sendRedirect(request.getContextPath()+"/login.jsp");
				return;
			}else {
				String error = "unable to logout... try again!";
				request.setAttribute("error_msg",error);
				request.getRequestDispatcher(request.getContextPath()+"/src/main/webapp/portalHeader.jsp").forward(request,response);
				return;
	}
			
	}
}
