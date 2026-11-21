<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%@ page import="health.app.entity.Utilisateur" %>
<%@ page import="health.app.util.ConstanteRole" %>
<%@ include file="/WEB-INF/views/includes/esc.jspf" %>

<%
    List<?> values = (List<?>) request.getAttribute("utilisateur");
    Utilisateur u = (values != null && !values.isEmpty()) ? (Utilisateur) values.get(0) : null;
    DateTimeFormatter fmt = DateTimeFormatter.ofPattern("dd/MM/yyyy 'à' HH:mm");
    String ctx = request.getContextPath();
    boolean medecin = u != null && u.getRole() != null
            && ConstanteRole.MEDECIN.equals(u.getRole().getLibelle());
%>
<jsp:include page="/WEB-INF/views/includes/header.jsp">
    <jsp:param name="titre" value="Accueil" />
</jsp:include>

    <% if (u == null) { %>
        <div class="vide">
            <strong>Vous n’êtes pas connecté</strong>
            <p>Connectez-vous pour accéder à votre dossier.</p>
            <a class="btn btn-principal" href="<%= ctx %>/login">Se connecter</a>
        </div>
    <% } else { %>
        <div class="entete">
            <div>
                <h1>Bonjour, <%= esc(u.getNom()) %></h1>
                <p class="sous-titre">Voici les informations de votre compte.</p>
            </div>
            <% if (medecin) { %>
                <a class="btn btn-principal" href="<%= ctx %>/patients">Voir les patients</a>
            <% } %>
        </div>

        <h2>Mon compte</h2>
        <dl class="fiche">
            <div><dt>Nom</dt><dd><%= esc(u.getNom()) %></dd></div>
            <div><dt>Email</dt><dd><%= esc(u.getEmail()) %></dd></div>
            <div><dt>Rôle</dt><dd><%= esc(u.getRole().getLibelle()) %></dd></div>
        </dl>
        <p class="trace-dates">
            Compte créé le <%= u.getDateCreation() != null ? u.getDateCreation().format(fmt) : "(date inconnue)" %><% if (u.getDateModification() != null) { %>, modifié le <%= u.getDateModification().format(fmt) %><% } %>.
        </p>
    <% } %>

<jsp:include page="/WEB-INF/views/includes/footer.jsp" />
