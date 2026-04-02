# Smart Waste Management App - Backend Server

A Node.js Express backend server for the Smart Waste Management & Recycling App.

## Setup

1. Install dependencies:
```bash
npm install
```

2. Start the server:
```bash
npm start
```

For development with auto-reload:
```bash
npm run dev
```

The server will run on `http://localhost:3000`

## API Endpoints

### Health Check
- **GET** `/api/health` - Check server status

### Waste Logs
- **POST** `/api/waste-logs/sync` - Sync waste logs from mobile app
- **GET** `/api/waste-logs` - Get all waste logs
- **GET** `/api/waste-logs/user/:userId` - Get logs for specific user

### Guidance & Tips
- **GET** `/api/guidance?category=organic` - Get waste guidance for category

### Rewards
- **GET** `/api/users/:userId/rewards` - Get reward points for user
- **POST** `/api/users/:userId/rewards` - Add reward points

### Statistics
- **GET** `/api/statistics` - Get waste statistics

## Features

✅ Receives synced waste logs from Flutter app
✅ Calculates reward points based on waste quantity
✅ Provides waste disposal guidance for each category
✅ Tracks user statistics and waste categories
✅ CORS enabled for mobile app communication
✅ In-memory data storage (for demo purposes)

## Future Enhancements

- [ ] Database integration (MongoDB, PostgreSQL)
- [ ] Authentication & authorization
- [ ] User management
- [ ] Advanced analytics
- [ ] Waste collection scheduling
- [ ] Recycling center locator
