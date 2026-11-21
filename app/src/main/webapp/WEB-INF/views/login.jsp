<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<jsp:include page="/WEB-INF/views/includes/header.jsp">
    <jsp:param name="titre" value="Connexion" />
</jsp:include>

    <h1>Connexion</h1>

    <% if (request.getAttribute("error") != null) { %>
        <p style="color: red;">${error[0]}</p>
    <% } %>

    <form action="${pageContext.request.contextPath}/login" method="POST">
        <div>
            <label for="email">Email</label>
            <input type="email" id="email" name="email" required>
        </div>

        <div>
            <label for="password">Mot de passe</label>
            <input type="password" id="password" name="password" required>
        </div>

        <button type="submit">Se connecter</button>
    </form>

<jsp:include page="/WEB-INF/views/includes/footer.jsp" />
