// External Imports
import 'package:bindays_client/models/collector.dart';
import 'package:flutter/material.dart';

// Internal Imports
import 'package:bindays_app/client/bindays_client.dart';
import 'package:bindays_app/data/setup_state.dart';
import 'package:bindays_app/extensions/collector_extension.dart';
import 'package:bindays_app/misc/navigators.dart';
import 'package:bindays_app/widgets/primary_button.dart';
import 'package:bindays_app/widgets/select_collector/select_collector_header.dart';
import 'package:bindays_app/widgets/select_collector/select_collector_list.dart';

class SelectCollectorPage extends StatefulWidget {
  const SelectCollectorPage({super.key});

  @override
  State<SelectCollectorPage> createState() => _SelectCollectorPageState();
}

class _SelectCollectorPageState extends State<SelectCollectorPage> {
  List<Collector>? collectors;
  Collector? selectedCollector;

  @override
  void initState() {
    super.initState();
    _getCollectors();
  }

  Future<void> _getCollectors() async {
    try {
      final fetchedCollectors = await binDaysClient.getCollectors();
      setState(() => collectors = fetchedCollectors);
    } catch (e) {
      setState(() => collectors = []);
    }
  }

  @override
  void setState(fn) {
    if (mounted) {
      super.setState(fn);
    }
  }

  void _onCollectorSelected(Collector collector) {
    setState(() => selectedCollector = collector);
  }

  void _onConfirmSelection() {
    setupState.collector = selectedCollector;

    // The confirm page explains what being in preview means.
    if (selectedCollector!.isPreview) {
      navigateToConfirmCollectorPage(context, pickedFromList: true);
    } else {
      navigateToFindingAddressesPage(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Sort collectors
    collectors?.sort((a, b) => a.name.compareTo(b.name));

    return Scaffold(
      body: SafeArea(
        minimum: const EdgeInsets.all(25),
        child: Column(
          children: [
            const SelectCollectorHeader(),
            const SizedBox(height: 25),
            Expanded(
              child: SelectCollectorList(
                collectors: collectors,
                selectedCollector: selectedCollector,
                onCollectorSelected: _onCollectorSelected,
              ),
            ),
            if (selectedCollector != null)
              Padding(
                padding: const EdgeInsets.only(top: 15),
                child: PrimaryButton(
                  text: "Confirm Selection",
                  onPressed: _onConfirmSelection,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
