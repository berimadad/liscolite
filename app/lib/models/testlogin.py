from flask import Flask, request, redirect, session

app = Flask(__name__)
app.secret_key = "test"


@app.route("/login", methods=["GET", "POST"])
def login():
    if request.method == "POST":
        user = request.form.get("username")
        pwd = request.form.get("password")
        if user == "admin" and pwd == "secret123":
            session["user"] = user
            return redirect("/dashboard")
        return '<html>Invalid credentials. <a href="/login">Try again</a></html>', 200
    return """
    <html><body>
    <form method="post" action="/login">
      <input name="username" />
      <input name="password" type="password" />
      <button>Login</button>
    </form>
    </body></html>
    """


@app.route("/dashboard")
def dashboard():
    if not session.get("user"):
        return redirect("/login")
    return "<html>Welcome to the dashboard!</html>"


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
