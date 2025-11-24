export function formatPrice(value?: string | number, prefix = 'RMB '): string {
  if (value === undefined || value === null) {
    return `${prefix}0.00`;
  }
  const num = typeof value === 'string' ? Number(value) : value;
  if (isNaN(num)) {
    return `${prefix}0.00`;
  }
  return `${prefix}${num.toFixed(2)}`;
}

export function formatDate(text?: string): string {
  if (!text) {
    return '';
  }
  try {
    const date = new Date(text);
    return `${date.getFullYear()}-${(date.getMonth() + 1).toString().padStart(2, '0')}-${date.getDate()
      .toString()
      .padStart(2, '0')} ${date.getHours().toString().padStart(2, '0')}:${date.getMinutes()
      .toString()
      .padStart(2, '0')}`;
  } catch (_) {
    return text;
  }
}
