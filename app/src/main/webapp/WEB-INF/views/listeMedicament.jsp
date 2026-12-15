<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="health.app.entity.Medicament" %>
<%@ include file="/WEB-INF/views/includes/esc.jspf" %>
<%
    // set by MedicamentController.listerMedicament()
    List<?> medicaments = (List<?>) request.getAttribute("medicaments");
    String ctx = request.getContextPath();
    int total = medicaments == null ? 0 : medicaments.size();
%>
<jsp:include page="/WEB-INF/views/includes/header.jsp">
    <jsp:param name="titre" value="Médicaments" />
</jsp:include>

    <div class="entete">
        <div>
            <h1>Médicaments</h1>
            <p class="sous-titre"><%= total == 0 ? "Aucun médicament enregistré" : total + (total > 1 ? " médicaments enregistrés" : " médicament enregistré") %></p>
        </div>
        <% if (total > 0) { %>
            <a class="btn btn-principal" href="<%= ctx %>/medicaments/ajouter">Ajouter un médicament</a>
        <% } %>
    </div>

    <% if (total == 0) { %>
        <div class="vide">
            <strong>Aucun médicament pour l’instant</strong>
            <p>Ajoutez des médicaments pour pouvoir les prescrire lors des consultations.</p>
            <a class="btn btn-principal" href="<%= ctx %>/medicaments/ajouter">Ajouter un médicament</a>
        </div>
    <% } else { %>
        <table class="tableau">
            <thead>
                <tr>
                    <th scope="col">Nom</th>
                    <th scope="col">Description</th>
                    <th scope="col"><span class="sr-only">Actions</span></th>
                </tr>
            </thead>
            <tbody>
            <% for (Object o : medicaments) {
                   Medicament m = (Medicament) o;
                   String desc = m.getDescription();
                   boolean aDesc = desc != null && !desc.isBlank();
                   if (aDesc && desc.length() > 90) {
                       desc = desc.substring(0, 90).trim() + "…";
                   } %>
                <tr>
                    <td class="nom" data-label="Nom">
                        <a href="<%= ctx %>/medicaments/detail?id=<%= m.getId() %>"><%= esc(m.getNom()) %></a>
                    </td>
                    <td data-label="Description"><%= aDesc ? esc(desc) : "<span class=\"age\">Non renseignée</span>" %></td>
                    <td class="col-actions">
                        <div class="actions">
                            <a class="btn-lien" href="<%= ctx %>/medicaments/modifier?id=<%= m.getId() %>">Modifier</a>
                            <form action="<%= ctx %>/medicaments/supprimer" method="POST"
                                  data-confirmer="Supprimer <%= esc(m.getNom()) %> ?">
                                <input type="hidden" name="id" value="<%= m.getId() %>">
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
