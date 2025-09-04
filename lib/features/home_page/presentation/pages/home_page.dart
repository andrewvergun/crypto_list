import 'package:crypto_list/features/home_page/data/datasources/coincap_api.dart';
import 'package:crypto_list/features/home_page/data/models/coin_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();
  List<CoinModel> _coins = [];
  bool _isLoading = false;
  bool _hasMoreData = true;
  int _currentOffset = 0;
  final int _pageSize = 15;

  @override
  void initState() {
    super.initState();
    _loadInitialCoins();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
      _loadMoreCoins();
    }
  }

  Future<void> _loadInitialCoins() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final coins = await CoincapApi().getCoins(offset: 0, limit: _pageSize);
      setState(() {
        _coins = coins;
        _currentOffset = _pageSize;
        _isLoading = false;
        _hasMoreData = coins.length == _pageSize;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMoreCoins() async {
    if (_isLoading || !_hasMoreData) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final newCoins = await CoincapApi().getCoins(offset: _currentOffset, limit: _pageSize);
      setState(() {
        _coins.addAll(newCoins);
        _currentOffset += _pageSize;
        _isLoading = false;
        _hasMoreData = newCoins.length == _pageSize;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _coins.isEmpty && _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _coins.isEmpty
              ? const Center(child: Text('No coins found'))
              : SafeArea(
                child: ListView.builder(
                    controller: _scrollController,
                    itemCount: _coins.length + (_hasMoreData ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _coins.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                
                      final coin = _coins[index];
                      final formatCurrency = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
                      final price = double.tryParse(coin.priceUsd) ?? 0.0;
                      final formattedPrice = formatCurrency.format(price);
                
                      return Container(
                        height: 84,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        child: Row(
                          children: [
                            Container(
                              height: 56,
                              width: 56,
                              decoration: BoxDecoration(
                                color: Color.fromRGBO(
                                  (index * 50) % 255,
                                  (index * 30) % 255,
                                  (index * 70) % 255,
                                  0.15,
                                ),
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                coin.id.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              formattedPrice,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ),
    );
  }
}