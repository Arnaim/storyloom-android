import unittest

from android_xml_resources import resolve_xml_resources


class XmlResourceResolutionTest(unittest.TestCase):
    manifest = " A: android:fullBackupContent(0x010104eb)=@0x7f120001"
    table = """
    resource 0x7f120000 xml/unrelated
      () (file) res/xml/unrelated.xml type=XML
    resource 0x7f120001 xml/backup_rules
      () (file) res/a7.xml type=XML
      (v31) (file) res/quoted.xml type=XML
    resource 0x7f120002 xml/other
      () (file) res/other.xml type=XML
    """

    def test_optimized_paths_and_multiple_configurations(self):
        self.assertEqual(resolve_xml_resources(
            self.manifest, self.table, "fullBackupContent", "backup_rules"),
            ["res/a7.xml", "res/quoted.xml"])

    def test_wrong_id_or_resource_name_fails_closed(self):
        with self.assertRaises(ValueError):
            resolve_xml_resources(self.manifest, self.table, "fullBackupContent", "other")
        with self.assertRaises(ValueError):
            resolve_xml_resources(self.manifest.replace("0x7f120001", "0x7f120099"),
                                  self.table, "fullBackupContent", "backup_rules")

    def test_missing_manifest_reference_or_file_fails_closed(self):
        with self.assertRaises(ValueError):
            resolve_xml_resources("", self.table, "fullBackupContent", "backup_rules")
        with self.assertRaises(ValueError):
            resolve_xml_resources(self.manifest, "resource 0x7f120001 xml/backup_rules",
                                  "fullBackupContent", "backup_rules")
