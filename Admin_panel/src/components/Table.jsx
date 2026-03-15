import { ChevronUp, ChevronDown } from 'lucide-react';
import { useState } from 'react';

const Table = ({ columns, data, onAction, loading = false }) => {
  const [sortConfig, setSortConfig] = useState({ key: null, direction: 'asc' });

  const handleSort = (key) => {
    setSortConfig({
      key,
      direction: sortConfig.key === key && sortConfig.direction === 'asc' ? 'desc' : 'asc'
    });
  };

  if (loading) {
    return <div className="card text-center py-12">Loading...</div>;
  }

  if (!data || data.length === 0) {
    return <div className="card text-center py-12 text-gray-500">No data available</div>;
  }

  return (
    <div className="card overflow-x-auto">
      <table className="w-full">
        <thead>
          <tr className="border-b border-border">
            {columns.map((col) => (
              <th
                key={col.key}
                className="table-cell text-left font-semibold text-gray-700 cursor-pointer hover:bg-subtle"
                onClick={() => col.sortable && handleSort(col.key)}
              >
                <div className="flex items-center gap-2">
                  {col.label}
                  {col.sortable && sortConfig.key === col.key && (
                    sortConfig.direction === 'asc' ? <ChevronUp size={16} /> : <ChevronDown size={16} />
                  )}
                </div>
              </th>
            ))}
            {onAction && <th className="table-cell text-left font-semibold text-gray-700">Actions</th>}
          </tr>
        </thead>
        <tbody>
          {data.map((row, idx) => (
            <tr key={idx} className="border-b border-border hover:bg-subtle transition">
              {columns.map((col) => (
                <td key={col.key} className="table-cell">
                  {col.render ? col.render(row) : row[col.key] || 'N/A'}
                </td>
              ))}
              {onAction && (
                <td className="table-cell">
                  <div className="flex gap-2">
                    {onAction.map((action) => (
                      <button
                        key={action.label}
                        onClick={() => action.onClick(row)}
                        className={`text-sm px-3 py-1 rounded ${action.className || 'text-primary hover:bg-orange-50'}`}
                      >
                        {action.label}
                      </button>
                    ))}
                  </div>
                </td>
              )}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
};

export default Table;
