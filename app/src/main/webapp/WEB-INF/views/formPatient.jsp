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
    boolean hasError = request.getAttribute("error") != null;
    String ctx = request.getContextPath();
    String action = ctx + (creation ? "/patients/ajouter" : "/patients/modifier");
    String annuler = ctx + (creation ? "/patients" : "/patients/detail?id=" + f.getId());
    String titre = creation ? "Ajouter un patient" : "Modifier un patient";
%>
<jsp:include page="/WEB-INF/views/includes/header.jsp">
    <jsp:param name="titre" value="<%= titre %>" />
</jsp:include>

    <a class="retour" href="<%= annuler %>">‹ <%= creation ? "Tous les patients" : "Retour au dossier" %></a>

    <div class="entete">
        <div>
            <h1><%= creation ? "Ajouter un patient" : "Modifier " + esc(f.getNom()) %></h1>
            <p class="sous-titre"><%= creation
                    ? "Le patient pourra se connecter avec cet email et ce mot de passe."
                    : "Les changements sont visibles par le patient dès l’enregistrement." %></p>
        </div>
    </div>

    <%-- every name="..." matches a setter of PatientFormDto (roro Binder) --%>
    <form class="formulaire-patient<%= hasError ? " en-erreur" : "" %>" action="<%= action %>" method="POST">
        <% if (hasError) { %>
            <p class="alerte" role="alert">
                <svg width="18" height="18" viewBox="0 0 18 18" aria-hidden="true">
                    <circle cx="9" cy="9" r="8" fill="none" stroke="currentColor" stroke-width="2"/>
                    <rect x="8" y="4" width="2" height="6" fill="currentColor"/>
                    <rect x="8" y="12" width="2" height="2" fill="currentColor"/>
                </svg>
                <span>${error[0]}</span>
            </p>
        <% } %>

        <% if (!creation) { %>
            <input type="hidden" name="id" value="<%= f.getId() %>">
        <% } %>

        <fieldset>
            <legend>Identité</legend>

            <div class="champ">
                <label for="nom">Nom</label>
                <input type="text" id="nom" name="nom" value="<%= esc(f.getNom()) %>" maxlength="255" required
                       autocomplete="off" <%= creation && !hasError ? "autofocus" : "" %>>
            </div>

            <div class="grille-2">
                <div class="champ">
                    <label for="dateNaissance">Date de naissance</label>
                    <input type="date" id="dateNaissance" name="dateNaissance"
                           value="<%= f.getDateNaissance() != null ? f.getDateNaissance() : "" %>" required>
                </div>

                <div class="champ">
                    <label for="idSexe">Sexe</label>
                    <select id="idSexe" name="idSexe" required>
                        <option value="">Choisir</option>
                        <% for (Object o : sexes) {
                               Sexe s = (Sexe) o; %>
                            <option value="<%= s.getId() %>" <%= s.getId().equals(f.getIdSexe()) ? "selected" : "" %>><%= esc(s.getLibelle()) %></option>
                        <% } %>
                    </select>
                </div>
            </div>
        </fieldset>

        <fieldset>
            <legend>Coordonnées</legend>

            <div class="champ">
                <label for="adresse">Adresse</label>
                <input type="text" id="adresse" name="adresse" value="<%= esc(f.getAdresse()) %>" maxlength="255" required
                       autocomplete="off">
            </div>

            <div class="grille-2">
                <div class="champ">
                    <label for="telephone">Téléphone <span class="facultatif">(facultatif)</span></label>
                    <input type="tel" id="telephone" name="telephone" value="<%= esc(f.getTelephone()) %>" maxlength="20"
                           autocomplete="off">
                </div>

                <div class="champ">
                    <label for="email">Email</label>
                    <input type="email" id="email" name="email" value="<%= esc(f.getEmail()) %>" maxlength="150" required
                           autocomplete="off" spellcheck="false">
                </div>
            </div>
        </fieldset>

        <fieldset>
            <legend>Accès à l’application</legend>

            <div class="champ">
                <label for="motDePasse">Mot de passe<%= creation ? "" : " <span class=\"facultatif\">(facultatif)</span>" %></label>
                <div class="saisie">
                    <input type="password" id="motDePasse" name="motDePasse" class="avec-bouton"
                           autocomplete="new-password" aria-describedby="motDePasse-aide" <%= creation ? "required" : "" %>>
                    <button type="button" class="btn-lien afficher" aria-controls="motDePasse">Afficher</button>
                </div>
                <p class="indication" id="motDePasse-aide"><%= creation
                        ? "Communiquez-le au patient pour sa première connexion."
                        : "Laissez vide pour garder le mot de passe actuel." %></p>
            </div>
        </fieldset>

        <div class="actions pied-formulaire">
            <button type="submit" class="btn btn-principal"><%= creation ? "Ajouter le patient" : "Enregistrer les modifications" %></button>
            <a class="btn btn-secondaire" href="<%= annuler %>">Annuler</a>
        </div>
    </form>

<jsp:include page="/WEB-INF/views/includes/footer.jsp" />
