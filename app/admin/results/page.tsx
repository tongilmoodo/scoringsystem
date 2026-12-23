'use client';

import { useCallback, useEffect, useState } from 'react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { supabase } from '@/lib/supabase/client';
import { useAuth } from '@/lib/useAuth';
import { useActiveTournament } from '@/lib/useTournament';
import PinPad from '@/components/PinPad';
import Flag from '@/components/Flag';
import { countryName } from '@/lib/countries';
import { ATHLETE_SELECT, ROUND_LABELS, type Match } from '@/lib/types';

interface MedalRow {
  country: string;
  gold: number;
  silver: number;
  bronze: number;
}

interface ClusterDef {
  key: string;
  title: string;
  matchPrefix: string;
}

// Official PDF category cluster order (pages 1-3)
const CATEGORY_CLUSTERS: ClusterDef[] = [
  { key: 'junior_boys_forms', title: 'JUNIOR BOYS - FORMS', matchPrefix: 'Junior Boys — Forms' },
  { key: 'junior_girls_forms', title: 'JUNIOR GIRLS - FORMS', matchPrefix: 'Junior Girls — Forms' },
  { key: 'youth_male_forms', title: 'YOUTH MALE - FORMS', matchPrefix: 'Youth Male — Forms' },
  { key: 'youth_female_forms', title: 'YOUTH FEMALE - FORMS', matchPrefix: 'Youth Female — Forms' },
  { key: 'adult_male_forms_below', title: 'ADULT MALE - FORMS BELOW BLACK BELT', matchPrefix: 'Adult Male — Forms — Below Black Belt' },
  { key: 'adult_female_forms_below', title: 'ADULT FEMALE - FORMS BELOW BLACK BELT', matchPrefix: 'Adult Female — Forms — Below Black Belt' },
  { key: 'adult_male_forms_above', title: 'ADULT MALE - FORMS ABOVE BLACK BELT', matchPrefix: 'Adult Male — Forms — Above Black Belt' },
  { key: 'adult_female_forms_above', title: 'ADULT FEMALE - FORMS ABOVE BLACK BELT', matchPrefix: 'Adult Female — Forms — Above Black Belt' },
  { key: 'elite_male_forms', title: 'ELITE - MALE FORMS', matchPrefix: 'Elite Male — Forms' },
  { key: 'elite_female_forms', title: 'ELITE - FEMALE FORMS', matchPrefix: 'Elite Female — Forms' },
  { key: 'sparring_boys_junior', title: 'INDIVIDUAL SPARRING BOYS - JUNIOR', matchPrefix: 'Individual Sparring — Boys Junior' },
  { key: 'sparring_girls_junior', title: 'INDIVIDUAL SPARRING GIRLS - JUNIOR', matchPrefix: 'Individual Sparring — Girls Junior' },
  { key: 'sparring_male_youth', title: 'INDIVIDUAL SPARRING MALE - YOUTH', matchPrefix: 'Individual Sparring — Male Youth' },
  { key: 'sparring_female_youth', title: 'INDIVIDUAL SPARRING FEMALE - YOUTH', matchPrefix: 'Individual Sparring — Female Youth' },
  { key: 'sparring_male_adult_below', title: 'INDIVIDUAL SPARRING MALE - ADULT BELOW BLACK BELT', matchPrefix: 'Individual Sparring — Male Adult Below Black Belt' },
  { key: 'sparring_female_adult_below', title: 'INDIVIDUAL SPARRING FEMALE - ADULT BELOW BLACK BELT', matchPrefix: 'Individual Sparring — Female Adult Below Black Belt' },
  { key: 'sparring_male_adult_above', title: 'INDIVIDUAL SPARRING MALE - ADULT ABOVE BLACK BELT', matchPrefix: 'Individual Sparring — Male Adult Above Black Belt' },
  { key: 'sparring_female_adult_above', title: 'INDIVIDUAL SPARRING FEMALE - ADULT ABOVE BLACK BELT', matchPrefix: 'Individual Sparring — Female Adult Above Black Belt' },
  { key: 'sparring_male_elite', title: 'INDIVIDUAL SPARRING MALE - ELITE', matchPrefix: 'Individual Sparring — Male Elite' },
  { key: 'sparring_female_elite', title: 'INDIVIDUAL SPARRING FEMALE - ELITE', matchPrefix: 'Individual Sparring — Female Elite' },
  { key: 'special_tech_male', title: 'INDIVIDUAL SPECIAL TECHNIQUE - MALE', matchPrefix: 'Individual Special Technique — Male' },
  { key: 'special_tech_female', title: 'INDIVIDUAL SPECIAL TECHNIQUE - FEMALE', matchPrefix: 'Individual Special Technique — Female' },
  { key: 'team_forms', title: 'TEAM FORMS', matchPrefix: 'Team Form' },
];

function getClusterForEvent(eventName: string): { clusterKey: string; clusterTitle: string; order: number; subLabel: string } {
  const idx = CATEGORY_CLUSTERS.findIndex((c) => eventName.startsWith(c.matchPrefix));
  if (idx === -1) {
    return { clusterKey: `other_${eventName}`, clusterTitle: eventName.toUpperCase(), order: 999, subLabel: '' };
  }
  const c = CATEGORY_CLUSTERS[idx];
  let subLabel = eventName.slice(c.matchPrefix.length).replace(/^\s*—\s*/, '').trim();
  if (!subLabel && c.key === 'team_forms') {
    subLabel = eventName;
  }
  return { clusterKey: c.key, clusterTitle: c.title, order: idx, subLabel };
}

function isFormCategory(category?: string | null): boolean {
  if (!category) return false;
  return category.includes('form_bon_kata') || category.includes('special_techniques');
}

function ordinal(n: number): string {
  const mod100 = n % 100;
  if (mod100 >= 11 && mod100 <= 13) return `${n}th`;
  switch (n % 10) {
    case 1: return `${n}st`;
    case 2: return `${n}nd`;
    case 3: return `${n}rd`;
    default: return `${n}th`;
  }
}

interface StandingRow {
  id: string;
  placeLabel: string;
  name: string;
  countryCode?: string | null;
  team?: string | null;
  detail: string;
}

function computeSparringStandings(matches: Match[]): StandingRow[] {
  const rows: StandingRow[] = [];
  const seen = new Set<string>();

  const pushAthlete = (
    athlete: Match['blue'] | Match['red'] | null | undefined,
    placeLabel: string,
    detail: string
  ) => {
    if (!athlete || seen.has(athlete.id)) return;
    seen.add(athlete.id);
    rows.push({
      id: athlete.id,
      placeLabel,
      name: athlete.name,
      countryCode: athlete.country_code,
      team: athlete.team,
      detail,
    });
  };

  const winnerOf = (m: Match) => (m.winner_id === m.blue_athlete_id ? m.blue : m.red);
  const loserOf = (m: Match) => (m.winner_id === m.blue_athlete_id ? m.red : m.blue);
  const scoreLine = (m: Match) => `${m.blue_score}–${m.red_score}${m.win_method ? ` (${m.win_method})` : ''}`;

  const byRound = (r: Match['round']) => matches.filter((m) => m.round === r && m.winner_id);

  // 1st (Gold) & 2nd (Silver) from Final
  for (const m of byRound('final')) {
    pushAthlete(winnerOf(m), '1st — Gold', `Final: ${scoreLine(m)}`);
    pushAthlete(loserOf(m), '2nd — Silver', `Final: ${scoreLine(m)}`);
  }

  // 3rd (Bronze) from 3rd-place match if played, otherwise Semi-Final losers
  const thirdMatches = byRound('third_place');
  if (thirdMatches.length > 0) {
    for (const m of thirdMatches) {
      pushAthlete(winnerOf(m), '3rd — Bronze', `3rd Place: ${scoreLine(m)}`);
      pushAthlete(loserOf(m), '4th', `3rd Place: ${scoreLine(m)}`);
    }
  } else {
    for (const m of byRound('semi_final')) {
      pushAthlete(loserOf(m), '3rd — Bronze', `Semi Final: ${scoreLine(m)}`);
    }
  }

  // Remaining eliminated athletes from earlier rounds (QF -> R16 -> R32)
  let nextRank = rows.length + 1;
  const earlierRounds: { round: Match['round']; label: string }[] = [
    { round: 'quarter_final', label: 'Quarter Final' },
    { round: 'round_of_16', label: 'Round of 16' },
    { round: 'round_of_32', label: 'Round of 32' },
  ];
  for (const { round, label } of earlierRounds) {
    const roundMatches = byRound(round);
    if (roundMatches.length === 0) continue;
    for (const m of roundMatches) {
      const loser = loserOf(m);
      if (loser && !seen.has(loser.id)) {
        pushAthlete(loser, ordinal(nextRank), `${label}: ${scoreLine(m)}`);
        nextRank += 1;
      }
    }
  }

  return rows;
}

export default function ResultsPage() {
  const pathname = usePathname();
  const dashboardHref = pathname?.startsWith('/setup') ? '/setup/admin' : '/admin';
  const { user, ready, login, logout } = useAuth();
  const { tournament, ready: tournamentReady } = useActiveTournament();
  const [completed, setCompleted] = useState<Match[]>([]);
  const [clusterFilter, setClusterFilter] = useState<string>('all');

  const load = useCallback(async () => {
    if (!tournament) return;
    const { data: evRows } = await supabase
      .from('events')
      .select('id')
      .eq('tournament_id', tournament.id);
    const eventIds = (evRows ?? []).map((e: { id: string }) => e.id);
    if (!eventIds.length) return setCompleted([]);
    const { data } = await supabase
      .from('matches')
      .select(ATHLETE_SELECT)
      .in('event_id', eventIds)
      .eq('status', 'completed')
      .order('match_number');
    setCompleted((data ?? []) as Match[]);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [tournament?.id]);

  useEffect(() => {
    if (user?.role === 'admin') load();
  }, [user, load]);

  if (!ready || !tournamentReady) return null;
  if (!user) return <PinPad title="Admin Login" onSubmit={(pin) => login(pin)} />;
  if (user.role !== 'admin') {
    return (
      <main className="flex min-h-screen flex-col items-center justify-center gap-4">
        <p className="text-xl">Admin access required.</p>
        <button onClick={logout} className="rounded-lg bg-gray-700 px-6 py-3 font-bold">Switch user</button>
      </main>
    );
  }

  const winnerOf = (m: Match) => (m.winner_id === m.blue_athlete_id ? m.blue : m.red);
  const loserOf = (m: Match) => (m.winner_id === m.blue_athlete_id ? m.red : m.blue);
  const eventOf = (m: Match) => m.events ?? (m.event as Match['events']);

  // Medal table: for Form/Special Technique events, top 3 by score; for Sparring, final winner = gold, final loser = silver, SF losers = bronze.
  const medalMap: Record<string, MedalRow> = {};
  const add = (country: string | null | undefined, key: 'gold' | 'silver' | 'bronze') => {
    if (!country) return;
    medalMap[country] = medalMap[country] ?? { country, gold: 0, silver: 0, bronze: 0 };
    medalMap[country][key] += 1;
  };

  const allByEvent = completed.reduce((acc, m) => {
    acc[m.event_id] = acc[m.event_id] ?? [];
    acc[m.event_id].push(m);
    return acc;
  }, {} as Record<string, Match[]>);

  Object.values(allByEvent).forEach((matches) => {
    const isForm = matches.some((m) => isFormCategory(eventOf(m)?.category));

    if (isForm) {
      const ranked = [...matches].sort((a, b) => b.blue_score - a.blue_score);
      if (ranked[0]) add(ranked[0].blue?.country_code, 'gold');
      if (ranked[1]) add(ranked[1].blue?.country_code, 'silver');
      if (ranked[2]) add(ranked[2].blue?.country_code, 'bronze');
    } else {
      matches.forEach((m) => {
        if (!m.winner_id) return;
        if (m.round === 'final') {
          add(winnerOf(m)?.country_code, 'gold');
          add(loserOf(m)?.country_code, 'silver');
        }
        if (m.round === 'semi_final') {
          add(loserOf(m)?.country_code, 'bronze');
        }
      });
    }
  });

  const medals = Object.values(medalMap).sort(
    (a, b) => b.gold - a.gold || b.silver - a.silver || b.bronze - a.bronze
  );

  // Build hierarchical clusters -> sub-events -> top-4 standings (exclude unparticipated categories)
  type SubEventGroup = {
    eventId: string;
    eventName: string;
    subLabel: string;
    category: string;
    isForm: boolean;
    matches: Match[];
    rows: StandingRow[];
  };
  type ClusterGroup = {
    clusterKey: string;
    clusterTitle: string;
    order: number;
    subEvents: SubEventGroup[];
  };

  const clusterMap = completed.reduce((acc, m) => {
    const evName = eventOf(m)?.name ?? 'Unnamed Event';
    const evCat = eventOf(m)?.category ?? '';
    const { clusterKey, clusterTitle, order, subLabel } = getClusterForEvent(evName);

    if (!acc[clusterKey]) {
      acc[clusterKey] = { clusterKey, clusterTitle, order, subEvents: {} };
    }
    if (!acc[clusterKey].subEvents[m.event_id]) {
      acc[clusterKey].subEvents[m.event_id] = {
        eventId: m.event_id,
        eventName: evName,
        subLabel,
        category: evCat,
        matches: [],
      };
    }
    acc[clusterKey].subEvents[m.event_id].matches.push(m);
    return acc;
  }, {} as Record<string, { clusterKey: string; clusterTitle: string; order: number; subEvents: Record<string, { eventId: string; eventName: string; subLabel: string; category: string; matches: Match[] }> }>);

  const sortedClusters: ClusterGroup[] = Object.values(clusterMap)
    .map((cluster) => {
      const subEvents: SubEventGroup[] = Object.values(cluster.subEvents)
        .map((sub) => {
          const isForm = isFormCategory(sub.category);
          const rows: StandingRow[] = (isForm
            ? [...sub.matches]
                .filter((m) => m.blue_score > 0)
                .sort((a, b) => b.blue_score - a.blue_score)
                .map((m, idx) => ({
                  id: m.id,
                  placeLabel:
                    idx === 0
                      ? '1st — Gold'
                      : idx === 1
                      ? '2nd — Silver'
                      : idx === 2
                      ? '3rd — Bronze'
                      : ordinal(idx + 1),
                  name: m.blue?.name ?? 'TBD',
                  countryCode: m.blue?.country_code,
                  team: m.blue?.team,
                  detail: (m.blue_score / 10).toFixed(1),
                }))
            : computeSparringStandings(sub.matches)
          ).slice(0, 4);

          return { ...sub, isForm, rows };
        })
        .filter((sub) => sub.rows.length > 0);

      return {
        clusterKey: cluster.clusterKey,
        clusterTitle: cluster.clusterTitle,
        order: cluster.order,
        subEvents,
      };
    })
    .filter((cluster) => cluster.subEvents.length > 0)
    .sort((a, b) => a.order - b.order);

  const visibleClusters =
    clusterFilter === 'all' ? sortedClusters : sortedClusters.filter((c) => c.clusterKey === clusterFilter);

  const filteredCompleted =
    clusterFilter === 'all'
      ? completed
      : completed.filter((m) => getClusterForEvent(eventOf(m)?.name ?? '').clusterKey === clusterFilter);

  function exportExcel() {
    const rows: (string | number)[][] = [
      ['Category', 'Sub-Category', 'Match', 'Round', 'Blue', 'Red', 'Blue Score', 'Red Score', 'Winner', 'Method'],
      ...filteredCompleted.map((m) => {
        const evName = eventOf(m)?.name ?? '';
        const { clusterTitle, subLabel } = getClusterForEvent(evName);
        const isForm = isFormCategory(eventOf(m)?.category);
        return [
          clusterTitle,
          subLabel || evName,
          m.match_number,
          isForm ? 'Form' : ROUND_LABELS[m.round],
          m.blue?.name ?? 'TBD',
          isForm ? '' : (m.red?.name ?? 'TBD'),
          isForm ? (m.blue_score / 10).toFixed(1) : m.blue_score,
          isForm ? '' : m.red_score,
          isForm ? (m.blue?.name ?? '') : (winnerOf(m)?.name ?? ''),
          isForm ? 'score' : (m.win_method ?? ''),
        ];
      }),
      [],
      ['Country', 'Gold', 'Silver', 'Bronze'],
      ...medals.map((r) => [r.country, r.gold, r.silver, r.bronze]),
    ];
    const csv = rows
      .map((r) => r.map((v) => `"${String(v ?? '').replace(/"/g, '""')}"`).join(','))
      .join('\n');
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const a = document.createElement('a');
    a.href = URL.createObjectURL(blob);
    a.download = `${tournament?.slug ?? 'tournament'}-results.csv`;
    a.click();
    URL.revokeObjectURL(a.href);
  }

  if (!tournament) {
    return (
      <main className="flex min-h-screen flex-col items-center justify-center gap-4">
        <p className="text-xl">No tournament selected.</p>
        <Link href={dashboardHref} className="rounded-lg bg-gray-700 px-6 py-3 font-bold">Choose a tournament</Link>
      </main>
    );
  }

  return (
    <main className="mx-auto flex min-h-screen max-w-5xl flex-col gap-6 p-6 print:max-w-none print:p-4 print:text-black">
      {/* Screen-only toolbar */}
      <div className="flex flex-wrap items-center justify-between gap-3 print:hidden">
        <h1 className="text-2xl font-black">Results &amp; Reports</h1>
        <div className="flex flex-wrap items-center gap-3 text-sm">
          <select
            value={clusterFilter}
            onChange={(e) => setClusterFilter(e.target.value)}
            className="rounded-lg border border-gray-700 bg-gray-900 px-3 py-2 font-medium text-white"
          >
            <option value="all">All Categories ({completed.length} matches)</option>
            {sortedClusters.map((c) => (
              <option key={c.clusterKey} value={c.clusterKey}>{c.clusterTitle}</option>
            ))}
          </select>
          <button
            onClick={() => window.print()}
            className="rounded-lg bg-green-700 px-4 py-2 font-bold text-white hover:bg-green-600"
          >
            Print / Save PDF
          </button>
          <button
            onClick={exportExcel}
            className="rounded-lg bg-blue-700 px-4 py-2 font-bold text-white hover:bg-blue-600"
          >
            Export Excel (CSV)
          </button>
          <Link href={dashboardHref} className="rounded-lg bg-gray-800 px-4 py-2 font-bold text-white hover:bg-gray-700">
            ← Dashboard
          </Link>
        </div>
      </div>

      {/* Print-only official tournament header */}
      <div className="hidden border-b-2 border-black pb-3 print:block">
        <h1 className="text-2xl font-black uppercase tracking-wide">{tournament.name}</h1>
        <p className="text-sm text-gray-700">
          Official Category Results Report
          {tournament.location ? ` • ${tournament.location}` : ''}
          {tournament.date ? ` • ${tournament.date}` : ''}
        </p>
      </div>

      {/* Medal table */}
      {clusterFilter === 'all' && (
        <div className="rounded-xl border border-gray-800 bg-gray-900 p-4 print:break-inside-avoid print:border-gray-300 print:bg-white">
          <h2 className="mb-3 font-bold print:text-lg">Medal Table by Country</h2>
          {medals.length === 0 ? (
            <p className="text-gray-500">No completed medal events yet.</p>
          ) : (
            <table className="w-full text-left text-sm">
              <thead className="text-gray-400 print:border-b print:border-gray-400 print:text-gray-700">
                <tr>
                  <th className="p-2">Country</th>
                  <th className="p-2">Gold</th>
                  <th className="p-2">Silver</th>
                  <th className="p-2">Bronze</th>
                  <th className="p-2">Total</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-800 print:divide-gray-300">
                {medals.map((r) => (
                  <tr key={r.country}>
                    <td className="p-2 font-bold">
                      <span className="inline-flex items-center gap-2">
                        <Flag code={r.country} size={22} />
                        {countryName(r.country)}
                      </span>
                    </td>
                    <td className="p-2 tabular-nums">{r.gold}</td>
                    <td className="p-2 tabular-nums">{r.silver}</td>
                    <td className="p-2 tabular-nums">{r.bronze}</td>
                    <td className="p-2 font-bold tabular-nums">{r.gold + r.silver + r.bronze}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </div>
      )}

      {/* Results clustered by official PDF category */}
      <div className="flex flex-col gap-5">
        {visibleClusters.length === 0 ? (
          <div className="rounded-xl border border-gray-800 bg-gray-900 p-4 print:border-gray-300 print:bg-white">
            <p className="text-gray-500">No completed matches yet.</p>
          </div>
        ) : (
          visibleClusters.map((cluster) => (
              <section
                key={cluster.clusterKey}
                className="rounded-xl border border-gray-800 bg-gray-900 p-4 print:border-gray-400 print:bg-white"
              >
                <h2 className="mb-3 border-b-2 border-gray-700 pb-2 text-base font-black uppercase tracking-wide print:border-black print:text-black">
                  {cluster.clusterTitle}
                </h2>

                <div className="flex flex-col gap-4">
                  {cluster.subEvents.map((sub) => (
                      <div key={sub.eventId} className="print:break-inside-avoid">
                        {sub.subLabel && (
                          <h3 className="mb-1.5 text-sm font-bold text-amber-400 print:text-gray-800">
                            {sub.subLabel}
                          </h3>
                        )}

                        <table className="w-full text-left text-sm">
                          <thead className="text-gray-400 print:border-b print:border-gray-300 print:text-gray-700">
                            <tr>
                              <th className="w-32 p-1.5">Place</th>
                              <th className="p-1.5">Athlete</th>
                              <th className="p-1.5">Country / Team</th>
                              <th className="p-1.5 text-right">{sub.isForm ? 'Score' : 'Result'}</th>
                            </tr>
                          </thead>
                          <tbody className="divide-y divide-gray-800 print:divide-gray-200">
                            {sub.rows.map((r) => (
                              <tr key={r.id}>
                                <td className="p-1.5 font-bold">{r.placeLabel}</td>
                                <td className="p-1.5 font-medium">{r.name}</td>
                                <td className="p-1.5 text-gray-300 print:text-gray-700">
                                  <span className="inline-flex items-center gap-2">
                                    {r.countryCode && <Flag code={r.countryCode} size={18} />}
                                    <span>{r.team ?? (r.countryCode ? countryName(r.countryCode) : '')}</span>
                                  </span>
                                </td>
                                <td className="p-1.5 text-right font-bold tabular-nums">{r.detail}</td>
                              </tr>
                            ))}
                          </tbody>
                        </table>
                      </div>
                    ))}
                </div>
              </section>
            ))
        )}
      </div>
    </main>
  );
}
