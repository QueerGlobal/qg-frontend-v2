import type { Meta, StoryObj } from '@storybook/react-vite';
import AboutComponent from '../components/about/About';

const meta = {
  title: 'About',
  component: AboutComponent,
} satisfies Meta<typeof AboutComponent>;

export default meta;

type Story = StoryObj<typeof meta>;

export const About: Story = {};
