<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.time.LocalDate" %>
<%@ page import="java.time.Period" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%@ page import="health.app.entity.Utilisateur" %>
<%@ page import="health.app.entity.Patient" %>
<%@ page import="health.app.util.ConstanteRole" %>
<%@ include file="/WEB-INF/views/includes/esc.jspf" %>

<%
    List<?> values = (List<?>) request.getAttribute("utilisateur");
    Utilisateur u = (values != null && !values.isEmpty()) ? (Utilisateur) values.get(0) : null;
    // null for a médecin, set for a patient account
    Patient patient = (u != null) ? u.getPatient() : null;
    DateTimeFormatter jour = DateTimeFormatter.ofPattern("dd/MM/yyyy");               // LocalDate
    DateTimeFormatter heure = DateTimeFormatter.ofPattern("dd/MM/yyyy 'à' HH:mm");    // LocalDateTime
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

        <% if (patient != null) {
               int age = Period.between(patient.getDateNaissance(), LocalDate.now()).getYears();
               boolean aTelephone = patient.getTelephone() != null && !patient.getTelephone().isBlank(); %>
            <h2>Identité</h2>
            <dl class="fiche">
                <div><dt>Nom</dt><dd><%= esc(patient.getNom()) %></dd></div>
                <div><dt>Date de naissance</dt><dd><%= patient.getDateNaissance().format(jour) %> (<%= age %> ans)</dd></div>
                <div><dt>Sexe</dt><dd><%= esc(patient.getSexe().getLibelle()) %></dd></div>
            </dl>

            <h2>Coordonnées</h2>
            <dl class="fiche">
                <div><dt>Adresse</dt><dd><%= esc(patient.getAdresse()) %></dd></div>
                <div><dt>Téléphone</dt><dd><%= aTelephone ? esc(patient.getTelephone()) : "Non renseigné" %></dd></div>
                <div><dt>Email</dt><dd><%= esc(patient.getEmail()) %></dd></div>
            </dl>

            <p class="trace-dates">
                Dossier créé le <%= patient.getDateCreation() != null ? patient.getDateCreation().format(heure) : "(date inconnue)" %><% if (patient.getDateModification() != null) { %>, modifié le <%= patient.getDateModification().format(heure) %><% } %>.
            </p>
        <% } %>

        <p class="trace-dates">
            Compte créé le <%= u.getDateCreation() != null ? u.getDateCreation().format(heure) : "(date inconnue)" %><% if (u.getDateModification() != null) { %>, modifié le <%= u.getDateModification().format(heure) %><% } %>.
        </p>
    <% } %>

<jsp:include page="/WEB-INF/views/includes/footer.jsp" />
