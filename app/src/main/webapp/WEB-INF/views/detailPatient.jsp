<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.time.LocalDate" %>
<%@ page import="java.time.Period" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%@ page import="health.app.entity.Patient" %>
<%@ include file="/WEB-INF/views/includes/esc.jspf" %>
<%
    // set by PatientController.detailPatient()
    List<?> values = (List<?>) request.getAttribute("patient");
    Patient p = (Patient) values.get(0);
    DateTimeFormatter jour = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    DateTimeFormatter heure = DateTimeFormatter.ofPattern("dd/MM/yyyy 'à' HH:mm");
    int age = Period.between(p.getDateNaissance(), LocalDate.now()).getYears();
    boolean aTelephone = p.getTelephone() != null && !p.getTelephone().isBlank();
    String ctx = request.getContextPath();
    String qrcodeUrl = (String) ((List<?>) request.getAttribute("qrcodeUrl")).get(0);

%>
<jsp:include page="/WEB-INF/views/includes/header.jsp">
    <jsp:param name="titre" value="Dossier patient" />
</jsp:include>

    <a class="retour" href="<%= ctx %>/patients">‹ Tous les patients</a>

    <div class="entete">
        <div>
            <h1><%= esc(p.getNom()) %></h1>
            <p class="sous-titre"><%= esc(p.getSexe().getLibelle()) %>, <%= age %> ans</p>
        </div>
        <div class="actions">
            <a class="btn btn-principal" href="<%= ctx %>/patients/modifier?id=<%= p.getId() %>">Modifier</a>
            <form action="<%= ctx %>/patients/supprimer" method="POST"
                  data-confirmer="Supprimer <%= esc(p.getNom()) %> ? Son dossier et son compte seront effacés.">
                <input type="hidden" name="id" value="<%= p.getId() %>">
                <button type="submit" class="btn btn-danger">Supprimer</button>
            </form>
        </div>
    </div>

    <h2>Identité</h2>
    <dl class="fiche">
        <div><dt>Nom</dt><dd><%= esc(p.getNom()) %></dd></div>
        <div><dt>Date de naissance</dt><dd><%= p.getDateNaissance().format(jour) %></dd></div>
        <div><dt>Sexe</dt><dd><%= esc(p.getSexe().getLibelle()) %></dd></div>
    </dl>

    <h2>Coordonnées</h2>
    <dl class="fiche">
        <div><dt>Adresse</dt><dd><%= esc(p.getAdresse()) %></dd></div>
        <div>
            <dt>Téléphone</dt>
            <dd><% if (aTelephone) { %><a href="tel:<%= esc(p.getTelephone()) %>"><%= esc(p.getTelephone()) %></a><% } else { %>Non renseigné<% } %></dd>
        </div>
        <div><dt>Email</dt><dd><a href="mailto:<%= esc(p.getEmail()) %>"><%= esc(p.getEmail()) %></a></dd></div>
    </dl>

    <p class="trace-dates">
        Dossier créé le <%= p.getDateCreation() != null ? p.getDateCreation().format(heure) : "(date inconnue)" %><% if (p.getDateModification() != null) { %>, modifié le <%= p.getDateModification().format(heure) %><% } %>.
    </p>

    <h2>QR Code</h2>
    <p>
        <img src="<%= esc(qrcodeUrl) %>" alt="QR Code du patient" />

    </p>

<jsp:include page="/WEB-INF/views/includes/footer.jsp" />
