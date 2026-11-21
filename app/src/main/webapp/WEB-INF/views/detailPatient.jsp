<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%@ page import="health.app.entity.Patient" %>
<%@ include file="/WEB-INF/views/includes/esc.jspf" %>
<%
    // set by PatientController.detailPatient()
    List<?> values = (List<?>) request.getAttribute("patient");
    Patient p = (Patient) values.get(0);
    DateTimeFormatter jour = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    DateTimeFormatter heure = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
    String ctx = request.getContextPath();
%>
<jsp:include page="/WEB-INF/views/includes/header.jsp">
    <jsp:param name="titre" value="Détails patient" />
</jsp:include>

    <h1><%= esc(p.getNom()) %></h1>

    <table>
        <tr><th>Nom</th><td><%= esc(p.getNom()) %></td></tr>
        <tr><th>Date de naissance</th><td><%= p.getDateNaissance().format(jour) %></td></tr>
        <tr><th>Sexe</th><td><%= esc(p.getSexe().getLibelle()) %></td></tr>
        <tr><th>Adresse</th><td><%= esc(p.getAdresse()) %></td></tr>
        <tr><th>Téléphone</th><td><%= esc(p.getTelephone()) %></td></tr>
        <tr><th>Email</th><td><%= esc(p.getEmail()) %></td></tr>
        <tr><th>Créé le</th><td><%= p.getDateCreation() != null ? p.getDateCreation().format(heure) : "" %></td></tr>
        <tr><th>Modifié le</th><td><%= p.getDateModification() != null ? p.getDateModification().format(heure) : "" %></td></tr>
    </table>

    <p>
        <a href="<%= ctx %>/patients/modifier?id=<%= p.getId() %>">Modifier</a>
        <a href="<%= ctx %>/patients">Retour à la liste</a>
    </p>

<jsp:include page="/WEB-INF/views/includes/footer.jsp" />
