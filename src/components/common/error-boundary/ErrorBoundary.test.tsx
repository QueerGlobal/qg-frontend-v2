import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { MemoryRouter, Route, Switch } from 'react-router-dom';
import ErrorBoundary from './ErrorBoundary';

const ThrowOnRender = (): JSX.Element => {
  throw new Error('Test render error');
};

describe('ErrorBoundary', () => {
  let consoleErrorSpy: jest.SpyInstance;

  beforeEach(() => {
    consoleErrorSpy = jest.spyOn(console, 'error').mockImplementation(() => undefined);
  });

  afterEach(() => {
    consoleErrorSpy.mockRestore();
  });

  test('renders fallback when a child throws during render', () => {
    render(
      <MemoryRouter>
        <ErrorBoundary>
          <ThrowOnRender />
        </ErrorBoundary>
      </MemoryRouter>
    );

    expect(screen.getByRole('heading', { name: /something went wrong/i })).toBeInTheDocument();
    expect(screen.getByText(/We could not load this page/i)).toBeInTheDocument();
    expect(screen.getByRole('link', { name: /return home/i })).toHaveAttribute('href', '/');
    expect(consoleErrorSpy).toHaveBeenCalled();
  });

  test('renders children when no error occurs', () => {
    render(
      <MemoryRouter>
        <ErrorBoundary>
          <p>Page content</p>
        </ErrorBoundary>
      </MemoryRouter>
    );

    expect(screen.getByText('Page content')).toBeInTheDocument();
    expect(screen.queryByRole('heading', { name: /something went wrong/i })).not.toBeInTheDocument();
  });

  test('returns visitors to the home page after a route crashes', () => {
    render(
      <MemoryRouter initialEntries={['/broken']}>
        <ErrorBoundary>
          <Switch>
            <Route path="/broken" component={ThrowOnRender} />
            <Route exact path="/">
              <h1>Home</h1>
            </Route>
          </Switch>
        </ErrorBoundary>
      </MemoryRouter>
    );

    userEvent.click(screen.getByRole('link', { name: /return home/i }));

    expect(screen.getByRole('heading', { name: 'Home' })).toBeInTheDocument();
    expect(screen.queryByRole('heading', { name: /something went wrong/i })).not.toBeInTheDocument();
  });
});
