<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.time.LocalDate" %>
<%@ page import="java.time.Period" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%@ page import="health.app.entity.Patient" %>
<%@ include file="/WEB-INF/views/includes/esc.jspf" %>
<%
    // set by PatientController.listerPatient()
    List<?> patients = (List<?>) request.getAttribute("patients");
    DateTimeFormatter fmt = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    LocalDate aujourdhui = LocalDate.now();
    String ctx = request.getContextPath();
    int total = patients == null ? 0 : patients.size();
%>
<jsp:include page="/WEB-INF/views/includes/header.jsp">
    <jsp:param name="titre" value="Patients" />
</jsp:include>

    <div class="entete">
        <div>
            <h1>Patients</h1>
            <p class="sous-titre"><%= total == 0 ? "Aucun patient enregistré" : total + (total > 1 ? " patients enregistrés" : " patient enregistré") %></p>
        </div>
        <% if (total > 0) { %>
            <a class="btn btn-principal" href="<%= ctx %>/patients/ajouter">Ajouter un patient</a>
        <% } %>
    </div>

    <% if (total == 0) { %>
        <div class="vide">
            <strong>Aucun patient pour l’instant</strong>
            <p>Ajoutez un patient pour créer son dossier et son accès à l’application.</p>
            <a class="btn btn-principal" href="<%= ctx %>/patients/ajouter">Ajouter un patient</a>
        </div>
    <% } else { %>
        <table class="tableau">
            <thead>
                <tr>
                    <th scope="col">Nom</th>
                    <th scope="col">Date de naissance</th>
                    <th scope="col">Sexe</th>
                    <th scope="col">Email</th>
                    <th scope="col">Téléphone</th>
                    <th scope="col"><span class="sr-only">Actions</span></th>
                </tr>
            </thead>
            <tbody>
            <% for (Object o : patients) {
                   Patient p = (Patient) o;
                   int age = Period.between(p.getDateNaissance(), aujourdhui).getYears(); %>
                <tr>
                    <td class="nom" data-label="Nom">
                        <a href="<%= ctx %>/patients/detail?id=<%= p.getId() %>"><%= esc(p.getNom()) %></a>
                    </td>
                    <td data-label="Naissance">
                        <span><%= p.getDateNaissance().format(fmt) %>
                            <span class="age"><%= age %> ans</span></span>
                    </td>
                    <td data-label="Sexe"><%= esc(p.getSexe().getLibelle()) %></td>
                    <td data-label="Email"><%= esc(p.getEmail()) %></td>
                    <td data-label="Téléphone"><%= p.getTelephone() == null || p.getTelephone().isBlank() ? "<span class=\"age\">Non renseigné</span>" : esc(p.getTelephone()) %></td>
                    <td class="col-actions">
                        <div class="actions">
                            <a class="btn-lien" href="<%= ctx %>/patients/modifier?id=<%= p.getId() %>">Modifier</a>
                            <form action="<%= ctx %>/patients/supprimer" method="POST"
                                  data-confirmer="Supprimer <%= esc(p.getNom()) %> ? Son dossier et son compte seront effacés.">
                                <input type="hidden" name="id" value="<%= p.getId() %>">
                                <button type="submit" class="btn-lien danger">Supprimer</button>
                            </form>
                        </div>
                    </td>
                </tr>
            <% } %>
            </tbody>
        </table>
    <% } %>

<jsp:include page="/WEB-INF/views/includes/footer.jsp" />
