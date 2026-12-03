import { Link } from 'react-router-dom';
import { useCompanyData } from '../data/CompanyData';
import { money, salePrice } from '../data/format';
import { useCatalogServices, useCompanyServices } from '../data/services';
import type { Chat } from '../data/types';
import { t } from '../i18n';
import { Icon } from './Icon';
import { Chip } from './kit';

/** The card: picture, name, the price now, its state and a link to its page here. */
function Card({ to, image, icon, name, price, chip }: {
  to: string;
  image: string;
  icon: 'box' | 'tool';
  name: string;
  price: number | null;
  chip: { label: string; tone: 'ok' | 'bad' } | null;
}) {
  return (
    <Link to={to} className="card lr chat-item" style={{ textDecoration: 'none', color: 'inherit' }}>
      <span className="thumb lg">{image ? <img src={image} alt="" /> : <Icon name={icon} size="lg" />}</span>
      <div className="grow" style={{ minWidth: 0 }}>
        <div className="b ellipsis">{name}</div>
        <div className="sub" style={{ display: 'flex', alignItems: 'center', gap: 8, flexWrap: 'wrap' }}>
          <span className="num b">{price === null ? t('بدون سعر') : `${money(price)} SDG`}</span>
          {chip && <Chip tone={chip.tone} small>{chip.label}</Chip>}
        </div>
      </div>
      <Icon name="chevron" />
    </Link>
  );
}

function ProductItem({ chat }: { chat: Chat }) {
  const { products } = useCompanyData();
  const product = (products ?? []).find((p) => p.id === chat.productId);
  return (
    <Card
      to={`/products/${chat.productId}`}
      image={product?.imageUrl ?? ''}
      icon="box"
      name={product?.name || chat.productName}
      price={product ? salePrice(product) : null}
      chip={
        product
          ? product.stockCount > 0
            ? { label: t('في المخزون: {0}', product.stockCount), tone: 'ok' }
            : { label: t('نفد المخزون'), tone: 'bad' }
          : null
      }
    />
  );
}

function ServiceItem({ chat }: { chat: Chat }) {
  const { companyId } = useCompanyData();
  const links = useCompanyServices(companyId);
  const services = useCatalogServices(companyId);
  const link = (links ?? []).find((l) => l.id === chat.companyServiceId);
  const service = (services ?? []).find((s) => s.id === link?.serviceId);
  return (
    <Card
      to="/services"
      image=""
      icon="tool"
      name={service?.name || chat.serviceName}
      price={link ? salePrice(link) : null}
      chip={link && !link.isActive ? { label: t('متوقفة'), tone: 'bad' } : null}
    />
  );
}

/**
 * What a customer's question before ordering is about, above the chat: the
 * company sees at once which of its products or services the customer means.
 */
export function ChatItemCard({ chat }: { chat: Chat }) {
  if (chat.orderId || chat.serviceRequestId) return null;
  if (chat.productId) return <ProductItem chat={chat} />;
  if (chat.companyServiceId) return <ServiceItem chat={chat} />;
  return null;
}
