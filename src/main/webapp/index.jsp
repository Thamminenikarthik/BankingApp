<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="true" %>
<%
    String ctx = request.getContextPath();
    if (session.getAttribute("customer") != null) {
        response.sendRedirect(ctx + "/accounts.jsp");
    } else {
        response.sendRedirect(ctx + "/login.jsp");
    }
%>