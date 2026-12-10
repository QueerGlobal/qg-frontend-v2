import React from 'react';
import { render, screen } from '@testing-library/react';
import Navbar from './Navbar';

describe('Navbar Component', () => {
  beforeEach(() => {
    vi.stubGlobal(
      'fetch',
      vi.fn().mockResolvedValue({
        ok: true,
        json: () => Promise.resolve({ profileThumbnail: '', messages: 0 }),
      }),
    );
  });

  afterEach(() => {
    vi.unstubAllGlobals();
  });

  it('should render correctly', async () => {
    render(<Navbar />);
    expect(await screen.findByAltText('Profile Thumbnail')).toBeInTheDocument();
    expect(fetch).toHaveBeenCalledWith('/user', expect.objectContaining({ method: 'GET' }));
  });
});
