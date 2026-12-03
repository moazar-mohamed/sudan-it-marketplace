import type { HowStep } from '../data/howItWorks';
import { Icon } from './Icon';

/** Numbered steps with an icon each, in a row on a wide screen and one under the other on a phone. */
export function HowSteps({ steps }: { steps: HowStep[] }) {
  return (
    <ol className="how-steps">
      {steps.map((step, i) => (
        <li key={step.title} className="how-step">
          <span className="how-step-ico" aria-hidden="true">
            <Icon d={step.icon} size={24} />
            <span className="how-step-n">{i + 1}</span>
          </span>
          <span className="how-step-body">
            <strong>{step.title}</strong>
            <span>{step.text}</span>
          </span>
        </li>
      ))}
    </ol>
  );
}
