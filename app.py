# app.py - Simplified for core functionality
from flask import Flask, request, render_template_string

app = Flask(__name__)

# HTML template for the feedback form and display - Minimal version
HTML_TEMPLATE = """
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Customer Feedback Portal</title>
</head>
<body>
    <h1>Customer Feedback Portal</h1>

    {% if name and feedback %}
        <p><b>Thank you, {{ name }}!</b></p>
        <p>Your feedback: <em>"{{ feedback }}"</em></p>
        <p><a href="/">Submit more feedback</a></p>
    {% else %}
        <p>Welcome to the Customer Feedback Portal! Please submit your feedback.</p>
        <form method="POST" action="/">
            <label for="name">Your Name:</label><br>
            <input type="text" id="name" name="name" required><br><br>

            <label for="feedback">Feedback Message:</label><br>
            <textarea id="feedback" name="feedback" rows="5" required></textarea><br><br>

            <input type="submit" value="Submit Feedback">
        </form>
    {% endif %}
</body>
</html>
"""

@app.route('/', methods=['GET', 'POST'])
def feedback_form():
    if request.method == 'POST':
        user_name = request.form['name']
        user_feedback = request.form['feedback']
        return render_template_string(HTML_TEMPLATE, name=user_name, feedback=user_feedback)
    return render_template_string(HTML_TEMPLATE, name=None, feedback=None)

if __name__ == '__main__':
    # Listen on all available interfaces (0.0.0.0) and port 8080
    # debug=True is fine for local testing, will be ignored in production container
    app.run(host='0.0.0.0', port=8080, debug=True)
