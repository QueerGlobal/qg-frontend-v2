import type { Meta, StoryObj } from '@storybook/react-vite';
import HomepageContents2 from '../components/homepageContents2/HomepageContents2';

const meta = {
  title: 'Homepage CTA2',
  component: HomepageContents2,
} satisfies Meta<typeof HomepageContents2>;

export default meta;

type Story = StoryObj<typeof meta>;

export const HomePageContents2: Story = {};
