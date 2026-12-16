"use client";

import { useEffect, useId, useState, type ReactNode } from "react";
import { ChevronLeft, ChevronRight, ChevronsLeft, ChevronsRight } from "lucide-react";

export function PaginatedRows<T>({ rows, label, resetKey = "", pageSizes = [10,25,50], children }: {
  rows: T[]; label: string; resetKey?: string; pageSizes?: number[]; children: (visible: T[], offset: number) => ReactNode;
}) {
  const [state,setState] = useState({page:1,size:pageSizes[0],key:resetKey});
  const id=useId();
  const size=state.size;
  const totalPages=Math.max(1,Math.ceil(rows.length/size));
  const page=state.key===resetKey ? Math.min(state.page,totalPages) : 1;
  useEffect(()=>setState(previous=>{
    const nextPage=previous.key===resetKey ? Math.min(previous.page,totalPages) : 1;
    return previous.page===nextPage && previous.key===resetKey ? previous : {...previous,page:nextPage,key:resetKey};
  }),[resetKey,totalPages]);
  const offset=(page-1)*size;
  const go=(next:number)=>setState({page:Math.max(1,Math.min(next,totalPages)),size,key:resetKey});
  const first=Math.max(1,Math.min(page-2,totalPages-4));
  const numbers=Array.from({length:Math.min(5,totalPages)},(_,i)=>first+i);
  return <div className="paginatedData">
    {children(rows.slice(offset,offset+size),offset)}
    <nav className="pagination" aria-label={`${label} pagination`}>
      <p className="paginationCount" role="status" aria-live="polite">Showing <b>{rows.length ? offset+1 : 0}–{Math.min(offset+size,rows.length)}</b> of <b>{rows.length}</b></p>
      <div className="pageSize"><label htmlFor={id}>Rows per page</label><select id={id} value={size} onChange={e=>setState({page:1,size:Number(e.target.value),key:resetKey})}>{pageSizes.map(n=><option value={n} key={n}>{n}</option>)}</select></div>
      <div className="pageButtons">
        <button type="button" aria-label="First page" disabled={page===1} onClick={()=>go(1)}><ChevronsLeft size={16}/></button>
        <button type="button" aria-label="Previous page" disabled={page===1} onClick={()=>go(page-1)}><ChevronLeft size={16}/></button>
        {numbers.map(n=><button type="button" key={n} aria-label={`Page ${n}`} aria-current={page===n ? "page":undefined} onClick={()=>go(n)}>{n}</button>)}
        <button type="button" aria-label="Next page" disabled={page===totalPages} onClick={()=>go(page+1)}><ChevronRight size={16}/></button>
        <button type="button" aria-label="Last page" disabled={page===totalPages} onClick={()=>go(totalPages)}><ChevronsRight size={16}/></button>
      </div>
      <span className="pageSummary">Page {page} of {totalPages}</span>
    </nav>
  </div>;
}
