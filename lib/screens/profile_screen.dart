import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../models/user_profile.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late String name;
  late int age;
  late String sex;
  late double height;
  late double weight;
  bool smoker = false;
  bool diabetes = false;

  @override
  void initState() {
    super.initState();
    final p = context.read<AppState>().profile;
    name = p.name;
    age = p.age;
    sex = p.sex;
    height = p.heightCm;
    weight = p.weightKg;
    smoker = p.smoker;
    diabetes = p.hasDiabetes;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                initialValue: name,
                decoration: const InputDecoration(labelText: 'Name'),
                onSaved: (v) => name = v ?? 'You',
              ),
              TextFormField(
                initialValue: age.toString(),
                decoration: const InputDecoration(labelText: 'Age (years)'),
                keyboardType: TextInputType.number,
                onSaved: (v) => age = int.tryParse(v ?? '30') ?? 30,
              ),
              DropdownButtonFormField(
                initialValue: sex,
                items: const [
                  DropdownMenuItem(value: 'male', child: Text('Male')),
                  DropdownMenuItem(value: 'female', child: Text('Female')),
                  DropdownMenuItem(value: 'other', child: Text('Other')),
                ],
                onChanged: (v) {
                  setState(() => sex = (v ?? 'other'));
                },
                decoration: const InputDecoration(labelText: 'Sex'),
              ),
              TextFormField(
                initialValue: height.toStringAsFixed(1),
                decoration: const InputDecoration(labelText: 'Height (cm)'),
                keyboardType: TextInputType.number,
                onSaved: (v) => height = double.tryParse(v ?? '170') ?? 170,
              ),
              TextFormField(
                initialValue: weight.toStringAsFixed(1),
                decoration: const InputDecoration(labelText: 'Weight (kg)'),
                keyboardType: TextInputType.number,
                onSaved: (v) => weight = double.tryParse(v ?? '70') ?? 70,
              ),
              SwitchListTile(
                value: smoker,
                onChanged: (v) => setState(() => smoker = v),
                title: const Text('Smoker'),
              ),
              SwitchListTile(
                value: diabetes,
                onChanged: (v) => setState(() => diabetes = v),
                title: const Text('Has diabetes'),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () {
                  _formKey.currentState?.save();
                  final updated = UserProfile(
                    name: name,
                    age: age,
                    sex: sex,
                    heightCm: height,
                    weightKg: weight,
                    smoker: smoker,
                    hasDiabetes: diabetes,
                    consentGiven: context.read<AppState>().profile.consentGiven,
                  );
                  context.read<AppState>().updateProfile(updated);
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Profile saved')));
                },
                icon: const Icon(Icons.save),
                label: const Text('Save'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
