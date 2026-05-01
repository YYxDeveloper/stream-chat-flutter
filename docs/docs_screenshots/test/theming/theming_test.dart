import 'package:alchemist/alchemist.dart';
import 'package:device_preview/device_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:record/record.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';
import 'package:stream_core_flutter/stream_core_flutter.dart' as core;

import '../src/fakes.dart';
import '../src/golden_theme.dart';
import '../src/mocks.dart';

// Brand and chrome colors for the red theme variant.
// Brand: deep pink/red equivalent of the default Stream blue (0xFF005FFF).
// Chrome: pink-tinted neutral equivalent of the default chrome (0xFF687385).
const _redBrand = Color(0xFFE91E63);
const _redChrome = Color(0xFFC9A8A8);

ThemeData _redTheme() {
  final streamTextTheme = core.StreamTextTheme().apply(
    color: core.StreamColorScheme.light(
      brand: core.StreamColorSwatch.fromColor(_redBrand),
      chrome: core.StreamColorSwatch.fromColor(_redChrome),
    ).systemText,
    fontFamily: 'Roboto',
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFFFFFFF),
    appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFFFFFFF)),
    extensions: [
      StreamTheme(
        brightness: Brightness.light,
        colorScheme: core.StreamColorScheme.light(
          brand: core.StreamColorSwatch.fromColor(_redBrand),
          chrome: core.StreamColorSwatch.fromColor(_redChrome),
        ),
        textTheme: streamTextTheme,
      ),
    ],
  );
}

StreamChatThemeData _redStreamChatThemeData() {
  const roboto = TextStyle(fontFamily: 'Roboto');
  final base = StreamChatThemeData.light();
  final textTheme = base.textTheme.merge(
    const StreamTextTheme.light(
      body: roboto,
      bodyBold: roboto,
      title: roboto,
      headline: roboto,
      headlineBold: roboto,
      footnote: roboto,
      footnoteBold: roboto,
      captionBold: roboto,
    ),
  );
  return StreamChatThemeData.fromColorAndTextTheme(base.colorTheme, textTheme);
}

final _currentUser = OwnUser(id: 'user-1', name: 'Mace Windu');
final _otherUser = User(id: 'user-2', name: 'Lando Calrissian');

List<Message> _buildMessages() {
  return [
    Message(
      id: 'msg-1',
      text: 'Or wholly pretty county in oppose',
      user: _otherUser,
      createdAt: DateTime(2024, 6, 1, 22, 27),
    ),
    Message(
      id: 'msg-2',
      text: 'By impossible of in difficulty discovered celebrated ye',
      user: User(id: 'user-1', name: 'Mace Windu'),
      createdAt: DateTime(2024, 6, 1, 22, 27),
    ),
    Message(
      id: 'msg-3',
      text: 'Cool!',
      user: User(id: 'user-1', name: 'Mace Windu'),
      createdAt: DateTime(2024, 6, 1, 22, 27),
    ),
    Message(
      id: 'msg-4',
      text: 'Dinner tonight?',
      user: User(id: 'user-1', name: 'Mace Windu'),
      createdAt: DateTime(2024, 6, 1, 22, 27),
    ),
  ];
}

Widget _buildThemingShowcase({required bool useRedTheme, required String inputText}) {
  final client = MockClient();
  final clientState = MockClientState();
  final channel = MockChannel(type: 'messaging', id: 'theming-${useRedTheme ? 'red' : 'default'}');
  final channelState = MockChannelState();

  final messages = _buildMessages();

  setupMockChannel(
    client: client,
    clientState: clientState,
    channel: channel,
    channelState: channelState,
    channelName: 'Feline Brown',
    messages: messages,
    members: [
      Member(userId: 'user-1', user: User(id: 'user-1', name: 'Mace Windu')),
      Member(userId: 'user-2', user: User(id: 'user-2', name: 'Lando Calrissian')),
    ],
  );

  when(() => clientState.currentUser).thenReturn(_currentUser);
  when(() => clientState.currentUserStream).thenAnswer((_) => Stream.value(_currentUser));

  final controller = StreamMessageInputController()..text = inputText;

  final screen = MaterialApp(
    theme: useRedTheme ? _redTheme() : docsScreenshotsTheme(),
    debugShowCheckedModeBanner: false,
    home: StreamChat(
      client: client,
      streamChatThemeData: useRedTheme ? _redStreamChatThemeData() : docsStreamChatThemeData(),
      connectivityStream: Stream.value([ConnectivityResult.mobile]),
      child: StreamChannel(
        showLoading: false,
        channel: channel,
        child: Scaffold(
          appBar: const StreamChannelHeader(showBackButton: false),
          body: Column(
            children: [
              const Expanded(child: StreamMessageListView()),
              StreamMessageInput(messageInputController: controller),
            ],
          ),
        ),
      ),
    ),
  );

  return DeviceFrame(
    device: Devices.ios.iPhone13,
    isFrameVisible: true,
    screen: screen,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final originalRecordPlatform = RecordPlatform.instance;
  setUp(() => RecordPlatform.instance = FakeRecordPlatform());
  tearDown(() => RecordPlatform.instance = originalRecordPlatform);

  goldenTest(
    'theming default brand and chrome',
    fileName: 'theming_default',
    constraints: const BoxConstraints.tightFor(width: 430, height: 932),
    builder: () => _buildThemingShowcase(useRedTheme: false, inputText: 'Hey in blue!'),
  );

  goldenTest(
    'theming red brand and chrome',
    fileName: 'theming_red',
    constraints: const BoxConstraints.tightFor(width: 430, height: 932),
    builder: () => _buildThemingShowcase(useRedTheme: true, inputText: 'Hey in red!'),
  );
}
