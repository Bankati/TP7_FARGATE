import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { CheckCircle2, Circle, Trash2, Loader2 } from 'lucide-react';
import { fetchItems, updateItem, deleteItem } from '../api/client';

export function ItemList() {
  const queryClient = useQueryClient();
  const { data: items, isLoading } = useQuery({ queryKey: ['items'], queryFn: fetchItems });

  const toggleDone = useMutation({
    mutationFn: ({ id, done }: { id: string; done: boolean }) => updateItem(id, { done }),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ['items'] }),
  });

  const remove = useMutation({
    mutationFn: (id: string) => deleteItem(id),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ['items'] }),
  });

  if (isLoading) {
    return (
      <div className="flex justify-center py-8">
        <Loader2 className="h-8 w-8 animate-spin text-blue-600" />
      </div>
    );
  }

  return (
    <div className="space-y-3">
      {items?.map((item) => (
        <div
          key={item.id}
          className="flex items-center justify-between rounded-lg border border-gray-200 bg-white p-4 shadow-sm transition hover:shadow-md"
        >
          <div className="flex items-center gap-3">
            <button
              onClick={() => toggleDone.mutate({ id: item.id, done: !item.done })}
              className="text-blue-600 transition hover:text-blue-800"
            >
              {item.done ? <CheckCircle2 className="h-6 w-6" /> : <Circle className="h-6 w-6" />}
            </button>
            <div>
              <h3 className={`font-semibold ${item.done ? 'line-through text-gray-400' : 'text-gray-900'}`}>
                {item.title}
              </h3>
              {item.content && <p className="text-sm text-gray-500">{item.content}</p>}
            </div>
          </div>
          <button
            onClick={() => remove.mutate(item.id)}
            className="rounded-md p-2 text-red-500 transition hover:bg-red-50"
          >
            <Trash2 className="h-5 w-5" />
          </button>
        </div>
      ))}
      {items?.length === 0 && (
        <p className="py-8 text-center text-gray-500">Aucun item. Creez-en un !</p>
      )}
    </div>
  );
}
