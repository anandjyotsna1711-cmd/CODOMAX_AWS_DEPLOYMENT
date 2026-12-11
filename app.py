import os
from flask import Flask, jsonify, render_template

app = Flask(__name__)

@app.get("/")
def home():
    return render_template("index.html")

@app.get("/health")
def health():
    return jsonify(status="ok", service="codomax-aws-deployment"), 200

if __name__ == "__main__":
    app.run(host="127.0.0.1", port=8000, debug=False)
