#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
 let named=not meta.is_blind
 let authors=if named {meta.authors}else{()}
 let get(d,k)=d.at(k,default:none)
 let val(k)=get(meta,k)
 let has(x)=x!=none and x!="" and x!=[]
 let line(c,above:0pt,below:0pt,centered:false,sticky:false)=block(width:100%,above:above,below:below,breakable:true,sticky:sticky,if centered {align(center,c)}else{c})
 let txt(c,s:10.5pt,f:zh-serif,w:"regular")=text(font:f,size:s,top-edge:s,bottom-edge:0pt,weight:w,c)
 let row(k,v)=if has(v) {line([#strong(k)#v],below:4.5pt)}
 show:oni-academic-defaults
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh",hyphenate:false)
 set par(first-line-indent:(amount:24pt,all:true),leading:6pt,spacing:6pt,justify:true)
 set heading(numbering:"1.1")
 show heading:hd=>context {
   let d=hd.at("depth",default:1)
   set par(first-line-indent:0pt)
   let t=txt([#if d<=3 and hd.numbering!=none {counter(heading).display(hd.numbering);h(.3em)}#hd.body],s:if d==1 {14pt}else{12pt},f:if d==1 {zh-sans}else{zh-serif},w:"bold")
   block(sticky:true,above:if d==1 {10pt}else{6pt},below:4.5pt,t)
 }
 set table(stroke:none,inset:(x:4pt,y:2.5pt))
 show table:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
 show table:t=>{
   let h0=t.children.at(0,default:none)
   if h0!=none and h0.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline) {
     table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.8pt),..h0.children,table.hline(stroke:.4pt)),..t.children.slice(1),table.hline(stroke:.8pt))
   }else{t}
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:h(.5em))
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 show figure.caption:set align(center)
 {
   set par(first-line-indent:0pt,justify:false)
   line(txt(meta.title,s:16pt,f:zh-sans,w:"bold"),below:8pt,centered:true)
   if authors.len()>0 {
     line(authors.map(a=>a.name).join("，"),below:3pt,centered:true)
     let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>get(u,"name")).filter(has)).flatten().dedup()
     if units.len()>0 {line(txt([（#units.join("；")）],s:9.5pt),below:7pt,centered:true)}
   }
   row("摘要：",slots.at("abstract",default:none))
   if meta.keywords_list.len()>0 {row("关键词：",meta.keywords_list.join("；"))}
   row("中图分类号：",val("classification_code"))
 }
 v(8pt)
 slots.body
 if "appendix" in slots {
   line(txt([附录],s:12pt,f:zh-sans),above:10pt,below:5pt,sticky:true)
   slots.appendix
 }
 if (slots.bibliography not in (none,[])) {
   set par(first-line-indent:0pt,justify:false)
   line(txt([参考文献],s:11pt,f:zh-sans),above:11pt,below:6pt,sticky:true)
   render-bib(slots.at("bib_manual", default: none));if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}
 }
 v(12pt)
 {
   set par(first-line-indent:0pt,justify:false)
   {
     set text(font:latin-serif,lang:"en")
     if has(val("title_en")) {line(txt(val("title_en"),s:13pt,f:latin-serif,w:"bold"),above:8pt,below:7pt,centered:true)}
     row("Abstract: ",slots.at("abstract-en",default:none))
     if meta.keywords_en_list.len()>0 {row("Key words: ",meta.keywords_en_list.join("; "))}
   }
 }
}
