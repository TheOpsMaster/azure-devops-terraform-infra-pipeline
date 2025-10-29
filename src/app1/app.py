from flask import Flask
app = Flask(__name__)

@app.route('/')
def home():
    # Identifies the service and the internal port used inside the container
    return '<h1>Hello from App 1! - PORT 8081</h1>'

if __name__ == '__main__':
    # Binds to 0.0.0.0 for accessibility inside the container network
    app.run(host='0.0.0.0', port=8081)