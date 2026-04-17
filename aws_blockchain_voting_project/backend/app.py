from flask import Flask, request, jsonify, send_from_directory
import hashlib
import json
import time
import os
from flask_cors import CORS

app = Flask(__name__)
# Enable CORS for all routes to allow frontend to call API from different origins (like EC2 public IP)
CORS(app)

# Serve the frontend UI
@app.route('/')
def serve_ui():
    backend_dir = os.path.dirname(os.path.abspath(__file__))
    frontend_dir = os.path.join(backend_dir, '..', 'frontend')
    return send_from_directory(frontend_dir, 'index.html')

blockchain = []

def create_block(vote, prev_hash='0'):
    """
    Creates a new block in the blockchain.
    """
    block = {
        'index': len(blockchain) + 1,
        'timestamp': time.time(),
        'vote': vote,
        'prev_hash': prev_hash,
    }
    # Create a SHA-256 hash of the block
    block_string = json.dumps(block, sort_keys=True).encode()
    block['hash'] = hashlib.sha256(block_string).hexdigest()
    
    blockchain.append(block)
    return block

@app.route('/vote', methods=['POST'])
def add_vote():
    """
    Endpoint to submit a new vote.
    """
    data = request.get_json()
    if not data or 'vote' not in data:
        return jsonify({'error': 'No vote provided'}), 400
    
    prev_hash = blockchain[-1]['hash'] if blockchain else '0'
    block = create_block(data['vote'], prev_hash)
    return jsonify(block), 201

@app.route('/chain', methods=['GET'])
def get_chain():
    """
    Endpoint to retrieve the full blockchain.
    """
    return jsonify({
        'chain': blockchain,
        'length': len(blockchain)
    }), 200

@app.route('/health', methods=['GET'])
def health_check():
    """
    Simple health check endpoint.
    """
    return jsonify({'status': 'healthy'}), 200

if __name__ == '__main__':
    # Run on all available interfaces (0.0.0.0) for EC2 deployment
    app.run(host='0.0.0.0', port=5000, debug=True)
