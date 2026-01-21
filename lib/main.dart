import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HealthKit Steps',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const StepsScreen(),
    );
  }
}

class StepsScreen extends StatefulWidget {
  const StepsScreen({Key? key}) : super(key: key);

  @override
  State<StepsScreen> createState() => _StepsScreenState();
}

class _StepsScreenState extends State<StepsScreen> {
  static const platform = MethodChannel('com.example.healthkit/steps');
  
  int _steps = 0;
  bool _isLoading = false;
  String _status = 'Ready to fetch steps';

  @override
  void initState() {
    super.initState();
    print('DEBUG: StepsScreen initState called');
    _requestHealthKitPermission();
  }

  Future<void> _requestHealthKitPermission() async {
    try {
      print('DEBUG: Requesting HealthKit permission');
      setState(() {
        _status = 'Requesting HealthKit permission...';
      });

      final result = await platform.invokeMethod<bool>('requestPermission');
      print('DEBUG: Permission result: $result');
      
      if (result == true) {
        setState(() {
          _status = 'Permission granted! Tap "Fetch Steps" to get today\'s data';
        });
      } else {
        setState(() {
          _status = 'Permission denied';
        });
      }
    } catch (e) {
      print('ERROR: Permission request failed: $e');
      setState(() {
        _status = 'Error: $e';
      });
    }
  }

  Future<void> _fetchTodaySteps() async {
    try {
      print('DEBUG: Fetching today steps');
      setState(() {
        _isLoading = true;
        _status = 'Fetching steps...';
      });

      final result = await platform.invokeMethod<int>('getTodaySteps');
      print('DEBUG: Steps result: $result');

      setState(() {
        _steps = result ?? 0;
        _status = 'Steps fetched successfully!';
        _isLoading = false;
      });
    } catch (e) {
      print('ERROR: Fetch steps failed: $e');
      setState(() {
        _status = 'Error fetching steps: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('HealthKit Steps'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.directions_walk,
              size: 80,
              color: Colors.blue,
            ),
            const SizedBox(height: 24),
            Text(
              '$_steps',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Steps Today',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _fetchTodaySteps,
              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh),
              label: Text(_isLoading ? 'Fetching...' : 'Fetch Steps'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                _status,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
