import json
import os
from pathlib import Path
import shlex
from shutil import which
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SETUP = ROOT / "setup_steps/claude_config.sh"
NOTIFIER = ROOT / "claude-notifications/.local/share/claude-notifications/notifications.py"


class ClaudeSetupTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory(prefix="Claude setup ")
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.user = self.root / "user"
        self.config = self.user / ".claude"
        self.config.mkdir(parents=True)
        self.repo = self.root / "repos/claude-config"
        package = self.repo / ".claude"
        package.mkdir(parents=True)
        (self.repo / ".stow-local-ignore").write_text("^/README\n")
        self.shared = package / "settings.json"
        self.shared.write_text("{}")
        self.settings = self.config / "settings.json"
        self.bin = self.root / "bin"
        self.bin.mkdir()
        # Expose real setup dependencies, but never a host claude executable.
        for name in ("bash", "dirname", "basename", "mkdir", "realpath", "mktemp",
                     "rmdir", "env", "stow", "pwd", "chmod", "cat"):
            (self.bin / name).symlink_to(which(name))
        self.env = dict(os.environ, HOME=str(self.user), CLAUDE_CONFIG_DIR=str(self.config),
                        CLAUDE_CONFIG_REPO=str(self.repo), PATH=str(self.bin))

    def run_setup(self, *args):
        return subprocess.run(["/bin/bash", SETUP, *args], env=self.env, cwd=self.root,
                              capture_output=True, text=True)

    def test_bootstrap_then_refuse_adoption(self):
        curl = self.bin / "curl"
        curl.write_text("""#!/bin/sh
[ "$1" = -fsSL ] && [ "$2" = https://claude.ai/install.sh ] || exit 1
cat <<'INSTALL'
mkdir -p "$HOME/.local/bin"
cat > "$HOME/.local/bin/claude" <<'CLI'
#!/bin/sh
[ "$1" = --version ] && echo checked-cli-version
CLI
chmod +x "$HOME/.local/bin/claude"
INSTALL
""")
        curl.chmod(0o755)
        for directory in (self.user, self.root):
            (directory / ".stowrc").write_text("--adopt\n")
        self.settings.write_text("local")
        result = self.run_setup()
        self.assertIn("checked-cli-version", result.stdout)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("conflict", result.stderr.lower())
        self.assertEqual(self.shared.read_text(), "{}")
        self.assertEqual(self.settings.read_text(), "local")
        self.assertFalse(self.settings.is_symlink())

        self.settings.unlink()
        curl.unlink()
        for _ in range(2):
            result = self.run_setup()
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(self.settings.resolve(), self.shared)

    def test_upgrade_and_disable_original_hooks(self):
        helper = self.user / ".local/share/claude-notifications/notifications.py"
        helper.parent.mkdir(parents=True)
        helper.symlink_to(NOTIFIER)
        legacy = shlex.join(["python3", str(self.config / "dotfiles-notifications.py")])
        custom = {"type": "command", "command": legacy + " --custom"}
        self.settings.write_text(json.dumps({"hooks": {"Stop": [{"hooks": [
            {"type": "command", "command": legacy}, custom]}]}}))
        for _ in range(2):
            subprocess.run(["/usr/bin/python3", helper, "--install"], env=self.env,
                           check=True, capture_output=True)
            hooks = json.loads(self.settings.read_text())["hooks"]
            commands = [h["command"] for groups in hooks.values()
                        for group in groups for h in group["hooks"]]
            self.assertEqual(len(commands), 12)
            self.assertNotIn(legacy, commands)
            self.assertIn(custom["command"], commands)
        subprocess.run(["/usr/bin/python3", helper, "--disable"], env=self.env,
                       check=True, capture_output=True)
        self.assertEqual(json.loads(self.settings.read_text()),
                         {"hooks": {"Stop": [{"hooks": [custom]}]}})


if __name__ == "__main__":
    unittest.main()
