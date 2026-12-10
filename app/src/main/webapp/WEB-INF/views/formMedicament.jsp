<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="health.app.dto.MedicamentFormDto" %>
<%@ include file="/WEB-INF/views/includes/esc.jspf" %>
<%
    // set by MedicamentController.formulaire(): same page for create (id == null) and update
    MedicamentFormDto f = (MedicamentFormDto) ((List<?>) request.getAttribute("form")).get(0);
    List<?> error = (List<?>) request.getAttribute("error");
    boolean creation = f.getId() == null;
    boolean hasError = error != null;
    String ctx = request.getContextPath();
    String action = ctx + (creation ? "/medicaments/ajouter" : "/medicaments/modifier");
    String annuler = ctx + (creation ? "/medicaments" : "/medicaments/detail?id=" + f.getId());
    String titre = creation ? "Ajouter un médicament" : "Modifier un médicament";
%>
<jsp:include page="/WEB-INF/views/includes/header.jsp">
    <jsp:param name="titre" value="<%= titre %>" />
</jsp:include>

    <a class="retour" href="<%= annuler %>">‹ <%= creation ? "Tous les médicaments" : "Retour à la fiche" %></a>

    <div class="entete">
        <div>
            <h1><%= creation ? "Ajouter un médicament" : "Modifier " + esc(f.getNom()) %></h1>
            <p class="sous-titre"><%= creation
                    ? "Il sera proposé dans les lignes d’ordonnance des consultations."
                    : "Les ordonnances existantes afficheront le nouveau nom." %></p>
        </div>
    </div>

    <%-- every name="..." matches a setter of MedicamentFormDto (roro Binder) --%>
    <form class="formulaire-patient<%= hasError ? " en-erreur" : "" %>" action="<%= action %>" method="POST">
        <% if (hasError) { %>
            <p class="alerte" role="alert">
                <svg width="18" height="18" viewBox="0 0 18 18" aria-hidden="true">
                    <circle cx="9" cy="9" r="8" fill="none" stroke="currentColor" stroke-width="2"/>
                    <rect x="8" y="4" width="2" height="6" fill="currentColor"/>
                    <rect x="8" y="12" width="2" height="2" fill="currentColor"/>
                </svg>
                <span><%= esc(error.get(0)) %></span>
            </p>
        <% } %>

        <% if (!creation) { %>
            <input type="hidden" name="id" value="<%= f.getId() %>">
        <% } %>

        <fieldset>
            <legend>Médicament</legend>

            <div class="champ">
                <label for="nom">Nom</label>
                <input type="text" id="nom" name="nom" value="<%= esc(f.getNom()) %>" maxlength="255" required
                       autocomplete="off" <%= creation && !hasError ? "autofocus" : "" %>>
            </div>

            <div class="champ">
                <label for="description">Description <span class="facultatif">(facultatif)</span></label>
                <textarea id="description" name="description" rows="5"
                          aria-describedby="description-aide"><%= esc(f.getDescription()) %></textarea>
                <p class="indication" id="description-aide">Dosage, forme, indications ou précautions d’usage.</p>
            </div>
        </fieldset>

        <div class="actions pied-formulaire">
            <button type="submit" class="btn btn-principal"><%= creation ? "Ajouter le médicament" : "Enregistrer les modifications" %></button>
            <a class="btn btn-secondaire" href="<%= annuler %>">Annuler</a>
        </div>
    </form>

<jsp:include page="/WEB-INF/views/includes/footer.jsp" />
