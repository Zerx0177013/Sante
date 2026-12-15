<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="health.app.entity.UtilisateurRole" %>
<%@ page import="health.app.util.ConstanteRole" %>
<%@ include file="/WEB-INF/views/includes/esc.jspf" %>

<%
    String ctx = request.getContextPath();
    Object email = session.getAttribute("user");
    boolean connecte = email != null;
    String role = (String) session.getAttribute("role");
    boolean medecin = ConstanteRole.MEDECIN.equals(role);
    // URL demandée par le navigateur (avant le forward vers la JSP), pour marquer la page courante
    Object uriForward = request.getAttribute("jakarta.servlet.forward.request_uri");
    String uri = uriForward != null ? uriForward.toString() : request.getRequestURI();
    String chemin = uri.startsWith(ctx) ? uri.substring(ctx.length()) : uri;
    boolean surPatients = chemin.startsWith("/patients");
    boolean surConsultation = chemin.startsWith("/consultation");
    boolean surMedicaments = chemin.startsWith("/medicaments");
    boolean surAccueil = chemin.startsWith("/home");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${param.titre} - Sanatio</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Atkinson+Hyperlegible+Next:wght@400;500;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%= ctx %>/assets/css/app.css">
    <script src="<%= ctx %>/assets/js/app.js" defer></script>
</head>
<body<%= connecte ? " class=\"connecte\"" : "" %>>
<% if (connecte) { %>
<header class="rail tissu">
    <a class="rail-marque" href="<%= ctx %>/home">Sanatio</a>

    <nav aria-label="Navigation principale">
        <a href="<%= ctx %>/home"<%= surAccueil ? " aria-current=\"page\"" : "" %>>Accueil</a>

        <% if (medecin) { %>
            <a href="<%= ctx %>/patients"<%= surPatients ? " aria-current=\"page\"" : "" %>>Patients</a>
            <a href="<%= ctx %>/medicaments"<%= surMedicaments ? " aria-current=\"page\"" : "" %>>Médicaments</a>
            <a href="<%= ctx %>/consultation/form"<%= surConsultation ? " aria-current=\"page\"" : "" %>> Consultation </a>
        <% } %>

        <a class="rail-sortie-mobile" href="<%= ctx %>/logout">Se déconnecter</a>
    </nav>

    <div class="rail-compte">
        <p>Connecté avec <%= esc(email) %></p>
        <a href="<%= ctx %>/logout">Se déconnecter</a>
    </div>
</header>
<% } %>
<main<%= connecte ? " class=\"contenu\"" : "" %>>
