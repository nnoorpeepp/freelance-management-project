from flask import Flask, render_template, request, redirect, url_for
import psycopg2

app = Flask(__name__)


def get_connection():
    return psycopg2.connect(
        host="localhost",
        port="5432",  
        database="FreeLance_eduproject",   
        user="postgres",                
        password="Isen@175"         
    )

# get + post route

@app.route("/create_gig", methods=["GET", "POST"])
def create_gig():
    conn = get_connection()
    cur = conn.cursor()

    if request.method == "POST":
        title = request.form["title"]
        description = request.form["description"]
        category_id = request.form["category"]

        # Demo seller
        seller_id = 1

        cur.execute("""
            INSERT INTO Gig (gig_id, seller_id, category_id, title, description, created_at)
            VALUES (
                (SELECT COALESCE(MAX(gig_id),0)+1 FROM Gig),
                %s, %s, %s, %s, NOW()
            )
        """, (seller_id, category_id, title, description))

        conn.commit()
        conn.close()

        return redirect(url_for("gigs"))

    # GET request -> show form
    cur.execute("SELECT category_id, name FROM Category")
    categories = cur.fetchall()

    conn.close()

    return render_template("create_gig.html", categories=categories)

# offer form
@app.route("/offer_service", methods=["GET", "POST"])
def offer_service():
    conn = get_connection()
    cur = conn.cursor()

    if request.method == "POST":
        name = request.form["name"]
        email = request.form["email"]
        skills_input = request.form["skills"]  # comma-separated

        # Create new user
        cur.execute("""
            INSERT INTO Users (user_id, email, password_hash, created_at)
            VALUES (
                (SELECT COALESCE(MAX(user_id),0)+1 FROM Users),
                %s, 'demo_pass', NOW()
            )
            RETURNING user_id
        """, (email,))

        user_id = cur.fetchone()[0]

        # Insert profile
        cur.execute("""
            INSERT INTO Profile (user_id, name, bio)
            VALUES (%s, %s, 'New service provider')
        """, (user_id, name))

        # Process skills
        skills = [s.strip() for s in skills_input.split(",")]

        for skill in skills:
            # Insert skill if not exists
            cur.execute("""
                INSERT INTO Skill (skill_id, skill_name)
                VALUES (
                    (SELECT COALESCE(MAX(skill_id),0)+1 FROM Skill),
                    %s
                )
                ON CONFLICT (skill_name) DO NOTHING
            """, (skill,))

            # Get skill_id
            cur.execute("SELECT skill_id FROM Skill WHERE skill_name = %s", (skill,))
            skill_id = cur.fetchone()[0]

            # Link user to skill
            cur.execute("""
                INSERT INTO User_Skill (user_id, skill_id)
                VALUES (%s, %s)
                ON CONFLICT DO NOTHING
            """, (user_id, skill_id))

        conn.commit()
        conn.close()

        return redirect(url_for("gigs"))

    return render_template("offer_service.html")

# views page
@app.route("/views", methods=["GET", "POST"])
def views_page():
    conn = get_connection()
    cur = conn.cursor()

    selected_view = None
    data = None
    columns = None

    # List of available views 
    views = [
        "Seller_Dashboard",
        "Gig_Overview"
    ]

    if request.method == "POST":
        selected_view = request.form["view_name"]

        # Important: avoid SQL injection -> validate input
        if selected_view in views:
            cur.execute(f"SELECT * FROM {selected_view}")
            data = cur.fetchall()
            columns = [desc[0] for desc in cur.description]

    conn.close()

    return render_template(
        "views.html",
        views=views,
        data=data,
        columns=columns,
        selected_view=selected_view
    )

# Home
@app.route("/")
def home():
    return render_template("home.html")

# Browse Gigs
@app.route("/gigs")
def gigs():
    conn = get_connection()
    cur = conn.cursor()

    category = request.args.get("category")
    tag = request.args.get("tag")

    query = """
        SELECT DISTINCT g.gig_id, g.title, c.name, p.name
        FROM Gig g
        JOIN Category c ON g.category_id = c.category_id
        JOIN Users u ON g.seller_id = u.user_id
        JOIN Profile p ON u.user_id = p.user_id
        LEFT JOIN Gig_Tag gt ON g.gig_id = gt.gig_id
        LEFT JOIN Tag t ON gt.tag_id = t.tag_id
        WHERE 1=1
    """

    params = []

    if category:
        query += " AND c.name = %s"
        params.append(category)

    if tag:
        query += " AND t.name = %s"
        params.append(tag)

    cur.execute(query, params)
    gigs = cur.fetchall()

    # Fetch categories
    cur.execute("SELECT name FROM Category")
    categories = cur.fetchall()

    # Fetch tags
    cur.execute("SELECT name FROM Tag")
    tags = cur.fetchall()

    conn.close()

    return render_template("gigs.html", gigs=gigs, categories=categories, tags=tags)


# Dashboard
@app.route("/dashboard", methods=["GET", "POST"])
def dashboard():
    user_id = 1   # fixed user

    conn = get_connection()
    cur = conn.cursor()

    if request.method == "POST":
        bio = request.form["bio"]
        image_url = request.form["image_url"]

        cur.execute("""
            UPDATE Profile
            SET bio = %s,
                profile_image_url = %s
            WHERE user_id = %s
        """, (bio, image_url, user_id))

        conn.commit()

    cur.execute("""
        SELECT * FROM Seller_Dashboard
        WHERE user_id = %s
    """, (user_id,))
    data = cur.fetchone()

    cur.execute("""
        SELECT name, bio, profile_image_url
        FROM Profile
        WHERE user_id = %s
    """, (user_id,))
    profile = cur.fetchone()

    conn.close()

    return render_template("dashboard.html", data=data, profile=profile)

@app.route("/order/<int:gig_id>")
def place_order(gig_id):
    conn = get_connection()
    cur = conn.cursor()

    # Simplified: always choose first tier
    cur.execute("SELECT tier_id FROM Gig_Tier WHERE gig_id = %s LIMIT 1", (gig_id,))
    tier = cur.fetchone()

    if tier:
        tier_id = tier[0]

        cur.execute("""
            INSERT INTO Orders (order_id, buyer_id, seller_id, tier_id, status, order_date)
            VALUES (
                (SELECT COALESCE(MAX(order_id),0)+1 FROM Orders),
                1, -- demo buyer
                (SELECT seller_id FROM Gig WHERE gig_id = %s),
                %s,
                'Pending',
                NOW()
            )
        """, (gig_id, tier_id))

        conn.commit()

    conn.close()

    return "Order Placed Successfully!"

if __name__ == "__main__":
    app.run(debug=True)