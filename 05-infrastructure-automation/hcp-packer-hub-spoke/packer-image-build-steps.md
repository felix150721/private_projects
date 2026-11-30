# Packer Image Build Process

## Overview

This document describes the step-by-step process that occurs when building an image with HashiCorp Packer, including network protocols and ports used during each phase.

---

![build-process](./assets/packer-build.png)

## Build Process Steps

### Step 1: User Starts the Build

You type `packer build` in your terminal.

This command tells Packer to start reading your template and begin the image creation process.

```bash
packer build template.pkr.hcl
```

---

### Step 2: Packer Loads Configuration

Packer reads your HCL files (`*.pkr.hcl`) and variables from disk.

- **Network Activity**: None (local file I/O only)
- **Action**: Configuration parsing and validation

---

### Step 3: Plugin Initialization

Packer checks which builder plugin (AWS, Azure, GCP, VMware, etc.) is needed.

- If the plugin is missing, Packer will fail and suggest running `packer init`
- **Network Activity**: None (still local—no external network calls yet)

---

### Step 4: Contact the Cloud or Hypervisor API

Packer uses the builder plugin to talk to the platform (AWS EC2, Azure ARM, GCP Compute, vSphere).

- **Protocol**: HTTPS
- **Port**: 443
- **Purpose**: Create a temporary VM or instance from a base image
- **Example**: For AWS, Packer calls `RunInstances` API to start an EC2 instance

---

### Step 5: Wait for the Guest to Be Ready

The temporary VM boots up.

- Packer waits until the guest OS is reachable
- Health checks are performed to ensure the instance is accessible

---

### Step 6: Establish Communicator Connection

Packer connects to the guest OS to run commands and transfer files.

#### For Linux Guests:
- **Protocol**: SSH
- **Port**: 22

#### For Windows Guests:
- **Protocol**: WinRM (HTTP or HTTPS)
- **Ports**: 5985 (HTTP) or 5986 (HTTPS)

**Purpose**: This is how Packer runs commands and transfers files inside the guest.

---

### Step 7: Run Provisioners

Packer sends scripts or commands to the guest using SSH or WinRM.

- **Examples**: Shell scripts, PowerShell scripts, Ansible playbooks
- File uploads also happen over the same communicator channel

```bash
# Example provisioner script
provisioner "shell" {
  inline = [
    "sudo apt-get update",
    "sudo apt-get install -y nginx"
  ]
}
```

---

### Step 8: Handle Reboots (If Needed)

If your provisioning requires a reboot, Packer issues a reboot command.

- The communicator disconnects
- Packer retries until SSH or WinRM is back online
- Build process resumes automatically after reboot

---

### Step 9: Finalize Inside the Guest

Packer runs cleanup tasks inside the guest OS.

- Examples: Remove temporary files, sysprep for Windows, clear logs
- **Connection**: Still over SSH or WinRM

---

### Step 10: Create the Image Artifact

Packer tells the cloud or hypervisor API to capture the image.

- **Protocol**: HTTPS
- **Port**: 443
- **Examples**:
  - AWS: `CreateImage` API call
  - Azure: `Generalize` + `CreateManagedImage`
  - GCP: `CreateImage`

---

### Step 11: Post-Processors (Optional)

Execute optional post-processing tasks:

- Compress the image
- Upload to another location
- Generate a manifest file
- Tag or version the artifact

**Network Activity**: Usually local file I/O or outbound HTTPS if uploading

---

### Step 12: Output Results

Packer prints the artifact ID and exits.

- **Examples**: AMI ID, Azure image name, GCP image name
- Build summary and timing information displayed

```
==> Builds finished. The artifacts of successful builds are:
--> amazon-ebs: AMI: ami-1234567890abcdef0
```

---

## Network Protocols and Ports Summary

| Service | Protocol | Port(s) | Purpose |
|---------|----------|---------|---------|
| Cloud API (AWS/Azure/GCP) | HTTPS | 443 | Instance management and image creation |
| Linux Guest (SSH) | SSH | 22 | Command execution and file transfer |
| Windows Guest (WinRM HTTP) | HTTP | 5985 | Command execution and file transfer |
| Windows Guest (WinRM HTTPS) | HTTPS | 5986 | Secure command execution and file transfer |
| Local HTTP Server (ISO builds) | HTTP | 8000 | Serving installation media (optional) |
| VNC (ISO builds) | VNC | 5900+ | Console automation (optional) |

---

## Security Considerations

- Ensure security groups/firewalls allow SSH (22) or WinRM (5985/5986) from Packer's IP
- Use HTTPS for WinRM when possible (port 5986)
- Cloud API calls require valid credentials with appropriate permissions
- Temporary instances should be in isolated subnets when possible
- Clean up sensitive data before image creation (Step 9)

---

## Common Issues and Solutions

### Plugin Not Found
**Error**: `Failed to initialize plugin`

**Solution**: Run `packer init .` to download required plugins

### SSH/WinRM Timeout
**Error**: `Timeout waiting for SSH/WinRM`

**Solution**:
- Check security group rules
- Verify network connectivity
- Ensure communicator is enabled in guest OS

### API Authentication Failed
**Error**: `UnauthorizedOperation`

**Solution**: Verify cloud credentials and IAM permissions

---

**Last Updated**: 2025-10-30
**Document Version**: 1.0

