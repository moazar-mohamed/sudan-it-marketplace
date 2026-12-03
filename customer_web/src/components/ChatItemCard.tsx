import { Link } from 'react-router-dom';
import { useCatalog } from '../data/DataProvider';
import { categoryColor, categoryName, formatPrice, isAvailable, salePrice } from '../data/format';
import { useProductDoc } from '../data/hooks';
import type { Category } from '../data/types';
import { t } from '../i18n';
import { CategoryGlyph } from './CategoryGlyph';
import { Icon, PATHS } from './Icon';

interface CardProps {
  to: string | null;
  image: string;
  category: Category | undefined;
  colorKey: string;
  fallbackKey: string;
  name: string;
  price: number | null;
  status: { label: string; tone: 'ok' | 'off' } | null;
  linkLabel: string;
  compact: boolean;
}

/** The card itself: the picture (or the category's), the name, the live price and the link. */
function Card({ to, image, category, colorKey, fallbackKey, name, price, status, linkLabel, compact }: CardProps) {
  const color = categoryColor(category, colorKey);
  const body = (
    <>
      <span className="chat-item-pic" style={image ? undefined : { background: color, color: '#fff' }}>
        {image ? <img src={image} alt="" loading="lazy" /> : <CategoryGlyph category={category} fallbackKey={fallbackKey} size={compact ? 18 : 24} />}
      </span>
      <span className="grow chat-item-text">
        <strong>{name}</strong>
        <span className="chat-item-line">
          <span className="price">{price === null ? t('تواصل لمعرفة السعر') : formatPrice(price)}</span>
          {status && <span className={`status ${status.tone}`}>{status.label}</span>}
          {category && !compact && <span className="pmeta">{categoryName(category)}</span>}
        </span>
      </span>
      {to && (
        <span className="chat-item-go">
          <span className="chat-item-go-text">{linkLabel}</span>
          <Icon d={PATHS.arrow} size={16} />
        </span>
      )}
    </>
  );
  const className = `chat-item${compact ? ' compact' : ''}`;
  return to ? <Link to={to} className={className}>{body}</Link> : <div className={className}>{body}</div>;
}

/** The product a question is about, as it stands now (a sold-out one is read once). */
function ProductItem({ productId, fallbackName, compact }: { productId: string; fallbackName: string; compact: boolean }) {
  const { products, tree, loading } = useCatalog();
  const listed = products.find((p) => p.id === productId);
  const snapshot = useProductDoc(productId, loading || !!listed);
  const product = listed ?? snapshot ?? null;
  const category = tree.byId(product?.categoryId);
  return (
    <Card
      to={product ? `/product/${productId}` : null}
      image={product?.imageUrl ?? ''}
      category={category}
      colorKey={productId}
      fallbackKey="box"
      name={product?.name || fallbackName}
      price={product ? salePrice(product) : null}
      status={
        product
          ? listed && isAvailable(listed)
            ? { label: t('متوفر'), tone: 'ok' }
            : { label: t('غير متوفر'), tone: 'off' }
          : null
      }
      linkLabel={t('عرض المنتج')}
      compact={compact}
    />
  );
}

/** The company's offer of a service a question is about, at that company's own price. */
function ServiceItem({ offerId, fallbackName, compact }: { offerId: string; fallbackName: string; compact: boolean }) {
  const { links, services, tree } = useCatalog();
  const offer = links.find((l) => l.id === offerId);
  const service = services.find((s) => s.id === offer?.serviceId);
  const category = tree.byId(service?.categoryId);
  return (
    <Card
      to={service ? `/service/${service.id}` : null}
      image=""
      category={category}
      colorKey={service?.id ?? offerId}
      fallbackKey="service"
      name={service?.name || fallbackName}
      price={offer ? salePrice(offer) : null}
      status={offer ? null : { label: t('غير متاحة الآن'), tone: 'off' }}
      linkLabel={t('عرض الخدمة')}
      compact={compact}
    />
  );
}

/**
 * The product or service a question before ordering is about, kept at the top
 * of its conversation: picture, name, live price and a link to its page. It
 * shrinks to one line while the reader scrolls back through older messages.
 */
export function ChatItemCard({
  productId,
  companyServiceId,
  name,
  compact = false,
}: {
  productId: string | null;
  companyServiceId: string | null;
  name: string;
  compact?: boolean;
}) {
  if (productId) return <ProductItem productId={productId} fallbackName={name} compact={compact} />;
  if (companyServiceId) return <ServiceItem offerId={companyServiceId} fallbackName={name} compact={compact} />;
  return null;
}
