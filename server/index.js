const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');

const app = express();
const PORT = 3000;

// Middleware
app.use(cors());
app.use(bodyParser.json());
app.use(bodyParser.urlencoded({ extended: true }));

// In-memory storage for waste logs
const wasteLogs = [];
const userRewards = {};

// Routes

// Health check
app.get('/api/health', (req, res) => {
  res.json({ status: 'Server is running' });
});

// Upload waste logs
app.post('/api/waste-logs/sync', (req, res) => {
  try {
    const { logs } = req.body;
    
    if (!logs || !Array.isArray(logs)) {
      return res.status(400).json({ 
        success: false, 
        message: 'Invalid logs format' 
      });
    }

    // Store logs
    wasteLogs.push(...logs);
    
    console.log(`✅ Synced ${logs.length} waste logs`);
    
    res.json({
      success: true,
      message: 'Waste logs synced successfully',
      synced_count: logs.length,
      total_logs: wasteLogs.length
    });
  } catch (error) {
    console.error('Error syncing waste logs:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Error syncing logs' 
    });
  }
});

// Get all waste logs
app.get('/api/waste-logs', (req, res) => {
  try {
    res.json({
      success: true,
      logs: wasteLogs,
      count: wasteLogs.length
    });
  } catch (error) {
    console.error('Error fetching waste logs:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Error fetching logs' 
    });
  }
});

// Get waste logs by user
app.get('/api/waste-logs/user/:userId', (req, res) => {
  try {
    const { userId } = req.params;
    const userLogs = wasteLogs.filter(log => log.userId === userId);
    
    res.json({
      success: true,
      userId,
      logs: userLogs,
      count: userLogs.length
    });
  } catch (error) {
    console.error('Error fetching user waste logs:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Error fetching user logs' 
    });
  }
});

// Get waste guidance/tips
app.get('/api/guidance', (req, res) => {
  try {
    const { category } = req.query;
    
    const guidance = {
      organic: {
        category: 'Organic Waste',
        tips: [
          'Compost organic waste at home',
          'Separate wet and dry waste',
          'Use cloth bags for collection',
          'Avoid plastic bags for organic waste'
        ],
        benefits: 'Reduces methane emissions and creates natural fertilizer'
      },
      plastic: {
        category: 'Plastic Waste',
        tips: [
          'Rinse plastic containers before disposal',
          'Separate by plastic type (PET, HDPE, etc.)',
          'Flatten bottles to save space',
          'Remove caps and lids'
        ],
        benefits: 'Reduces ocean pollution and supports plastic recycling industry'
      },
      eWaste: {
        category: 'Electronic Waste',
        tips: [
          'Store electronics safely until collection',
          'Remove batteries separately',
          'Keep original packaging if possible',
          'Never throw electronics in regular trash'
        ],
        benefits: 'Recovers valuable metals and prevents toxic contamination'
      },
      paper: {
        category: 'Paper Waste',
        tips: [
          'Keep paper dry',
          'Remove plastic windows from envelopes',
          'Bundle paper securely',
          'Avoid wet or food-stained paper'
        ],
        benefits: 'Saves trees and reduces landfill waste'
      },
      metal: {
        category: 'Metal Waste',
        tips: [
          'Crush cans to save space',
          'Separate aluminum and steel',
          'Remove labels from cans',
          'Keep metal items dry'
        ],
        benefits: 'Infinitely recyclable and saves energy in production'
      },
      glass: {
        category: 'Glass Waste',
        tips: [
          'Rinse glass containers thoroughly',
          'Separate by color if required',
          'Place in separate containers safely',
          'Avoid broken glass in recycling'
        ],
        benefits: 'Can be recycled endlessly without quality loss'
      },
      hazardous: {
        category: 'Hazardous Waste',
        tips: [
          'Handle with protective equipment',
          'Store separately and safely',
          'Contact local authorities for disposal',
          'Never mix with regular waste'
        ],
        benefits: 'Prevents environmental and health hazards'
      }
    };

    const categoryGuidance = guidance[category] || guidance.organic;
    
    res.json({
      success: true,
      guidance: categoryGuidance
    });
  } catch (error) {
    console.error('Error fetching guidance:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Error fetching guidance' 
    });
  }
});

// Get reward points for user
app.get('/api/users/:userId/rewards', (req, res) => {
  try {
    const { userId } = req.params;
    
    // Calculate rewards based on logged waste
    const userLogs = wasteLogs.filter(log => log.userId === userId);
    const totalQuantity = userLogs.reduce((sum, log) => sum + log.quantity, 0);
    const rewardPoints = Math.floor(totalQuantity * 10); // 10 points per kg/unit
    
    userRewards[userId] = rewardPoints;
    
    res.json({
      success: true,
      userId,
      rewardPoints,
      totalWasteLogs: userLogs.length,
      totalQuantity,
      tier: rewardPoints > 100 ? 'Gold' : rewardPoints > 50 ? 'Silver' : 'Bronze'
    });
  } catch (error) {
    console.error('Error fetching reward points:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Error fetching rewards' 
    });
  }
});

// Update reward points (for admin use)
app.post('/api/users/:userId/rewards', (req, res) => {
  try {
    const { userId } = req.params;
    const { points } = req.body;
    
    if (!points || typeof points !== 'number') {
      return res.status(400).json({ 
        success: false, 
        message: 'Invalid points value' 
      });
    }
    
    userRewards[userId] = (userRewards[userId] || 0) + points;
    
    res.json({
      success: true,
      message: 'Reward points updated',
      userId,
      totalPoints: userRewards[userId]
    });
  } catch (error) {
    console.error('Error updating reward points:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Error updating rewards' 
    });
  }
});

// Get waste statistics
app.get('/api/statistics', (req, res) => {
  try {
    const categoryStats = {};
    
    wasteLogs.forEach(log => {
      const category = log.category || 'unknown';
      if (!categoryStats[category]) {
        categoryStats[category] = { count: 0, totalQuantity: 0 };
      }
      categoryStats[category].count += 1;
      categoryStats[category].totalQuantity += log.quantity || 0;
    });
    
    res.json({
      success: true,
      totalLogs: wasteLogs.length,
      totalUsers: new Set(wasteLogs.map(log => log.userId)).size,
      categoryStats,
      timestamp: new Date().toISOString()
    });
  } catch (error) {
    console.error('Error fetching statistics:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Error fetching statistics' 
    });
  }
});

// Error handling
app.use((err, req, res, next) => {
  console.error('Server error:', err);
  res.status(500).json({ 
    success: false, 
    message: 'Internal server error' 
  });
});

// Start server
app.listen(PORT, () => {
  console.log(`\n🚀 Smart Waste Management Server running on http://localhost:${PORT}`);
  console.log(`📝 API endpoints available at http://localhost:${PORT}/api\n`);
});
