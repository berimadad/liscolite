import 'package:flutter/material.dart';
import '../models/device.dart';

class DeviceTile extends StatelessWidget {
  final Device device;
  final VoidCallback onTap;

  const DeviceTile({super.key, required this.device, required this.onTap});

  IconData _osIcon() {
    final os = device.osGuess.toLowerCase();
    if (os.contains('windows')) return Icons.desktop_windows_outlined;
    if (os.contains('android')) return Icons.phone_android_outlined;
    if (os.contains('router')) return Icons.router_outlined;
    if (os.contains('rasp')) return Icons.memory_outlined;
    return Icons.computer_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: c.primary.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              Icon(_osIcon(), color: c.primary, size: 28),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          device.ip,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: c.primary,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          device.hostname,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${device.vendor} · ${device.osGuess}',
                      style: Theme.of(context).textTheme.bodySmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      device.mac,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: c.onSurface.withOpacity(0.4),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: c.primary.withOpacity(0.5)),
            ],
          ),
        ),
      ),
    );
  }
}
