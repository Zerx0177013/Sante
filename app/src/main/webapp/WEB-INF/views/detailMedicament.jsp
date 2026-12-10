<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="health.app.entity.Medicament" %>
<%@ include file="/WEB-INF/views/includes/esc.jspf" %>
<%
    // set by MedicamentController.detail()
    Medicament m = (Medicament) ((List<?>) request.getAttribute("medicament")).get(0);
    long nbPrescriptions = (Long) ((List<?>) request.getAttribute("nbPrescriptions")).get(0);
    List<?> error = (List<?>) request.getAttribute("error");
    boolean aDesc = m.getDescription() != null && !m.getDescription().isBlank();
    String ctx = request.getContextPath();
%>
<jsp:include page="/WEB-INF/views/includes/header.jsp">
    <jsp:param name="titre" value="Fiche médicament" />
</jsp:include>

    <a class="retour" href="<%= ctx %>/medicaments">‹ Tous les médicaments</a>

    <div class="entete">
        <div>
            <h1><%= esc(m.getNom()) %></h1>
            <p class="sous-titre"><%= nbPrescriptions == 0 ? "Jamais prescrit"
                    : "Prescrit sur " + nbPrescriptions + (nbPrescriptions > 1 ? " lignes d’ordonnance" : " ligne d’ordonnance") %></p>
        </div>
        <div class="actions">
            <a class="btn btn-principal" href="<%= ctx %>/medicaments/modifier?id=<%= m.getId() %>">Modifier</a>
            <form action="<%= ctx %>/medicaments/supprimer" method="POST"
                  data-confirmer="Supprimer <%= esc(m.getNom()) %> ?">
                <input type="hidden" name="id" value="<%= m.getId() %>">
                <button type="submit" class="btn btn-danger">Supprimer</button>
            </form>
        </div>
    </div>

    <% if (error != null) { %>
        <p class="alerte" role="alert">
            <svg width="18" height="18" viewBox="0 0 18 18" aria-hidden="true">
                <circle cx="9" cy="9" r="8" fill="none" stroke="currentColor" stroke-width="2"/>
                <rect x="8" y="4" width="2" height="6" fill="currentColor"/>
                <rect x="8" y="12" width="2" height="2" fill="currentColor"/>
            </svg>
            <span><%= esc(error.get(0)) %></span>
        </p>
    <% } %>

    <h2>Informations</h2>
    <dl class="fiche">
        <div><dt>Nom</dt><dd><%= esc(m.getNom()) %></dd></div>
        <div>
            <dt>Description</dt>
            <dd class="texte-long"><%= aDesc ? esc(m.getDescription()) : "Non renseignée" %></dd>
        </div>
    </dl>

<jsp:include page="/WEB-INF/views/includes/footer.jsp" />
