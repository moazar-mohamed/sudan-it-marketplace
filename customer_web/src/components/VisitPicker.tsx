import { VISIT_PERIODS, firstVisitDay, periodLabel, type VisitPeriod } from '../data/visit';
import { t } from '../i18n';

/** A day (from tomorrow) and a part of it, for the technician's visit. Both or neither. */
export function VisitPicker({
  date,
  period,
  onChange,
}: {
  date: string;
  period: VisitPeriod | '';
  onChange: (date: string, period: VisitPeriod | '') => void;
}) {
  return (
    <div className="visit-picker">
      <label className="field">
        {t('يوم الزيارة')}
        <input type="date" min={firstVisitDay()} value={date} onChange={(e) => onChange(e.target.value, period || 'morning')} />
      </label>
      <div className="segment" role="radiogroup" aria-label={t('الفترة')}>
        {VISIT_PERIODS.map((p) => (
          <label key={p} className={period === p ? 'on' : ''}>
            <input className="sr-only" type="radio" name="visit-period" checked={period === p} onChange={() => onChange(date, p)} />
            {periodLabel(p)}
          </label>
        ))}
      </div>
    </div>
  );
}
