import type { Meta, StoryObj } from '@storybook/react-vite';
import Homepage from '../components/homepage/Homepage';

const meta = {
  title: 'Homepage',
  component: Homepage,
} satisfies Meta<typeof Homepage>;

export default meta;

type Story = StoryObj<typeof meta>;

export const HomePage: Story = {};
