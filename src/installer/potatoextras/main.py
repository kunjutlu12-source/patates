import os, shutil
import libcalamares

def pretty_name():
    return "Installing your browser and apps (this downloads, it can take a while)"

def run():
    gs = libcalamares.globalstorage
    root = gs.value("rootMountPoint")
    def get(k):
        return str(gs.value(k) or "") if gs.contains(k) else ""
    choices = [get("packagechooser_browser"), get("packagechooser_potatomc")]
    choices += get("packagechooser_tools").split(",")
    os.makedirs(root + "/var/lib/potato", exist_ok=True)
    with open(root + "/var/lib/potato/choices", "w") as f:
        f.write("\n".join(c for c in choices if c) + "\n")
    # DNS inside the target (its /run is an empty tmpfs)
    d = root + "/run/systemd/resolve"
    os.makedirs(d, exist_ok=True)
    for n in ("stub-resolv.conf", "resolv.conf"):
        if os.path.exists("/etc/resolv.conf"):
            shutil.copyfile("/etc/resolv.conf", os.path.join(d, n))
    # never fail the installation because a download failed; it retries on first boot
    libcalamares.utils.target_env_call(["/usr/lib/potato-extras/run"])
    return None
