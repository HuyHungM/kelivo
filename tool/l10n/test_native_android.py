import importlib.util
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

spec = importlib.util.spec_from_file_location('translate', Path(__file__).with_name('translate.py'))
translate = importlib.util.module_from_spec(spec)
spec.loader.exec_module(translate)

PHONE_CONTROL_EN = '''<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="phone_control_service_label">Kelivo phone control</string>
    <string name="phone_control_service_description">Screen content is sent to the selected model provider.</string>
</resources>
'''
PHONE_CONTROL_ZH = '''<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="phone_control_service_label">Kelivo 手机控制</string>
    <string name="phone_control_service_description">屏幕内容会发送给所选模型提供方。</string>
</resources>
'''


class NativeAndroidOnlyTest(unittest.TestCase):
    def make_root(self):
        root = Path(tempfile.mkdtemp())
        res = root / 'android/app/src/main/res'
        for folder, text in (('values', PHONE_CONTROL_EN), ('values-zh-rCN', PHONE_CONTROL_ZH)):
            (res / folder).mkdir(parents=True)
            (res / folder / 'phone_control.xml').write_text(text, encoding='utf-8')
        return root

    def test_native_messages_returns_only_android_keys(self):
        items = translate.native_messages()
        self.assertTrue(items)
        self.assertTrue(all(item['key'].startswith('android.') for item in items),
                        [item['key'] for item in items])
        self.assertFalse(any(item['key'].startswith(('ios.', 'share.')) for item in items))

    def test_temp_root_sync_writes_only_android_and_check_detects_removed_value(self):
        root = self.make_root()
        state = root / 'state'
        fake = type('FakeClient', (), {
            'tokens': 0,
            'request': lambda self, prompt, content: {
                item['key']: item['en'] for item in content['messages']},
        })()

        def no_client(*args, **kwargs):
            raise AssertionError('Client must not be constructed')

        with patch.object(translate, 'ROOT', root), patch.object(translate, 'STATE', state), \
                patch.object(translate, 'Client', side_effect=no_client):
            translate.native_sync('vi', fake, 0)
            target = root / 'android/app/src/main/res/values-vi/phone_control.xml'
            self.assertTrue(target.exists())
            self.assertFalse((root / 'ios').exists())
            translate.native_sync('vi', None, 0, check=True)

            content = target.read_text(encoding='utf-8')
            target.write_text(content.replace(
                '<string name="phone_control_service_label">'
                'Kelivo phone control</string>', ''), encoding='utf-8')
            with self.assertRaises((RuntimeError, ValueError)):
                translate.native_sync('vi', None, 0, check=True)

    def test_changed_android_source_invalidates_native_fingerprint(self):
        root = self.make_root()
        state = root / 'state'
        fake = type('FakeClient', (), {
            'tokens': 0,
            'request': lambda self, prompt, content: {
                item['key']: item['en'] for item in content['messages']},
        })()
        with patch.object(translate, 'ROOT', root), patch.object(translate, 'STATE', state):
            translate.native_sync('vi', fake, 0)
            original = translate.native_messages
            changed = [dict(item, en=item['en'] + ' updated') if index == 0 else dict(item)
                       for index, item in enumerate(original())]
            with patch.object(translate, 'native_messages', return_value=changed):
                with self.assertRaises(RuntimeError) as caught:
                    translate.native_sync('vi', None, 0, check=True)
                self.assertIn('stale', str(caught.exception))

    def test_repo_vietnamese_native_check_passes_without_client(self):
        def no_client(*args, **kwargs):
            raise AssertionError('Client must not be constructed')

        with patch.object(translate, 'Client', side_effect=no_client):
            translate.native_sync('vi', None, 0, check=True)
        language = (Path(__file__).resolve().parents[2] / 'lib/l10n/app_language.dart').read_text(
            encoding='utf-8')
        self.assertIn("vietnamese('vi_VN', 'Tiếng Việt', '🇻🇳', Locale('vi', 'VN'))", language)

    def test_safe_launch_sync_and_check_only_touch_android(self):
        root = Path(tempfile.mkdtemp())
        with patch.object(translate, 'ROOT', root):
            translate.sync_shortcut_title('vi', 'Khởi động an toàn', check=False)
            target = root / 'android/app/src/main/res/values-vi/safe_launch.xml'
            self.assertTrue(target.exists())
            self.assertFalse((root / 'ios').exists())
            translate.sync_shortcut_title('vi', 'Khởi động an toàn', check=True)
            with self.assertRaises(RuntimeError) as caught:
                translate.sync_shortcut_title('vi', 'Khởi động khác', check=True)
            self.assertIn('stale', str(caught.exception))


if __name__ == '__main__':
    unittest.main()
