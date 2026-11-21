<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%@ page import="health.app.entity.Utilisateur" %>
<%!
    // escapes HTML so a name like <script> is displayed, not executed
    private static String esc(Object value) {
        if (value == null) return "";
        return value.toString()
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
%>
<%
    List<?> values = (List<?>) request.getAttribute("utilisateur");
    Utilisateur u = (values != null && !values.isEmpty()) ? (Utilisateur) values.get(0) : null;
    DateTimeFormatter fmt = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Accueil - Santé</title>
</head>
<body>
    <% if (u == null) { %>
        <p>Aucun utilisateur connecté.</p>
        <a href="${pageContext.request.contextPath}/app/login">Se connecter</a>
    <% } else { %>
        <h1>Bienvenue <%= esc(u.getNom()) %></h1>

        <h2>Mes informations</h2>
        <table>
            <tr>
                <th>Nom</th>
                <td><%= esc(u.getNom()) %></td>
            </tr>
            <tr>
                <th>Email</th>
                <td><%= esc(u.getEmail()) %></td>
            </tr>
            <tr>
                <th>Rôle</th>
                <td><%= esc(u.getRole().getLibelle()) %></td>
            </tr>
            <tr>
                <th>Compte créé le</th>
                <td><%= u.getDateCreation() != null ? u.getDateCreation().format(fmt) : "" %></td>
            </tr>
            <tr>
                <th>Dernière modification</th>
                <td><%= u.getDateModification() != null ? u.getDateModification().format(fmt) : "" %></td>
            </tr>
        </table>

        <p><a href="${pageContext.request.contextPath}/app/logout">Se déconnecter</a></p>
    <% } %>
</body>
</html>
