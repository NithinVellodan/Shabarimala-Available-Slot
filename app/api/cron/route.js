import { NextResponse } from 'next/server';
import { runMonitoringCheck } from '@/lib/monitoringService';

/**
 * Vercel Cron Job endpoint — runs every 5 minutes automatically on Vercel.
 * Also callable manually: GET /api/cron
 *
 * Vercel sets the Authorization header with CRON_SECRET for security.
 */
export async function GET(request) {
  // Verify cron secret on Vercel (skip locally)
  const authHeader = request.headers.get('authorization');
  const cronSecret = process.env.CRON_SECRET;

  if (cronSecret && authHeader !== `Bearer ${cronSecret}`) {
    return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
  }

  try {
    const result = await runMonitoringCheck({ force: false });

    return NextResponse.json({
      success: true,
      status: result.status,
      checkedAt: new Date().toISOString(),
      summary: result.summary || null,
      message: result.message || 'Monitoring check complete'
    });
  } catch (err) {
    console.error('[Cron] Monitoring check failed:', err);
    return NextResponse.json({ success: false, error: err.message }, { status: 500 });
  }
}
