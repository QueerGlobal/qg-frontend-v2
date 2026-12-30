import type { Meta, StoryObj } from '@storybook/react-vite';
import HomepageContents from '../components/homepageContents/HomepageContents';

const meta = {
  title: 'Homepage CTA',
  component: HomepageContents,
} satisfies Meta<typeof HomepageContents>;

export default meta;

type Story = StoryObj<typeof meta>;

export const HomePageContents: Story = {};
