<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%@ page import="health.app.entity.Patient" %>
<%@ include file="/WEB-INF/views/includes/esc.jspf" %>
<%
    // set by PatientController.listerPatient()
    List<?> patients = (List<?>) request.getAttribute("patients");
    DateTimeFormatter fmt = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    String ctx = request.getContextPath();
%>
<jsp:include page="/WEB-INF/views/includes/header.jsp">
    <jsp:param name="titre" value="Patients" />
</jsp:include>

    <h1>Patients</h1>

    <p><a href="<%= ctx %>/patients/ajouter">Ajouter un patient</a></p>

    <% if (patients == null || patients.isEmpty()) { %>
        <p>Aucun patient.</p>
    <% } else { %>
        <table border="1" cellpadding="6">
            <thead>
                <tr>
                    <th>Nom</th>
                    <th>Date de naissance</th>
                    <th>Sexe</th>
                    <th>Email</th>
                    <th>Téléphone</th>
                    <th>Action</th>
                </tr>
            </thead>
            <tbody>
            <% for (Object o : patients) {
                   Patient p = (Patient) o; %>
                <tr>
                    <td><%= esc(p.getNom()) %></td>
                    <td><%= p.getDateNaissance().format(fmt) %></td>
                    <td><%= esc(p.getSexe().getLibelle()) %></td>
                    <td><%= esc(p.getEmail()) %></td>
                    <td><%= esc(p.getTelephone()) %></td>
                    <td>
                        <a href="<%= ctx %>/patients/detail?id=<%= p.getId() %>">Détails</a>
                        <a href="<%= ctx %>/patients/modifier?id=<%= p.getId() %>">Modifier</a>
                        <%-- delete = POST, with confirmation --%>
                        <form action="<%= ctx %>/patients/supprimer" method="POST" style="display:inline"
                              onsubmit="return confirm('Supprimer ce patient et son compte ?');">
                            <input type="hidden" name="id" value="<%= p.getId() %>">
                            <button type="submit">Supprimer</button>
                        </form>
                    </td>
                </tr>
            <% } %>
            </tbody>
        </table>
    <% } %>

<jsp:include page="/WEB-INF/views/includes/footer.jsp" />
