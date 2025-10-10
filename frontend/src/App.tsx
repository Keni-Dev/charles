import React from 'react';
import { BrowserRouter as Router } from 'react-router-dom';

function App() {
  return (
    <Router>
      <div className="min-h-screen bg-gray-100">
        <header className="bg-blue-600 text-white p-4">
          <h1 className="text-2xl font-bold">
            Bulacan Airshed Monitoring System
          </h1>
        </header>
        <main className="container mx-auto p-4">
          <div className="bg-white rounded-lg shadow-md p-6">
            <h2 className="text-xl font-semibold mb-4">
              Welcome to the Dashboard
            </h2>
            <p className="text-gray-600">
              Real-time air quality monitoring for Bulacan province
            </p>
          </div>
        </main>
      </div>
    </Router>
  );
}

export default App;
