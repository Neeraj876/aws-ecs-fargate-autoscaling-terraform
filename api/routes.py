import os
from api import app
from flask import send_from_directory


@app.route("/ping", methods=['GET'])
def ping():
    return "OK", 200
