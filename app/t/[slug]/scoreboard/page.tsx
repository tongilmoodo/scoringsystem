'use client';

import Link from 'next/link';
import { useEffect, useState } from 'react';
import { useParams } from 'next/navigation';
import { supabase } from '@/lib/supabase/client';
import CourtDisplay from '@/components/CourtDisplay';
import Logo from '@/components/ui/Logo';
import { useTournamentBySlug } from '@/lib/useTournament';
import { useLoadTimeout } from '@/lib/loadState';
import { useTvKiosk, requestKioskFullscreen } from '@/lib/useKiosk';
import LoadFallback from '@/components/ui/LoadFallback';

export default function ScoreboardPage() {
  const slug = String(useParams().slug);
  const { tournament, loading, error, retry, attempt } = useTournamentBySlug(slug);
  const timedOut = useLoadTimeout(loading ? 'loading' : 'ready', attempt);
  const [eventNames, setEventNames] = useState<Record<number, string>>({});

  useTvKiosk();

  // Resolve the current event name shown on each court's active match.
  useEffect(() => {
    // NEVER read match ID from cache on public scoreboard
    if (typeof window !== 'undefined') localStorage.removeItem('scoreboard_match_id');

    if (!tournament) return;
    supabase
      .from('events')
      .select('id')
      .eq('tournament_id', tournament.id)
      .then(({ data: evRows }) => {
        const evIds = (evRows ?? []).map((e: { id: string }) => e.id);
        if (!evIds.length) return;
        supabase
          .from('matches')
          .select('court_number, events(name)')
          .in('event_id', evIds)
          .in('status', ['assigned', 'live', 'paused', 'break', 'takedown'])
          .then(({ data }) => {
            const map: Record<number, string> = {};
            (data ?? []).forEach((m: any) => {
              if (m.court_number) {
                const ev = Array.isArray(m.events) ? m.events[0] : m.events;
                map[m.court_number] = ev?.name ?? '';
              }
            });
            setEventNames(map);
          });
      });
  }, [tournament?.id]); // eslint-disable-line react-hooks/exhaustive-deps

  if (loading && !timedOut && !error) {
    return <LoadFallback timedOut={false} onRetry={retry} />;
  }
  if (error || (loading && timedOut)) {
    return <LoadFallback timedOut={timedOut} error={error} onRetry={retry} />;
  }
  if (!tournament) {
    return <main className="flex min-h-screen items-center justify-center bg-bg-dark text-text-muted">Tournament not found.</main>;
  }

  const courts = Array.from({ length: tournament.courts_count }, (_, i) => i + 1);
  return (
    <main onClick={requestKioskFullscreen} className="screen-fill kiosk flex flex-col gap-3 overflow-hidden bg-bg-dark p-3">
      <div className="flex items-center justify-center gap-3">
        <Logo size={28} />
        <h1 className="text-center font-headline text-lg uppercase tracking-[0.2em] text-text-muted md:text-2xl">{tournament.name}</h1>
      </div>
      <div className={`grid min-h-0 flex-1 gap-3 ${courts.length > 1 ? 'md:grid-cols-2' : ''}`}>
        {courts.map((c) => (
          <CourtDisplay key={c} court={c} tournamentId={tournament.id} eventName={eventNames[c]} />
        ))}
      </div>
      {/* Footer nav */}
      <div className="flex items-center justify-between px-2 py-1">
        <p className="text-xs text-text-muted">{tournament.name}</p>
        <Link
          href={`/t/${slug}/upcoming`}
          className="rounded-lg bg-white/10 px-3 py-1 text-xs font-bold text-white/70 hover:bg-white/20 hover:text-white transition"
        >
          📅 Upcoming Matches
        </Link>
      </div>
    </main>
  );
}
