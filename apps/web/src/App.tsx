import { Server, Database, Globe, Activity } from 'lucide-react';
import { ItemForm } from './components/ItemForm';
import { ItemList } from './components/ItemList';

export default function App() {
  return (
    <div className="min-h-screen bg-gray-50">
      <header className="border-b border-gray-200 bg-white shadow-sm">
        <div className="mx-auto flex max-w-3xl items-center justify-between px-4 py-4">
          <div className="flex items-center gap-2">
            <Globe className="h-6 w-6 text-blue-600" />
            <h1 className="text-xl font-bold text-gray-900">TP7 ECS - DevOps Pro</h1>
          </div>
          <div className="flex items-center gap-4 text-sm text-gray-500">
            <span className="flex items-center gap-1">
              <Server className="h-4 w-4" /> Node + Express
            </span>
            <span className="flex items-center gap-1">
              <Database className="h-4 w-4" /> PostgreSQL
            </span>
            <span className="flex items-center gap-1">
              <Activity className="h-4 w-4 text-green-500" /> Fargate
            </span>
          </div>
        </div>
      </header>

      <main className="mx-auto max-w-3xl px-4 py-8">
        <ItemForm />
        <ItemList />
      </main>

      <footer className="border-t border-gray-200 bg-white py-4 text-center text-xs text-gray-400">
        Deploye sur AWS ECS Fargate via GitHub Actions & Terraform
      </footer>
    </div>
  );
}
