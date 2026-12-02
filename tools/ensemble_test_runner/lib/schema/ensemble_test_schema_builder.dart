import 'package:ensemble_test_runner/src/benchmark_measurement.dart';
import 'dart:convert';

import 'package:ensemble_test_runner/vocabulary/test_step_vocabulary.dart';

/// Builds JSON Schema for app-local `tests/*.test.yaml` files.
class EnsembleTestSchemaBuilder {
  static const schemaId =
      'https://cdn.ensembleui.com/schemas/ensemble_tests_schema.json';
  static const configSchemaId =
      'https://cdn.ensembleui.com/schemas/ensemble_test_config_schema.json';
  static const schemaVersion = 'https://json-schema.org/draft/2020-12/schema';

  static Map<String, dynamic> _mapOrPlaceholderDef() => {
        'oneOf': [
          {'type': 'object', 'additionalProperties': true},
          {
            'type': 'string',
            'pattern': r'^\$\{(inputs|scenario)\.[A-Za-z0-9_.-]+\}$',
          },
        ],
      };

  static Map<String, dynamic> _initialStateDef() => {
        'type': 'object',
        'additionalProperties': false,
        'properties': {
          'storage': _mapOrPlaceholderDef(),
          'secureStorage': _mapOrPlaceholderDef(),
          'keychain': _mapOrPlaceholderDef(),
          'env': _mapOrPlaceholderDef(),
        },
      };

  static Map<String, dynamic> _mockResponseDef() => {
        'type': 'object',
        'additionalProperties': false,
        'properties': {
          'statusCode': {'type': 'integer'},
          'body': true,
          'headers': {'type': 'object', 'additionalProperties': true},
          'delayMs': {'type': 'integer', 'minimum': 0},
          'responses': {
            'type': 'array',
            'minItems': 1,
            'items': {'\$ref': '#/\$defs/mockResponse'},
          },
          r'$merge': {
            'type': 'object',
            'additionalProperties': true,
            'description':
                'Path → value patches applied onto the extended/current mock '
                    'for this API (e.g. body.status[0].Active).',
          },
        },
      };

  static Map<String, dynamic> _inlineMocksDef() => {
        'type': 'object',
        'properties': {
          'actions': {
            'anyOf': [
              {'\$ref': '#/\$defs/mockResponse'},
              {
                'type': 'object',
                'additionalProperties': {
                  'type': 'object',
                  'additionalProperties': false,
                  'properties': {
                    'events': _mapOrPlaceholderDef(),
                    'responses': {
                      'type': 'array',
                      'minItems': 1,
                      'items': {
                        'type': 'object',
                        'required': ['events'],
                        'properties': {'events': _mapOrPlaceholderDef()},
                        'additionalProperties': false
                      },
                    },
                  },
                  'oneOf': [
                    {
                      'required': ['events']
                    },
                    {
                      'required': ['responses']
                    }
                  ],
                },
              },
            ],
          },
          r'$extends': {
            'description':
                'Base mock file path (or list of paths) to layer before these APIs.',
            'oneOf': [
              {'type': 'string', 'minLength': 1},
              {
                'type': 'array',
                'minItems': 1,
                'items': {'type': 'string', 'minLength': 1},
              },
            ],
          },
        },
        'additionalProperties': {'\$ref': '#/\$defs/mockResponse'},
      };

  static Map<String, dynamic> _wifiDef() => {
        'type': 'object',
        'additionalProperties': false,
        'required': ['ssid'],
        'properties': {
          'ssid': {'type': 'string', 'minLength': 1},
          'verifyFailSsid': {
            'type': 'string',
            'minLength': 1,
            'description':
                'SSID reported by getNetworkInfo when storage mode is verify_fail.',
          },
          'modeStorageKey': {
            'type': 'string',
            'minLength': 1,
            'description':
                'initialState.storage key for per-test mode (success, connect_fail, verify_fail).',
          },
        },
      };

  static Map<String, dynamic> _testDeviceDef() => {
        'type': 'object',
        'additionalProperties': false,
        'required': ['platform', 'model'],
        'properties': {
          'id': {
            'type': 'string',
            'description':
                'Stable id used in test ids when multiple devices are '
                    'configured (e.g. home[android_nl]). Defaults to '
                    'platform_locale.',
          },
          'platform': {'type': 'string'},
          'model': {'type': 'string'},
          'locale': {
            'type': 'string',
            'description':
                'Sets APP_LOCALE / forcedLocale for this device run.',
          },
          'theme': {
            'type': 'string',
            'description':
                'Ensemble theme for this device run (e.g. light/dark or '
                    'Light/Dark). Applied via EnsembleThemeManager for any '
                    'startScreen.',
          },
        },
      };

  static Map<String, dynamic> _profileDef() => {
        'type': 'object',
        'additionalProperties': false,
        'properties': {
          'mocks': _mocksPropertySchema(),
          'initialState': {'\$ref': '#/\$defs/initialState'},
        },
      };

  static Map<String, dynamic> _mocksPropertySchema() => {
        'oneOf': [
          {
            'type': 'array',
            'items': {
              'oneOf': [
                {'type': 'string', 'minLength': 1},
                {'\$ref': '#/\$defs/inlineMocks'},
              ],
            },
          },
          {'\$ref': '#/\$defs/inlineMocks'},
        ],
      };

  static Map<String, dynamic> build() {
    return RunnerBenchmark.sync('tools', 'build', () {
      final defs = <String, dynamic>{
        'elementBounds': {
          'type': 'object',
          'additionalProperties': false,
          'properties': {
            'left': {'type': 'number'},
            'top': {'type': 'number'},
            'width': {'type': 'number', 'exclusiveMinimum': 0},
            'height': {'type': 'number', 'exclusiveMinimum': 0},
          },
          'required': ['left', 'top', 'width', 'height'],
        },
        'elementLocator': {
          'type': 'object',
          'additionalProperties': false,
          'properties': {
            'id': {'type': 'string', 'minLength': 1},
            'text': {
              'oneOf': [
                {'type': 'string'},
                {
                  'type': 'array',
                  'items': {'type': 'string'},
                  'minItems': 1,
                },
              ],
            },
            'label': {'type': 'string'},
            'role': {
              'type': 'string',
              'enum': [
                'button',
                'card',
                'toast',
                'text',
                'textField',
                'checkbox',
                'switch',
                'slider',
                'dropdown',
                'icon',
                'image',
                'svg',
                'gif',
                'lottie',
                'widget',
              ],
            },
            'within': {'\$ref': '#/\$defs/elementLocator'},
            'occurrence': {'type': 'integer', 'minimum': 0},
            'bounds': {'\$ref': '#/\$defs/elementBounds'},
          },
          'anyOf': [
            {
              'required': ['id']
            },
            {
              'required': ['text']
            },
            {
              'required': ['label']
            },
            {
              'required': ['role']
            },
            {
              'required': ['bounds']
            },
            {
              'required': ['within']
            },
          ],
        },
        'initialState': _initialStateDef(),
        'scenario': {
          'type': 'object',
          'additionalProperties': false,
          'properties': {
            'id': {'type': 'string', 'minLength': 1},
            'description': {'type': 'string'},
            'vars': {'type': 'object', 'additionalProperties': true},
          },
          'required': ['id'],
        },
        'mockResponse': _mockResponseDef(),
        'inlineMocks': _inlineMocksDef(),
        'testCase': {
          'type': 'object',
          'additionalProperties': false,
          'properties': {
            'id': {
              'type': 'string',
              'minLength': 1,
              'description': 'Unique test identifier',
            },
            'type': {'type': 'string'},
            'feature': {
              'type': 'string',
              'minLength': 1,
              'description': 'Feature or flow name, e.g. login or wifi',
            },
            'tags': {
              'type': 'array',
              'items': {'type': 'string'},
              'description': 'Free-form labels for filtering and organization',
            },
            'description': {'type': 'string'},
            'owner': {'type': 'string'},
            'priority': {
              'type': 'string',
              'enum': [
                'p0',
                'p1',
                'p2',
                'p3',
                'critical',
                'high',
                'medium',
                'low'
              ],
            },
            'parallel': {
              'type': 'boolean',
              'description':
                  'Set false for tests that mutate shared external state and must not run in a parallel worker shard.',
            },
            'retry': {
              'type': 'integer',
              'minimum': 0,
              'description':
                  'Number of additional attempts after the first failure.',
            },
            'action': {
              'type': 'object',
              'additionalProperties': false,
              'required': ['name'],
              'properties': {
                'name': {'type': 'string', 'minLength': 1},
                'inputs': _mapOrPlaceholderDef(),
                'expectError': {'type': 'string', 'minLength': 1},
              },
            },
            'startScreen': {
              'type': 'string',
              'minLength': 1,
              'description': 'Ensemble screen name or id to load first',
            },
            'startScreenInputs': {
              'type': 'object',
              'additionalProperties': true,
              'description': 'Inputs passed to startScreen',
            },
            'session': {
              'type': 'string',
              'minLength': 1,
              'description':
                  'ID of a successful test whose captured app state is restored before startScreen',
            },
            'profiles': {
              'oneOf': [
                {'type': 'string', 'minLength': 1},
                {
                  'type': 'array',
                  'minItems': 1,
                  'items': {'type': 'string', 'minLength': 1},
                },
              ],
              'description':
                  'Profile selector(s) from tests/config.yaml profiles. Each '
                      'selector can be a concrete profile or a group.',
            },
            'initialState': {'\$ref': '#/\$defs/initialState'},
            'setup': {
              'type': 'array',
              'minItems': 1,
              'items': {'\$ref': '#/\$defs/setupStep'},
              'description':
                  'Headless httpRequest actions executed before startScreen mounts',
            },
            'mocks': _mocksPropertySchema(),
            'scenarios': {
              'type': 'array',
              'items': {'\$ref': '#/\$defs/scenario'},
              'minItems': 1,
            },
            'steps': {
              'type': 'array',
              'minItems': 1,
              'items': {'\$ref': '#/\$defs/step'},
            },
          },
          'required': ['id', 'steps'],
        },
      };

      // Register per-step arg defs and step wrappers.
      final stepOneOf = <Map<String, dynamic>>[];
      final registeredArgDefs = <String>{};
      final mocksSchema = Map<String, dynamic>.from(
          (defs['testCase'] as Map)['properties']['mocks']);

      for (final stepKey in TestStepVocabulary.stepKeys) {
        final entry = TestStepRegistry.entries[stepKey]!;
        final description = entry.description;
        final argsSchema = stepKey == 'mocks'
            ? mocksSchema
            : TestStepVocabulary.argJsonSchemaForKey(stepKey);
        final argsDefName = 'args_$stepKey';

        final exampleArgs = Map<String, dynamic>.from(entry.example);
        final exampleStep = {stepKey: exampleArgs};

        if (registeredArgDefs.add(argsDefName)) {
          defs[argsDefName] = {
            ...argsSchema,
            'title': stepKey,
            'description': description,
            'examples': [exampleArgs],
          };
        }

        stepOneOf.add({
          'type': 'object',
          'title': stepKey,
          'description': description,
          'examples': [exampleStep],
          'additionalProperties': false,
          'minProperties': 1,
          'maxProperties': 1,
          'properties': {
            stepKey: {
              '\$ref': '#/\$defs/$argsDefName',
              'description': description,
              'examples': [exampleArgs],
            },
          },
          'required': [stepKey],
        });
      }

      defs['step'] = {'oneOf': stepOneOf};
      defs['setupStep'] = {
        'oneOf': stepOneOf
            .where((step) =>
                step['title'] == 'httpRequest' ||
                step['title'] == 'group' ||
                step['title'] == 'optional')
            .toList(),
      };

      final testCase = defs.remove('testCase') as Map<String, dynamic>;

      return {
        '\$schema': schemaVersion,
        '\$id': schemaId,
        'title': 'Ensemble declarative test file',
        'description':
            'Schema for app-local tests/*.test.yaml — one test per file; '
                'see tools/ensemble_test_runner/STEP_VOCABULARY.md',
        ...testCase,
        '\$defs': defs,
      };
    });
  }

  static String buildJson({bool pretty = true}) {
    final encoder =
        pretty ? const JsonEncoder.withIndent('  ') : const JsonEncoder();
    return encoder.convert(build());
  }

  static Map<String, dynamic> buildConfig() {
    return RunnerBenchmark.sync('tools', 'buildConfig', () {
      return {
        '\$schema': schemaVersion,
        '\$id': configSchemaId,
        'title': 'Ensemble declarative test config',
        'description': 'Suite-wide config for app-local tests/config.yaml',
        'type': 'object',
        'additionalProperties': false,
        'properties': {
          'mode': {
            'type': 'string',
            'enum': ['widget', 'integration'],
            'default': 'widget',
            'description': 'Suite execution environment.',
          },
          'services': {
            'type': 'array',
            'items': {
              'type': 'object',
              'additionalProperties': false,
              'required': ['name', 'command'],
              'properties': {
                'name': {'type': 'string'},
                'command': {'type': 'string'},
                'url': {'type': 'string', 'format': 'uri'},
                'arguments': {
                  'type': 'array',
                  'items': {'type': 'string'},
                },
                'workingDirectory': {'type': 'string'},
                'environment': {
                  'type': 'object',
                  'additionalProperties': {'type': 'string'},
                },
                'readyUrl': {'type': 'string'},
                'readyTimeoutMs': {'type': 'integer', 'minimum': 1},
              },
            },
          },
          'mocks': {
            ..._mocksPropertySchema(),
            'description':
                'Suite-wide API mocks applied before each test file mocks',
          },
          'initialState': {
            '\$ref': '#/\$defs/initialState',
            'description':
                'Suite-wide storage/secureStorage/keychain/env applied before each test '
                    'initialState. Test values override suite values per key.',
          },
          'profiles': {
            'type': 'object',
            'additionalProperties': false,
            'description':
                'Suite profile configuration. default selects a concrete '
                    'profile or group for tests without a profiles selector.',
            'properties': {
              'default': {'type': 'string', 'minLength': 1},
              'groups': {
                'type': 'object',
                'additionalProperties': {
                  'type': 'array',
                  'minItems': 1,
                  'items': {'type': 'string', 'minLength': 1},
                },
              },
              'definitions': {
                'type': 'object',
                'additionalProperties': {'\$ref': '#/\$defs/profile'},
              },
            },
          },
          'devices': {
            'type': 'array',
            'description':
                'Suite device matrix. Widget mode expands each test once per '
                    'entry with that platform/model viewport, optional locale '
                    '(APP_LOCALE), and optional theme. Integration mode ignores '
                    'viewport/model (real display) and keeps entries whose '
                    'platform matches the connected emulator/simulator so locale '
                    'and theme still apply; other platforms are skipped. '
                    'Each device run writes its own screenshot frames (HTML gallery).',
            'items': {'\$ref': '#/\$defs/testDevice'},
          },
          'screenshots': {
            'type': 'object',
            'additionalProperties': false,
            'properties': {
              'enabled': {'type': 'boolean'},
              'includeSteps': {
                'type': 'array',
                'items': {'type': 'string'},
              },
              'excludeSteps': {
                'type': 'array',
                'items': {'type': 'string'},
              },
            },
          },
          'performance': {
            'type': 'object',
            'additionalProperties': false,
            'properties': {
              'enabled': {'type': 'boolean'},
            },
          },
          'timers': {
            'type': 'object',
            'additionalProperties': false,
            'properties': {
              'enabled': {'type': 'boolean'},
              'maxStartAfterSeconds': {'type': 'integer', 'minimum': 0},
              'maxRepeatIntervalSeconds': {'type': 'integer', 'minimum': 0},
              'maxNumberOfTimes': {
                'type': 'integer',
                'minimum': 0,
                'description':
                    'Cap on YAML timer maxNumberOfTimes. Must outlive mid-test mock waits that rely on later polls.',
              },
              'maxNumberOfTimesByScreen': {
                'type': 'object',
                'description':
                    'Optional maxNumberOfTimes caps keyed by screen YAML filename without .yaml.',
                'additionalProperties': {
                  'type': 'integer',
                  'minimum': 0,
                },
              },
            },
          },
          'logApiCalls': {
            'type': 'object',
            'additionalProperties': false,
            'description':
                'When enabled, write a per-test API call log attached to each result.',
            'properties': {
              'enabled': {'type': 'boolean'},
            },
          },
          'logStorage': {
            'type': 'object',
            'additionalProperties': false,
            'description':
                'When enabled, write a per-test storage snapshot attached to each result.',
            'properties': {
              'enabled': {'type': 'boolean'},
              'key': {'type': 'string'},
            },
          },
          'wifi': {
            '\$ref': '#/\$defs/wifi',
            'description':
                'Wi-Fi test double settings for connectToWifi / getNetworkInfo under flutter test.',
          },
        },
        '\$defs': {
          'initialState': _initialStateDef(),
          'profile': _profileDef(),
          'testDevice': _testDeviceDef(),
          'wifi': _wifiDef(),
          'mockResponse': _mockResponseDef(),
          'inlineMocks': _inlineMocksDef(),
        },
      };
    });
  }

  static String buildConfigJson({bool pretty = true}) {
    final encoder =
        pretty ? const JsonEncoder.withIndent('  ') : const JsonEncoder();
    return encoder.convert(buildConfig());
  }
}
