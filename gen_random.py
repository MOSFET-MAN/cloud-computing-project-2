import random
from flask import Flask, render_template_string

app = Flask(__name__)

HTML_TEMPLATE = """
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Serverless Random Number Generator</title>
    <style>
        :root {
            --primary: #1a73e8;
            --primary-hover: #1557b0;
            --bg: #f8fafc;
            --card-bg: #ffffff;
            --text-dark: #1e293b;
            --text-muted: #64748b;
        }
        body {
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
            background-color: var(--bg);
            color: var(--text-dark);
            margin: 0;
            display: flex;
            align-items: center;
            justify-content: center;
            min-height: 100vh;
        }
        .container {
            background: var(--card-bg);
            padding: 2.5rem;
            border-radius: 16px;
            box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.05), 0 8px 10px -6px rgba(0, 0, 0, 0.05);
            max-width: 420px;
            width: 90%;
            text-align: center;
            border: 1px solid #e2e8f0;
        }
        .badge {
            background-color: #e0f2fe;
            color: #0369a1;
            padding: 0.35rem 0.75rem;
            border-radius: 9999px;
            font-size: 0.75rem;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            display: inline-block;
            margin-bottom: 1rem;
        }
        h1 {
            font-size: 1.75rem;
            font-weight: 700;
            margin: 0 0 0.5rem 0;
            color: var(--text-dark);
        }
        .subtitle {
            font-size: 0.9rem;
            color: var(--text-muted);
            margin-bottom: 2rem;
        }
        .number-box {
            font-size: 4.5rem;
            font-weight: 800;
            color: var(--primary);
            background: #f1f5f9;
            padding: 1.5rem;
            border-radius: 12px;
            margin: 1.5rem 0;
            border: 2px dashed #cbd5e1;
            transition: transform 0.2s;
        }
        .number-box:hover {
            transform: scale(1.02);
        }
        button {
            background-color: var(--primary);
            color: white;
            border: none;
            padding: 0.85rem 1.75rem;
            font-size: 1rem;
            font-weight: 600;
            border-radius: 8px;
            cursor: pointer;
            width: 100%;
            transition: background-color 0.2s, transform 0.1s;
        }
        button:hover {
            background-color: var(--primary-hover);
        }
        button:active {
            transform: scale(0.98);
        }
        .meta-info {
            margin-top: 2rem;
            padding-top: 1.25rem;
            border-top: 1px solid #f1f5f9;
            font-size: 0.75rem;
            color: var(--text-muted);
            line-height: 1.4;
        }
    </style>
</head>
<body>
    <div class="container">
        <span class="badge">AWS Fargate Serverless Demo</span>
        <h1>🎲 Random Generator</h1>
        <p class="subtitle">Cloud-deployed containerized website</p>
        
        <div class="number-box">{{ number }}</div>
        
        <form method="GET">
            <button type="submit">Generate New Number</button>
        </form>
        
        <div class="meta-info">
            Deployed on <strong>AWS ECS on Fargate</strong><br>
            EN.605.635.82 • Bryam Ayvar • Fall 2026
        </div>
    </div>
</body>
</html>
"""

@app.route('/')
def index():
    # Generates a random number between 1 and 100
    random_num = random.randint(1, 100)
    return render_template_string(HTML_TEMPLATE, number=random_num)

if __name__ == '__main__':
    # Listen on port 80 for AWS container deployment compatibility
    app.run(host='0.0.0.0', port=80)
