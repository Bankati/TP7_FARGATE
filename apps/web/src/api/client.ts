import axios from 'axios';

const API_URL = import.meta.env.VITE_API_URL || 'http://localhost:3000';

export const api = axios.create({
  baseURL: `${API_URL}/api`,
  headers: { 'Content-Type': 'application/json' },
  timeout: 10000,
});

export interface Item {
  id: string;
  title: string;
  content?: string;
  done: boolean;
  createdAt: string;
  updatedAt: string;
}

export const fetchItems = () => api.get<Item[]>('/items').then((r) => r.data);
export const createItem = (data: { title: string; content?: string }) =>
  api.post<Item>('/items', data).then((r) => r.data);
export const updateItem = (id: string, data: Partial<{ title: string; content: string; done: boolean }>) =>
  api.patch<Item>(`/items/${id}`, data).then((r) => r.data);
export const deleteItem = (id: string) => api.delete(`/items/${id}`);
