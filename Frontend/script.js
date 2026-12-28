const API_BASE = ["localhost", "127.0.0.1"].includes(location.hostname)
    ? "http://127.0.0.1:8000"
    : "https://recipe-recommender-api-9vex.onrender.com";
const $ = id => document.getElementById(id);
const selected = new Map();
let token = sessionStorage.getItem("token");
let profile = null;
let page = 1;
let recommendationVersion = 0;
let searchVersion = 0;
let searchTimer;
let detailVersion = 0;
let saving = false;
let profileVersion = 0;

function element(tag, text, className = "") {
    const node = document.createElement(tag);
    node.textContent = text;
    node.className = className;
    return node;
}

function button(label, action, className) {
    const node = element("button", label, className);
    node.onclick = action;
    return node;
}

async function request(path, options = {}, protectedRoute = false) {
    const session = token;
    if (protectedRoute) options.headers = { Authorization: "Bearer " + session };
    const response = await fetch(API_BASE + path, options);
    const data = await response.json().catch(() => null);
    if (protectedRoute && session !== token) throw new Error("Session changed.");
    if (protectedRoute && (response.status === 401 || data?.detail === "No user found")) {
        logout();
        $("notice").textContent = "Session expired. Please log in again.";
        throw new Error($("notice").textContent);
    }
    if (!response.ok) {
        const detail = data?.detail;
        throw new Error(Array.isArray(detail) ? detail.map(d => d.msg).join(" ") :
            detail || "Request failed (" + response.status + "). Please try again.");
    }
    return data;
}

function postJSON(body) {
    return { method: "POST", headers: { "Content-Type": "application/json" },
        body: JSON.stringify(body) };
}

function search() {
    clearTimeout(searchTimer);
    const version = ++searchVersion;
    const query = $("ingredientSearch").value.trim();
    const list = $("searchResults");
    list.replaceChildren();
    if (!query) return;
    if (selected.size >= 100) {
        list.textContent = "Remove an ingredient to add another (limit 100).";
        return;
    }
    list.textContent = "Searching…";
    searchTimer = setTimeout(async () => {
        try {
            const { results } = await request("/ingredients/search?q=" + encodeURIComponent(query));
            if (version !== searchVersion) return;
            list.textContent = results.length ? "" : "No matching ingredients.";
            for (const item of results) {
                const { ingredient_id: id, canonical_name: name, matched_name: alias } = item;
                const label = alias === name ? name : name + " (" + alias + ")";
                const option = button(label, () => {
                    selected.set(id, name);
                    clearSearch();
                    renderSelection();
                }, "ingredient-option");
                option.disabled = selected.has(id);
                option.append(element("span", option.disabled ? "Added" : "+ Add"));
                list.append(option);
            }
        } catch (error) {
            if (version === searchVersion) list.textContent = error.message;
        }
    }, 250);
}

function clearSearch() {
    $("ingredientSearch").value = "";
    search();
    $("ingredientSearch").focus();
}

function renderSelection() {
    ++recommendationVersion;
    $("recipeResults").textContent = "Select ingredients and click Find Recipes.";
    $("recipeCount").textContent = "";
    $("pagination").classList.add("hidden");
    $("recommendBtn").disabled = !selected.size;
    const chips = $("selectedIngredients");
    chips.textContent = selected.size ? "" : "No ingredients selected yet.";
    for (const [id, name] of selected) {
        const chip = button(name + " ×", () => {
            selected.delete(id);
            renderSelection();
            search();
        }, "ingredient-chip");
        chip.setAttribute("aria-label", "Remove " + name);
        chips.append(chip);
    }
}

function actions(id) {
    const row = element("div", "", "actions");
    const like = button("♡ Like", () => toggleLike(id));
    like.dataset.recipe = id;
    row.append(button("Instructions", () => instructions(id), "primary"), like);
    return row;
}

function recipeCard(recipe) {
    const card = element("article", "", "recipe-card");
    card.append(
        element("h3", recipe.recipe_name),
        element("p", recipe.match_percentage + "% match", "match"),
        element("p", recipe.matched_count + " of " + recipe.total_ingredients + " available"),
        element("p", "Have: " + (recipe.matched_ingredients.join(", ") || "None")),
        element("p", recipe.can_make_now ? "Ready to cook" :
            "Missing (" + recipe.missing_count + "): " + recipe.missing_ingredients.join(", ")),
        actions(recipe.recipe_id)
    );
    return card;
}

async function recommend(target) {
    const version = ++recommendationVersion;
    $("recommendBtn").disabled = true;
    $("recipeCount").textContent = "Finding recipes…";
    $("pagination").classList.add("hidden");
    try {
        const data = await request("/recipes/recommend?page=" + target + "&page_size=10",
            postJSON({ ingredient_ids: [...selected.keys()] }));
        if (version !== recommendationVersion) return;
        page = data.page;
        $("recipeCount").textContent = data.total_recipes + " recipes found";
        $("recipeResults").replaceChildren(...data.results.map(recipeCard));
        if (!data.results.length) $("recipeResults").textContent = "Try a different ingredient combination.";
        $("pageInfo").textContent = "Page " + page + " of " + data.total_pages;
        $("prevBtn").disabled = page <= 1;
        $("nextBtn").disabled = page >= data.total_pages;
        $("pagination").classList.toggle("hidden", data.total_pages <= 1);
        updateLikes();
        document.querySelector(".recipe-section").scrollIntoView();
    } catch (error) {
        if (version !== recommendationVersion) return;
        $("recipeCount").textContent = error.message;
        $("recipeResults").replaceChildren(button("Retry", () => recommend(target)));
    } finally {
        if (version === recommendationVersion) $("recommendBtn").disabled = false;
    }
}

async function instructions(id) {
    const version = ++detailVersion;
    $("title").textContent = "Instructions";
    $("meta").textContent = "";
    $("steps").textContent = "Loading…";
    $("details").showModal();
    try {
        const recipe = await request("/recipes/instructions?recipe_id=" + id);
        if (version !== detailVersion) return;
        $("title").textContent = recipe.recipe_title;
        $("meta").textContent = recipe.cuisine + " · " + recipe.total_time + " min";
        $("steps").textContent = recipe.instructions;
    } catch (error) {
        if (version === detailVersion) $("steps").textContent = error.message;
    }
}

function updateLikes() {
    const ids = new Set(profile?.liked_recipes.map(r => r.recipe_id));
    for (const control of document.querySelectorAll("[data-recipe]")) {
        const liked = ids.has(Number(control.dataset.recipe));
        control.textContent = liked ? "♥ Unlike" : "♡ Like";
        control.setAttribute("aria-pressed", String(liked));
        control.disabled = saving;
    }
}

function renderAccount() {
    $("account").textContent = token ? "My profile" : "Log in";
    $("signup").hidden = Boolean(token);
    $("identity").textContent = profile ? profile.username + " · " + profile.email : "";
    const list = $("likes");
    list.textContent = profile ? (profile.liked_recipes.length ? "" : "No liked recipes yet.") : "";
    for (const recipe of profile?.liked_recipes || []) {
        const card = element("article", "");
        card.append(element("h4", recipe.recipe_title), element("p", recipe.cuisine),
            actions(recipe.recipe_id));
        list.append(card);
    }
    updateLikes();
}

async function refreshProfile() {
    const version = ++profileVersion;
    const session = token;
    $("profileError").textContent = "Loading profile…";
    try {
        const user = await request("/user/profile", {}, true);
        if (session !== token || version !== profileVersion) return;
        profile = user;
        $("profileError").textContent = "";
        $("notice").textContent = "";
        renderAccount();
    } catch (error) {
        if (session !== token || version !== profileVersion) return;
        $("profileError").textContent = error.message;
        $("notice").textContent = "Could not load likes. Open My profile to retry.";
    }
}

async function toggleLike(id) {
    if (!token) return showAuth(false);
    if (saving) return;
    saving = true;
    updateLikes();
    const session = token;
    try {
        if (!profile) await refreshProfile();
        if (!profile || token !== session) return;
        const liked = profile.liked_recipes.some(r => r.recipe_id === id);
        await request("/recipe/" + id + (liked ? "/dislike" : "/like"),
            { method: liked ? "DELETE" : "PUT" }, true);
        profile = null;
        renderAccount();
        await refreshProfile();
    } catch (error) {
        if (session === token) {
            $("profileError").textContent = error.message;
            $("notice").textContent = error.message;
        }
    } finally {
        saving = false;
        updateLikes();
    }
}

function logout() {
    token = profile = null;
    sessionStorage.removeItem("token");
    $("profile").close();
    $("notice").textContent = "";
    renderAccount();
}

function showAuth(signup) {
    $("nameField").hidden = $("name").disabled = !signup;
    $("password").autocomplete = signup ? "new-password" : "current-password";
    $("authTitle").textContent = $("submit").textContent = signup ? "Sign up" : "Log in";
    $("switch").textContent = signup ? "Use existing account" : "Create account";
    $("authError").textContent = "";
    $("auth").showModal();
}

$("credentials").onsubmit = async event => {
    event.preventDefault();
    const email = $("email").value.trim();
    const password = $("password").value;
    const username = $("name").value.trim();
    const signup = !$("name").disabled;
    if (signup && !username) {
        $("authError").textContent = "Enter a username.";
        return;
    }
    $("submit").disabled = $("switch").disabled = true;
    $("authError").textContent = "";
    try {
        // OAuth2 expects the email in the username form field.
        const result = signup ? await request("/user/signup", postJSON({ username, email, password })) :
            await request("/user/login", { method: "POST", body: new URLSearchParams({ username: email, password }) });
        token = result.access_token;
        sessionStorage.setItem("token", token);
        $("auth").close();
        renderAccount();
        await refreshProfile();
    } catch (error) {
        $("authError").textContent = error.message;
    } finally {
        $("submit").disabled = $("switch").disabled = false;
    }
};

for (const close of document.querySelectorAll(".close")) close.onclick = () => close.closest("dialog").close();
$("auth").onclose = () => $("credentials").reset();
$("account").onclick = () => {
    if (!token) return showAuth(false);
    $("profile").showModal();
    if (!saving) refreshProfile();
};
$("switch").onclick = () => showAuth($("name").disabled);
$("signup").onclick = () => showAuth(true);
$("logout").onclick = logout;
$("ingredientSearch").oninput = search;
$("clearSearch").onclick = clearSearch;
$("recommendBtn").onclick = () => recommend(1);
$("prevBtn").onclick = () => recommend(page - 1);
$("nextBtn").onclick = () => recommend(page + 1);
renderAccount();
if (token) refreshProfile();
