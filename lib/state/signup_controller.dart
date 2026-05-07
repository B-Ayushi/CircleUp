import 'package:flutter/foundation.dart';

class SignupController extends ChangeNotifier {
  String name = '';
  String email = '';
  String password = '';
  int age = 21;
  String gender = 'Woman';
  List<String> activities = [];
  double budget = 1000;
  double distanceKm = 10;

  // Single signup method for unified signup screen
  void saveSignup({
    required String nextName,
    required String nextEmail,
    required String nextPassword,
    required int nextAge,
    required String nextGender,
  }) {
    name = nextName;
    email = nextEmail;
    password = nextPassword;
    age = nextAge;
    gender = nextGender;
    notifyListeners();
  }

  // Keep old methods for backward compatibility with step-based screens
  void saveStepOne({
    required String nextName,
    required String nextEmail,
    required String nextPassword,
    required int nextAge,
    required String nextGender,
  }) {
    name = nextName;
    email = nextEmail;
    password = nextPassword;
    age = nextAge;
    gender = nextGender;
    notifyListeners();
  }

  void saveStepTwo({
    required List<String> nextActivities,
    required double nextBudget,
    required double nextDistanceKm,
  }) {
    activities = nextActivities;
    budget = nextBudget;
    distanceKm = nextDistanceKm;
    notifyListeners();
  }

  void clear() {
    name = '';
    email = '';
    password = '';
    age = 21;
    gender = 'Woman';
    activities = [];
    budget = 1000;
    distanceKm = 10;
    notifyListeners();
  }
}
