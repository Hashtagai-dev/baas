// Reference: turning a REST query string into safe SQL (PostgREST-style), e.g.
//   GET /rest/todos?select=id,title&done=eq.false&priority=gte.2&or=(title.ilike.*milk*,tag.eq.home)&order=created_at.desc&limit=20
// Identifiers are checked against the table's real columns (never interpolated from input); values are
// always parameters. Row Level Security in Postgres still decides WHICH rows the user may see.
export interface TableInfo { name: string; columns: Set<string> }
export interface SqlQuery { text: string; values: unknown[] }

const OPERATORS: Record<string, string> = { eq: '=', neq: '<>', gt: '>', gte: '>=', lt: '<', lte: '<=', like: 'LIKE', ilike: 'ILIKE', in: '= ANY', is: 'IS' };
const RESERVED = new Set(['select', 'order', 'limit', 'offset', 'or', 'and']);
const MAX_LIMIT = 1000;

export class QueryError extends Error {}

const quoteIdent = (name: string) => `"${name.replace(/"/g, '""')}"`;

function column(table: TableInfo, name: string): string {
  if (!table.columns.has(name)) throw new QueryError(`Unknown column "${name}"`);
  return quoteIdent(name);
}

function condition(table: TableInfo, columnName: string, expression: string, values: unknown[]): string {
  const negate = expression.startsWith('not.');
  const body = negate ? expression.slice(4) : expression;
  const dot = body.indexOf('.');
  if (dot < 0) throw new QueryError(`Bad filter "${columnName}=${expression}"`);
  const op = body.slice(0, dot);
  const raw = body.slice(dot + 1);
  const sqlOp = OPERATORS[op];
  if (!sqlOp) throw new QueryError(`Unknown operator "${op}"`);
  const col = column(table, columnName);

  let sql: string;
  if (op === 'is') {
    const literal = ({ null: 'NULL', true: 'TRUE', false: 'FALSE' } as Record<string, string>)[raw];
    if (!literal) throw new QueryError('is. accepts null, true or false');
    sql = `${col} IS ${literal}`;
  } else if (op === 'in') {
    const list = raw.replace(/^\(|\)$/g, '').split(',').map((item) => item.trim());
    values.push(list);
    sql = `${col} = ANY($${values.length})`;
  } else {
    values.push(op === 'like' || op === 'ilike' ? raw.replaceAll('*', '%') : raw);
    sql = `${col} ${sqlOp} $${values.length}`;
  }
  return negate ? `NOT (${sql})` : sql;
}

/** "(a.eq.1,b.gt.2)" → [["a","eq.1"],["b","gt.2"]] (no nesting in this reference). */
function splitGroup(group: string): Array<[string, string]> {
  const inner = group.replace(/^\(|\)$/g, '');
  return inner.split(/,(?![^(]*\))/).map((part) => {
    const dot = part.indexOf('.');
    if (dot < 0) throw new QueryError(`Bad condition "${part}"`);
    return [part.slice(0, dot), part.slice(dot + 1)];
  });
}

export function buildSelect(table: TableInfo, params: URLSearchParams): SqlQuery {
  const values: unknown[] = [];
  const where: string[] = [];

  for (const [key, value] of params) {
    if (key === 'or' || key === 'and') {
      const parts = splitGroup(value).map(([name, expression]) => condition(table, name, expression, values));
      where.push(`(${parts.join(key === 'or' ? ' OR ' : ' AND ')})`);
    } else if (!RESERVED.has(key)) {
      where.push(condition(table, key, value, values));
    }
  }

  const select = params.get('select');
  const columns = !select || select === '*' ? '*' : select.split(',').map((name) => column(table, name.trim())).join(', ');

  const order = (params.get('order') ?? '').split(',').filter(Boolean).map((part) => {
    const [name, direction = 'asc', nulls] = part.split('.');
    if (!['asc', 'desc'].includes(direction)) throw new QueryError(`Bad order direction "${direction}"`);
    const nullsSql = nulls === 'nullsfirst' ? ' NULLS FIRST' : nulls === 'nullslast' ? ' NULLS LAST' : '';
    return `${column(table, name)} ${direction.toUpperCase()}${nullsSql}`;
  });

  const limit = Math.min(Number(params.get('limit') ?? 100) || 100, MAX_LIMIT);
  const offset = Math.max(0, Number(params.get('offset') ?? 0) || 0);

  const text = [
    `SELECT ${columns} FROM ${quoteIdent(table.name)}`,
    where.length ? `WHERE ${where.join(' AND ')}` : '',
    order.length ? `ORDER BY ${order.join(', ')}` : '',
    `LIMIT ${limit} OFFSET ${offset}`,
  ].filter(Boolean).join(' ');
  return { text, values };
}
