<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="health.app.entity.UtilisateurRole" %>

<%
    String ctx = request.getContextPath();
    boolean connecte = session.getAttribute("user") != null;
    UtilisateurRole role = (UtilisateurRole) session.getAttribute("role");
    boolean medecin = role != null && "Médecin".equals(role.getLibelle());
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${param.titre} - Santé</title>
</head>
<body>
<% if (connecte) { %>
<header>
    <nav>
        <%-- links for every logged-in user --%>
        <a href="<%= ctx %>/home">Accueil</a>

        <% if (medecin) { %>
            <%-- links for Médecin only, e.g.:
            <a href="<%= ctx %>/patients">Patients</a>
            --%>
        <% } %>

        <a href="<%= ctx %>/logout">Se déconnecter</a>
    </nav>
</header>
<% } %>
<main>
