import { Link, useParams } from 'react-router-dom';
import { CityTag, EmptyState, ErrorState, RatingLine, Skeleton } from '../components/Bits';
import { CompanyLogo } from '../components/CompanyCard';
import { Icon, PATHS } from '../components/Icon';
import { ProductCard } from '../components/ProductCard';
import { ServiceCard } from '../components/ServiceCard';
import { ReviewsSection } from '../components/ReviewsSection';
import { PageTitle } from '../components/PageTitle';
import { localCityText } from '../data/cities';
import { useCatalog } from '../data/DataProvider';
import { ratingKey } from '../data/format';
import { mapsPointUrl } from '../data/maps';
import { WhatsAppButton } from '../components/WhatsAppButton';
import { t } from '../i18n';

export function CompanyPage() {
  const { id = '' } = useParams();
  const { companies, products, listings, cities, loading, error } = useCatalog();
  const company = companies.find((c) => c.id === id);

  if (error) return <main className="stack"><ErrorState /></main>;
  if (loading) return <main className="stack"><Skeleton height={420} /></main>;
  if (!company) {
    return (
      <main className="stack">
        <EmptyState title={t('هذه الشركة غير متاحة حاليًا')}>
          <Link to="/companies" className="pill">{t('كل الشركات')}</Link>
        </EmptyState>
      </main>
    );
  }

  const own = products.filter((p) => p.companyId === company.id);
  const about = company.description.trim();
  const address = company.address.trim();
  const phone = company.phone.trim();
  const hasMap = company.latitude !== null && company.longitude !== null;
  // This company's own offers of catalogue services, as the customer can see them.
  const services = listings.flatMap((l) =>
    l.offers.filter((o) => o.companyId === company.id).map((offer) => ({ service: l.service, offer })),
  );

  return (
    <main className="stack">
      <section className="tile company-head">
        <CompanyLogo company={company} size={88} />
        <div className="grow">
          <PageTitle title={company.name} />
          <h1>{company.name}</h1>
          <RatingLine ratingsFor={ratingKey('company', company.id)} fallbackAverage={company.rating} fallbackCount={company.reviewCount} />
          <div className="company-facts">
            {(address || company.city) && (
              <span><Icon d={PATHS.pin} size={18} />{address || localCityText(company.city, cities)}</span>
            )}
            {phone && (
              <a href={`tel:${phone}`} dir="ltr">{phone}</a>
            )}
            <WhatsAppButton phone={phone} message={t('مرحباً، أتواصل معكم من موقع sictm.net')} />
            {hasMap && (
              <a
                className="more"
                href={mapsPointUrl(company.latitude!, company.longitude!)}
                target="_blank"
                rel="noreferrer"
              >
                {t('عرض على الخريطة')}
              </a>
            )}
          </div>
          <CityTag companyId={company.id} />
          <div className="company-actions">
            <Link to={`/chats?company=${company.id}`} className="btn-solid">
              <Icon d={PATHS.chat} size={20} />
              {t('تواصل')}
            </Link>
          </div>
        </div>
      </section>

      {about && (
        <section className="tile">
          <h2>{t('نبذة عن الشركة')}</h2>
          <p className="prose">{about}</p>
        </section>
      )}

      <ReviewsSection field="companyId" id={company.id} />

      <section>
        <div className="section-title"><h2>{t('المنتجات (')}{own.length})</h2></div>
        {own.length === 0 ? (
          <EmptyState title={t('لا توجد منتجات مدرجة لدى هذه الشركة بعد.')} />
        ) : (
          <div className="pcards">
            {own.map((p) => <ProductCard key={p.id} product={p} />)}
          </div>
        )}
      </section>

      {services.length > 0 && (
        <section>
          <div className="section-title"><h2>{t('الخدمات ({0})', services.length)}</h2></div>
          <div className="service-list">
            {services.map(({ service, offer }) => <ServiceCard key={offer.id} service={service} offer={offer} />)}
          </div>
        </section>
      )}
    </main>
  );
}
