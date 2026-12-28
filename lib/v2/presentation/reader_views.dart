import '../domain/player_action.dart';
import '../domain/world_records.dart';
import 'material_compat.dart';
import 'reader_controller.dart';

enum ReaderPanel { world, cast, memory, timeline }

/// These four ordinary views consume player-scoped projections only. Raw
/// checkpoints are confined to the separately confirmed diagnostics view.
final class ReaderInspectionPanel extends StatelessWidget {
  const ReaderInspectionPanel({
    super.key,
    required this.controller,
    required this.initialPanel,
    required this.onCheckpoint,
    required this.onOpenBranch,
    required this.onFork,
    required this.onRegenerate,
  });

  final ReaderController controller;
  final ReaderPanel initialPanel;
  final ValueChanged<int> onCheckpoint, onFork, onRegenerate;
  final ValueChanged<String> onOpenBranch;

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: ReaderPanel.values.length,
    initialIndex: initialPanel.index,
    child: AnimatedBuilder(
      animation: controller,
      builder: (context, _) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Story journal',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  key: const ValueKey('close-reader-journal'),
                  tooltip: 'Close journal',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'World'),
              Tab(text: 'Cast'),
              Tab(text: 'Memory'),
              Tab(text: 'Timeline'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _WorldView(controller),
                _CastView(controller),
                _MemoryView(controller),
                _TimelineView(
                  controller: controller,
                  onCheckpoint: onCheckpoint,
                  onOpenBranch: onOpenBranch,
                  onFork: onFork,
                  onRegenerate: onRegenerate,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

final class _WorldView extends StatelessWidget {
  const _WorldView(this.controller);
  final ReaderController controller;

  @override
  Widget build(BuildContext context) {
    final stats = controller.playerStats;
    final resources = (stats['resources'] as List?) ?? const [];
    final items = (stats['inventory'] as List?) ?? const [];
    final skills = (stats['skillModifiers'] as List?) ?? const [];
    final party = (stats['party'] as List?) ?? const [];
    final knowledge = controller.playerKnowledge;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _SectionTitle(controller.locationName),
        Text(
          '${controller.modeLabel} · ${controller.elapsedTime} elapsed in the story',
        ),
        const SizedBox(height: 8),
        Text(
          'Checkpoint ${controller.visibleRevision}. Opening this journal does not advance the story.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (resources.isNotEmpty ||
            items.isNotEmpty ||
            stats.containsKey('xp')) ...[
          const SizedBox(height: 24),
          const _SectionTitle('Your resources'),
          for (final resource in resources.whereType<Map>())
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Text(
                '${resource['label']}: ${resource['value']} / ${resource['max']}',
              ),
            ),
          if (stats.containsKey('xp')) Text('Experience: ${stats['xp']}'),
          if (stats.containsKey('level')) Text('Level: ${stats['level']}'),
          if (stats.containsKey('nextLevelXp'))
            Text('Next level at ${stats['nextLevelXp']} XP'),
          if (skills.isNotEmpty) ...[
            const SizedBox(height: 16),
            const _SectionTitle('Your skills'),
            for (final skill in skills.whereType<Map>())
              Text('${skill['label']}: ${skill['modifier']}'),
          ],
          if (items.isNotEmpty) ...[
            const SizedBox(height: 16),
            const _SectionTitle('Your inventory'),
            for (final item in items.whereType<Map>())
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Text(
                  '${item['label']} × ${item['quantity']}'
                  '${item['equippedSlot'] == null ? '' : ' · Equipped (${item['equippedSlot']})'}',
                ),
              ),
          ],
        ],
        const SizedBox(height: 24),
        if (party.isNotEmpty) ...[
          const _SectionTitle('Your party'),
          for (final member in party.whereType<Map>())
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${member['name']}'),
              subtitle: Text(member['available'] == true
                  ? 'Available nearby' : 'Not currently available'),
            ),
          const SizedBox(height: 24),
        ],
        const _SectionTitle('What you know'),
        if (knowledge.isEmpty)
          const Text(
            'Observations and reports will appear here as you learn them.',
          ),
        for (final record in knowledge.take(40))
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.origin == KnowledgeOrigin.reported
                        ? 'Reported by ${controller.actorName(record.speakerId!)} · not independently confirmed'
                        : record.origin == KnowledgeOrigin.witnessed
                        ? 'Observed'
                        : 'Known to you',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: 8),
                  SelectableText(record.claim),
                ],
              ),
            ),
          ),
        if (knowledge.length > 40)
          const Text('Showing 40 known observations and reports.'),
        const SizedBox(height: 20),
      ],
    );
  }
}

final class _CastView extends StatelessWidget {
  const _CastView(this.controller);
  final ReaderController controller;

  @override
  Widget build(BuildContext context) {
    final cast = controller.cast;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Public introductions and confirmed presence. Discover more through the story.',
        ),
        const SizedBox(height: 12),
        if (cast.isEmpty)
          const Text('No named characters have been introduced.'),
        for (final actor in cast)
          Card(
            key: ValueKey('cast-${actor.id}'),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    actor.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    actor.presence,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  if (actor.description.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    SelectableText(actor.description),
                  ],
                ],
              ),
            ),
          ),
        const SizedBox(height: 20),
      ],
    );
  }
}

final class _MemoryView extends StatelessWidget {
  const _MemoryView(this.controller);
  final ReaderController controller;

  @override
  Widget build(BuildContext context) {
    final memories = controller.playerMemories;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Your memories and notes. A remembered claim may be incomplete or conflict with another account.',
        ),
        const SizedBox(height: 12),
        if (memories.isEmpty)
          const Text('Your first accepted scene will create a memory.'),
        for (final memory in memories.take(100))
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (memory.pinned)
                        const Icon(Icons.push_pin_outlined, size: 16),
                      Text(switch (memory.kind) {
                        MemoryKind.episodic => 'Memory',
                        MemoryKind.semantic => 'Note',
                        MemoryKind.promise => 'Promise',
                        MemoryKind.relationship => 'Relationship note',
                        MemoryKind.summary => 'Summary',
                      }, style: Theme.of(context).textTheme.labelLarge),
                      Text(
                        'Checkpoint ${memory.revision}',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      if (!memory.isActive)
                        Text(
                          memory.status.name,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SelectableText(memory.text),
                ],
              ),
            ),
          ),
        if (memories.length > 100)
          const Text(
            'Showing the 100 most recent memories, with pinned notes first.',
          ),
        const SizedBox(height: 20),
      ],
    );
  }
}

final class _TimelineView extends StatelessWidget {
  const _TimelineView({
    required this.controller,
    required this.onCheckpoint,
    required this.onOpenBranch,
    required this.onFork,
    required this.onRegenerate,
  });
  final ReaderController controller;
  final ValueChanged<int> onCheckpoint, onFork, onRegenerate;
  final ValueChanged<String> onOpenBranch;

  @override
  Widget build(BuildContext context) {
    final enabled =
        !controller.isWorking &&
        !controller.isLoading &&
        !controller.isHistoryLoading &&
        !controller.hasStaleHead &&
        !controller.hasExternalPending;
    final canPage =
        !controller.isWorking &&
        !controller.isLoading &&
        !controller.isHistoryLoading &&
        !controller.hasStaleHead;
    return ListView(
      key: const ValueKey('reader-timeline-scroll'),
      padding: const EdgeInsets.all(20),
      children: [
        const _SectionTitle('Keep every version'),
        const Text(
          'Fork from a checkpoint to continue separately. Regeneration creates another branch and keeps the original scene.',
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              key: const ValueKey('reader-fork'),
              onPressed: enabled
                  ? () => onFork(controller.visibleRevision)
                  : null,
              icon: const Icon(Icons.call_split),
              label: Text('Fork checkpoint ${controller.visibleRevision}'),
            ),
            if (controller.visibleTurn?.playerAction != null)
              OutlinedButton.icon(
                key: const ValueKey('reader-regenerate'),
                onPressed: enabled && controller.hasProfile
                    ? () => onRegenerate(controller.visibleRevision)
                    : null,
                icon: const Icon(Icons.refresh),
                label: const Text('Regenerate in new branch'),
              ),
          ],
        ),
        const SizedBox(height: 24),
        const _SectionTitle('Branches'),
        for (var i = 0; i < controller.branches.length; i++)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              controller.branches[i].id == controller.timelineId
                  ? Icons.bookmark
                  : Icons.call_split,
            ),
            title: Text(
              controller.branches[i].id == controller.timelineId
                  ? 'Current branch'
                  : 'Branch ${i + 1}',
            ),
            subtitle: Text(
              'Checkpoint ${controller.branches[i].revision} · forked at ${controller.branches[i].forkRevision}',
            ),
            onTap: enabled && controller.branches[i].id != controller.timelineId
                ? () => onOpenBranch(controller.branches[i].id)
                : null,
          ),
        const SizedBox(height: 16),
        const _SectionTitle('Accepted checkpoints'),
        if (controller.history.isNotEmpty)
          Text(
            'Checkpoints ${controller.historyFirstRevision}–${controller.historyLastRevision} of ${controller.head!.revision}',
            key: const ValueKey('reader-history-window'),
          ),
        if (controller.isHistoryLoading)
          const LinearProgressIndicator(semanticsLabel: 'Loading checkpoints'),
        if (controller.historyProblem != null) ...[
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: Text(
              controller.historyProblem!,
              key: const ValueKey('reader-history-problem'),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: controller.isWorking || controller.isLoading
                  ? null
                  : controller.load,
              child: const Text('Reload saved scene'),
            ),
          ),
        ],
        if (controller.hasOlderHistory || controller.hasNewerHistory) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (controller.hasOlderHistory)
                OutlinedButton(
                  key: const ValueKey('reader-history-older'),
                  onPressed: canPage ? controller.loadOlderHistory : null,
                  child: const Text('Older checkpoints'),
                ),
              if (controller.hasNewerHistory) ...[
                OutlinedButton(
                  key: const ValueKey('reader-history-newer'),
                  onPressed: canPage ? controller.loadNewerHistory : null,
                  child: const Text('Newer checkpoints'),
                ),
                TextButton(
                  key: const ValueKey('reader-history-latest'),
                  onPressed: canPage ? controller.loadLatestHistory : null,
                  child: const Text('Latest checkpoints'),
                ),
              ],
            ],
          ),
        ],
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Before the story'),
          subtitle: const Text('Checkpoint 0'),
          onTap: enabled ? () => onCheckpoint(0) : null,
        ),
        for (final turn in controller.history.reversed)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Checkpoint ${turn.expectedRevision + 1}'),
            subtitle: Text(
              turn.playerAction?.kind == PlayerActionKind.opening
                  ? 'Opening scene'
                  : turn.action,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: turn.expectedRevision + 1 == controller.visibleRevision
                ? const Icon(Icons.visibility_outlined)
                : const Icon(Icons.chevron_right),
            onTap: enabled
                ? () => onCheckpoint(turn.expectedRevision + 1)
                : null,
          ),
        const SizedBox(height: 20),
      ],
    );
  }
}

final class ReaderDiagnosticsView extends StatelessWidget {
  const ReaderDiagnosticsView({super.key, required this.controller});
  final ReaderController controller;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) => Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Spoiler diagnostics',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                tooltip: 'Hide diagnostics',
                onPressed: () {
                  controller.hideSpoilers();
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Hidden facts, character knowledge and authored future events may appear below.',
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: SelectableText(
              controller.spoilerDetails ?? 'Hidden details are not enabled.',
              key: const ValueKey('reader-spoiler-details'),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(fontFamily: 'monospace'),
            ),
          ),
        ),
      ],
    ),
  );
}

final class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}
