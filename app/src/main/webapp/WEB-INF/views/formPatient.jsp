<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="health.app.dto.PatientFormDto" %>
<%@ page import="health.app.entity.Sexe" %>
<%@ include file="/WEB-INF/views/includes/esc.jspf" %>
<%
    // set by PatientController.formulaire(): same page for create (id == null) and update
    PatientFormDto f = (PatientFormDto) ((List<?>) request.getAttribute("form")).get(0);
    List<?> sexes = (List<?>) request.getAttribute("sexes");
    boolean creation = f.getId() == null;
    String ctx = request.getContextPath();
    String action = ctx + (creation ? "/patients/ajouter" : "/patients/modifier");
%>
<jsp:include page="/WEB-INF/views/includes/header.jsp">
    <jsp:param name="titre" value="Patient" />
</jsp:include>

    <h1><%= creation ? "Ajouter un patient" : "Modifier un patient" %></h1>

    <% if (request.getAttribute("error") != null) { %>
        <p style="color: red;">${error[0]}</p>
    <% } %>

    <%-- every name="..." matches a setter of PatientFormDto (roro Binder) --%>
    <form action="<%= action %>" method="POST">
        <% if (!creation) { %>
            <input type="hidden" name="id" value="<%= f.getId() %>">
        <% } %>

        <div>
            <label for="nom">Nom</label>
            <input type="text" id="nom" name="nom" value="<%= esc(f.getNom()) %>" maxlength="255" required>
        </div>

        <div>
            <label for="dateNaissance">Date de naissance</label>
            <input type="date" id="dateNaissance" name="dateNaissance"
                   value="<%= f.getDateNaissance() != null ? f.getDateNaissance() : "" %>" required>
        </div>

        <div>
            <label for="idSexe">Sexe</label>
            <select id="idSexe" name="idSexe" required>
                <option value="">-- Choisir --</option>
                <% for (Object o : sexes) {
                       Sexe s = (Sexe) o; %>
                    <option value="<%= s.getId() %>" <%= s.getId().equals(f.getIdSexe()) ? "selected" : "" %>>
                        <%= esc(s.getLibelle()) %>
                    </option>
                <% } %>
            </select>
        </div>

        <div>
            <label for="adresse">Adresse</label>
            <input type="text" id="adresse" name="adresse" value="<%= esc(f.getAdresse()) %>" maxlength="255" required>
        </div>

        <div>
            <label for="telephone">Téléphone</label>
            <input type="tel" id="telephone" name="telephone" value="<%= esc(f.getTelephone()) %>" maxlength="20">
        </div>

        <div>
            <label for="email">Email</label>
            <input type="email" id="email" name="email" value="<%= esc(f.getEmail()) %>" maxlength="150" required>
        </div>

        <div>
            <label for="motDePasse">Mot de passe<%= creation ? "" : " (laisser vide pour ne pas changer)" %></label>
            <input type="password" id="motDePasse" name="motDePasse" <%= creation ? "required" : "" %>>
        </div>

        <button type="submit"><%= creation ? "Ajouter" : "Enregistrer" %></button>
        <a href="<%= ctx %>/patients">Annuler</a>
    </form>

<jsp:include page="/WEB-INF/views/includes/footer.jsp" />
