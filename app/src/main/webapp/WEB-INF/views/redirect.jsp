<%--
    Generic redirect: roro can only forward to a view.
    Controller: mod.addValue("url", List.of("/patients")); mod.setView("redirect");
--%><%
    java.util.List<?> url = (java.util.List<?>) request.getAttribute("url");
    String cible = (url != null && !url.isEmpty()) ? url.get(0).toString() : "/home";
    response.sendRedirect(request.getContextPath() + cible);
%>
