import type { Meta, StoryObj } from '@storybook/react-vite';
import HomepageLinks from '../components/homepageLinks/HomepageLinks';

const meta = {
  title: 'Landing Page Links',
  component: HomepageLinks,
} satisfies Meta<typeof HomepageLinks>;

export default meta;

type Story = StoryObj<typeof meta>;

export const Links: Story = {};
