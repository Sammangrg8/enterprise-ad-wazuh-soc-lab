# Active Directory validation on CLIENT01

I investigated two connectivity problems in my Windows lab on December 27, 2026. The terminal excerpts below show how I verified domain trust and checked DHCP separately.

[Deployment notes and commands](../../documentation/01-active-directory-deployment.md) · [Evidence index](../README.md)

## 1. DNS worked while the domain trust check failed

CLIENT01 resolved `DC01.corp.gurung.test` to `192.168.100.10`. The secure channel test returned `False`, so I investigated the workstation's trust relationship with the domain.

![DNS returned the expected address and the secure channel check returned False](01-dns-and-trust.png)

## 2. The secure channel passed after repair

After repairing the channel, I ran a separate check on CLIENT01. It returned `True` and reported a healthy connection to the domain.

![Repair succeeded and the follow-up test returned True](02-trust-repair.png)

## 3. Group Policy reached the workstation

The computer policy report placed CLIENT01 in the Workstations organizational unit under Gurung Technologies. It identified DC01 as the source of the applied policy.

![Computer settings showing the workstation OU and Group Policy source](03-workstation-ou.png)

## 4. DC01 had an active DHCP scope

During a later Wazuh connectivity issue, I checked the DHCP service and the available address range on DC01. The service was running and the active scope covered `192.168.100.100` through `192.168.100.200`.

![DHCP server service and active IPv4 scope on DC01](04-dhcp-scope.png)

## 5. CLIENT01 regained a lab address

After I renewed the lease, Ethernet0 showed `192.168.100.100` and used DC01 at `192.168.100.10` for DNS. I then tested [Wazuh agent connectivity](../../documentation/03-wazuh-siem-deployment.md).

![CLIENT01 Ethernet0 configuration after DHCP renewal](05-client-lease.png)
