export default function generateYearsSlots(from?: number, to?: number | null) {
  if (!from) return [];
  // an empty year_to means the model is still in production
  if (!to) to = new Date().getFullYear();
  const yearsSlots = [];
  for (let start = from; start <= to; ++start) {
    yearsSlots.push(start);
  }
  return yearsSlots;
}
