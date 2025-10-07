#!/usr/bin/env dart

import 'dart:io';
import 'package:args/args.dart';
import 'package:flutter_thimar/cli/command_parser.dart';
import 'package:flutter_thimar/cli/api_generator_cli.dart';

void main(List<String> arguments) async {
  final parser = CommandParser();
  
  try {
    final results = parser.parse(arguments);
    
    if (results['help'] as bool) {
      print(parser.usage);
      exit(0);
    }
    
    final cli = ApiGeneratorCli();
    await cli.run(results);
    
  } catch (e) {
    print('Error: $e');
    print('\nUse --help for usage information.');
    exit(1);
  }
}
