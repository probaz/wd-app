import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/circuit_service.dart';
import '../../models/circuit_model.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final CircuitService _circuitService = CircuitService();

  List<LeaderboardEntry> _circuitLeaderboard = [];
  List<LeaderboardEntry> _gymLeaderboard = [];
  List<CustomerRanking> _myRankings = [];
  LeaderboardEntry? _memberOfMonth;

  bool _isLoading = true;
  String _selectedPeriod = 'month';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    await Future.wait([
      _loadCircuitLeaderboard(),
      _loadGymLeaderboard(),
      if (authProvider.user != null) _loadMyRankings(authProvider.user!.id),
      _loadMemberOfMonth(),
    ]);

    setState(() => _isLoading = false);
  }

  Future<void> _loadCircuitLeaderboard() async {
    _circuitLeaderboard = await _circuitService.getCircuitLeaderboard(
      period: _selectedPeriod,
    );
  }

  Future<void> _loadGymLeaderboard() async {
    _gymLeaderboard = await _circuitService.getGymLeaderboard(
      period: _selectedPeriod,
    );
  }

  Future<void> _loadMyRankings(String customerId) async {
    _myRankings = await _circuitService.getCustomerRanking(customerId);
  }

  Future<void> _loadMemberOfMonth() async {
    _memberOfMonth = await _circuitService.getMemberOfTheMonth();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboard'),
        actions: [
          PopupMenuButton<String>(
            initialValue: _selectedPeriod,
            onSelected: (value) {
              setState(() => _selectedPeriod = value);
              _loadData();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'day', child: Text('Today')),
              const PopupMenuItem(value: 'week', child: Text('This Week')),
              const PopupMenuItem(value: 'month', child: Text('This Month')),
              const PopupMenuItem(value: 'all_time', child: Text('All Time')),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Circuit'),
            Tab(text: 'Gym'),
            Tab(text: 'My Stats'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildCircuitTab(),
                _buildGymTab(),
                _buildMyStatsTab(),
              ],
            ),
    );
  }

  Widget _buildCircuitTab() {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: _circuitLeaderboard.isEmpty
          ? const Center(child: Text('No data available'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _circuitLeaderboard.length,
              itemBuilder: (context, index) {
                final entry = _circuitLeaderboard[index];
                return _buildLeaderboardCard(entry);
              },
            ),
    );
  }

  Widget _buildGymTab() {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: _gymLeaderboard.isEmpty
          ? const Center(child: Text('No data available'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _gymLeaderboard.length,
              itemBuilder: (context, index) {
                final entry = _gymLeaderboard[index];
                return _buildLeaderboardCard(entry);
              },
            ),
    );
  }

  Widget _buildMyStatsTab() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Member of the Month
          if (_memberOfMonth != null) ...[
            _buildMemberOfMonthCard(),
            const SizedBox(height: 24),
          ],

          // My Rankings
          const Text(
            'My Rankings',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          if (_myRankings.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text('No rankings yet. Start training to see your stats!'),
              ),
            )
          else
            ..._myRankings.map((ranking) => _buildRankingCard(ranking)),
        ],
      ),
    );
  }

  Widget _buildLeaderboardCard(LeaderboardEntry entry) {
    Color rankColor = AppColors.grey700;
    IconData? medalIcon;

    if (entry.rank == 1) {
      rankColor = const Color(0xFFFFD700); // Gold
      medalIcon = Icons.workspace_premium;
    } else if (entry.rank == 2) {
      rankColor = const Color(0xFFC0C0C0); // Silver
      medalIcon = Icons.workspace_premium;
    } else if (entry.rank == 3) {
      rankColor = const Color(0xFFCD7F32); // Bronze
      medalIcon = Icons.workspace_premium;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Stack(
          alignment: Alignment.center,
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: rankColor.withOpacity(0.2),
              backgroundImage: entry.photoUrl != null ? NetworkImage(entry.photoUrl!) : null,
              child: entry.photoUrl == null
                  ? Text(
                      entry.customerName.isNotEmpty ? entry.customerName[0].toUpperCase() : '?',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: rankColor,
                      ),
                    )
                  : null,
            ),
            if (medalIcon != null)
              Positioned(
                bottom: -2,
                right: -2,
                child: Icon(
                  medalIcon,
                  color: rankColor,
                  size: 20,
                ),
              ),
          ],
        ),
        title: Text(
          entry.customerName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          entry.metric,
          style: const TextStyle(fontSize: 12),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: rankColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: rankColor),
              ),
              child: Text(
                '#${entry.rank}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: rankColor,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${entry.score}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRankingCard(CustomerRanking ranking) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  ranking.category.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.grey600,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '#${ranking.rank}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Score: ${ranking.score}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Top ${ranking.percentile.toStringAsFixed(0)}%',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.grey600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: 1 - (ranking.percentile / 100),
              backgroundColor: AppColors.grey200,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
            const SizedBox(height: 4),
            Text(
              'Out of ${ranking.totalParticipants} participants',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.grey500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberOfMonthCard() {
    if (_memberOfMonth == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFD700).withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.star, color: Colors.white, size: 24),
              SizedBox(width: 8),
              Text(
                'MEMBER OF THE MONTH',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              SizedBox(width: 8),
              Icon(Icons.star, color: Colors.white, size: 24),
            ],
          ),
          const SizedBox(height: 16),
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.white,
            backgroundImage: _memberOfMonth!.photoUrl != null
                ? NetworkImage(_memberOfMonth!.photoUrl!)
                : null,
            child: _memberOfMonth!.photoUrl == null
                ? Text(
                    _memberOfMonth!.customerName[0].toUpperCase(),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFFD700),
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 12),
          Text(
            _memberOfMonth!.customerName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${_memberOfMonth!.score} ${_memberOfMonth!.metric}',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
