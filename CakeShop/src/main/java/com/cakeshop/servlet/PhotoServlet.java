package com.cakeshop.servlet;

import com.cakeshop.service.TestService;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import java.util.Map;

@WebServlet(name = "PhotoServlet",urlPatterns = "/photo")
public class PhotoServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {

    }
    private TestService tService=new TestService();
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        List<Map<String,Object>> ScrollGood=tService.getUserList();
        request.setAttribute("users",ScrollGood);

        //response.sendRedirect("index.jsp");
        request.getRequestDispatcher("test.jsp").forward(request,response);


    }
}
