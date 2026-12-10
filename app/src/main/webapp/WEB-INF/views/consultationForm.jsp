<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="health.app.entity.Patient" %>
<%@ page import="health.app.entity.Etablissement" %>
<%@ page import="health.app.entity.Parametre" %>
<%@ page import="health.app.entity.Medicament" %>
<%@ include file="/WEB-INF/views/includes/esc.jspf" %>
<%
    // set by ConsultationController.showConsultationForm()
    List<?> patients = (List<?>) request.getAttribute("patients");
    List<?> etablissements = (List<?>) request.getAttribute("etablissements");
    List<?> parametres = (List<?>) request.getAttribute("parametres");
    List<?> medicaments = (List<?>) request.getAttribute("medicaments");
    boolean hasError = request.getAttribute("error") != null;
    String ctx = request.getContextPath();
    String action = ctx + "/consultation/form";
    String annuler = ctx + "/patients";
    String titre = "Faire une consultation";
%>
<jsp:include page="/WEB-INF/views/includes/header.jsp">
    <jsp:param name="titre" value="<%= titre %>" />
</jsp:include>

    <a class="retour" href="<%= annuler %>">‹ Tous les patients</a>

    <div class="entete">
        <div>
            <h1><%= titre %></h1>
            <p class="sous-titre">Choisissez le patient et l’établissement, saisissez les paramètres puis l’ordonnance.</p>
        </div>
    </div>

    <%-- names follow the roro Binder: idPatient, parametres[i].valeur, ordonnances[i].posologie ... --%>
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

        <fieldset>
            <legend>Consultation</legend>

            <div class="grille-2">
                <div class="champ">
                    <label for="idPatient">Patient</label>
                    <select id="idPatient" name="idPatient" required <%= hasError ? "" : "autofocus" %>>
                        <option value="">Choisir</option>
                        <% for (Object o : patients) {
                               Patient p = (Patient) o; %>
                            <option value="<%= p.getId() %>"><%= esc(p.getNom()) %></option>
                        <% } %>
                    </select>
                </div>

                <div class="champ">
                    <label for="idEtablissement">Établissement</label>
                    <select id="idEtablissement" name="idEtablissement" required>
                        <option value="">Choisir</option>
                        <% for (Object o : etablissements) {
                               Etablissement e = (Etablissement) o; %>
                            <option value="<%= e.getId() %>"><%= esc(e.getNom()) %></option>
                        <% } %>
                    </select>
                </div>
            </div>
        </fieldset>

        <fieldset>
            <legend>Paramètres</legend>

            <% if (parametres.isEmpty()) { %>
                <p class="indication">Aucun paramètre enregistré.</p>
            <% } %>
            <div class="grille-2">
                <% for (int i = 0; i < parametres.size(); i++) {
                       Parametre pa = (Parametre) parametres.get(i); %>
                    <div class="champ">
                        <label for="parametre-<%= i %>"><%= esc(pa.getNom()) %>
                            <span class="facultatif">(<%= esc(pa.getUnite()) %>)</span></label>
                        <input type="hidden" name="parametres[<%= i %>].idParametre" value="<%= pa.getId() %>">
                        <input type="number" id="parametre-<%= i %>" name="parametres[<%= i %>].valeur"
                               step="0.01" min="0" autocomplete="off">
                    </div>
                <% } %>
            </div>
        </fieldset>

        <fieldset>
            <legend>Ordonnance</legend>

            <div id="lignes-ordonnance"></div>

            <button type="button" class="btn btn-secondaire" id="ajouter-ligne">+ Ajouter un médicament</button>
        </fieldset>

        <div class="actions pied-formulaire">
            <button type="submit" class="btn btn-principal">Enregistrer la consultation</button>
            <a class="btn btn-secondaire" href="<%= annuler %>">Annuler</a>
        </div>
    </form>

    <%-- one prescription line; __i__ is replaced by a unique index when the line is added --%>
    <template id="modele-ligne">
        <div class="ligne-ordonnance">
            <div class="champ">
                <label for="medicament-__i__">Médicament</label>
                <select id="medicament-__i__" name="ordonnances[__i__].idMedicament" required>
                    <option value="">Choisir</option>
                    <% for (Object o : medicaments) {
                           Medicament m = (Medicament) o; %>
                        <option value="<%= m.getId() %>"><%= esc(m.getNom()) %></option>
                    <% } %>
                </select>
            </div>
            <div class="champ">
                <label for="posologie-__i__">Posologie</label>
                <input type="text" id="posologie-__i__" name="ordonnances[__i__].posologie" maxlength="255"
                       placeholder="1 comprimé matin et soir" required autocomplete="off">
            </div>
            <div class="champ">
                <label for="nbJours-__i__">Jours</label>
                <input type="number" id="nbJours-__i__" name="ordonnances[__i__].nbJours" min="1" step="1" required>
            </div>
            <button type="button" class="btn-lien danger retirer-ligne">Retirer</button>
        </div>
    </template>

    <script>
        (function () {
            var conteneur = document.getElementById('lignes-ordonnance');
            var modele = document.getElementById('modele-ligne').innerHTML;
            var prochain = 0; // the Binder skips missing indexes, so removed lines leave no gap issue

            document.getElementById('ajouter-ligne').addEventListener('click', function () {
                conteneur.insertAdjacentHTML('beforeend', modele.replace(/__i__/g, String(prochain++)));
                conteneur.lastElementChild.querySelector('select').focus();
            });

            conteneur.addEventListener('click', function (e) {
                if (e.target.classList.contains('retirer-ligne')) e.target.closest('.ligne-ordonnance').remove();
            });
        })();
    </script>

<jsp:include page="/WEB-INF/views/includes/footer.jsp" />
