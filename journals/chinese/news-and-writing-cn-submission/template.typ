#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E6%96%B0%E9%97%BB%E4%B8%8E%E4%BC%A0%E6%92%AD%E7%A0%94%E7%A9%B6/%E6%96%B0%E9%97%BB%E4%B8%8E%E4%BC%A0%E6%92%AD%E7%A0%94%E7%A9%B6.csl")
 show:oni-academic-defaults
 let named=not meta.is_blind
 let authors=if named {meta.authors}else{()}
 let get(o,k)=o.at(k,default:none)
 let val(k)=get(meta,k)
 let has(x)=x!=none and x!="" and x!=[]
 let txt(s,c,f:zh-serif,w:"regular")=text(font:f,size:s,weight:w,top-edge:s,bottom-edge:0pt,c)
 let line(c,above:0pt,below:0pt,centered:false)=block(width:100%,above:above,below:below,breakable:true,if centered {align(center,c)}else{c})
 let optional(k,x)=if has(x) {line([#strong(k)#x])}
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
 set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,hyphenate:false)
 set par(leading:6pt,spacing:6pt,first-line-indent:(amount:21pt,all:true),justify:true)
 set heading(numbering:(..ns)=>{
   let levels=ns.pos()
   let k=levels.last()
   if levels.len()==1 {numbering("一、",k)}
   else if levels.len()==2 {numbering("（一）",k)}
   else if levels.len()==3 {numbering("1.",k)}
   else {numbering("（1）",k)}
 })
 show heading:hd=>context {
   set par(first-line-indent:0pt)
   block(sticky:true,above:10pt,below:6pt,txt(if hd.level==1 {12pt}else{10.5pt},[#if hd.numbering!=none {counter(heading).display(hd.numbering);h(.4em)}#hd.body],f:if hd.level==1 {zh-sans}else if hd.level==2 {zh-kai}else{zh-serif}))
 }
 show footnote.entry:_=>[]
 set footnote.entry(separator:none)
 set table(stroke:none,inset:(x:4pt,y:3pt))
 show table:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
 show table:t=>{
   let head=t.children.at(0,default:none)
   if head!=none and head.func()==table.header and not t.children.any(c=>c.func()==table.hline or c.func()==table.vline) {
      table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.8pt),..head.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.8pt))
   }else{t}
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:h(.5em))
 show figure.caption:set text(font:zh-sans,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 show figure.caption:set align(center)
 {
   set par(first-line-indent:0pt,justify:false)
   line(txt(15pt,meta.title,f:zh-sans),below:8pt,centered:true)
   if named and authors.len()>0 {
     line(txt(10.5pt,authors.map(a=>a.name).join("，")),below:5pt,centered:true)
   }
   optional("摘要：",slots.at("abstract",default:none))
   if meta.keywords_list.len()>0 {optional("关键词：",meta.keywords_list.join("；"))}
   {
     set text(font:latin-serif,lang:"en")
     if has(val("title_en")) {line(txt(14pt,val("title_en"),f:latin-serif,w:"bold"),above:8pt,below:6pt,centered:true)}
     optional("Abstract: ",slots.at("abstract-en",default:none))
     if meta.keywords_en_list.len()>0 {optional("Keywords: ",meta.keywords_en_list.join("; "))}
   }
 }
 v(10pt)
 let seq(i)=if i < 10 {numbering("①",i)}else{str(i)}
 {
   show footnote:n=>context {
     let i=query(selector(<nw-authored-note>).before(here(),inclusive:false)).len()+1
     let b=n.body
     let cited=not other-style and b.func()==link and repr(b.dest).starts-with("<oni-ref-")
     let actual=(body:b,source:if cited {b.dest})
     [#metadata(actual)<nw-authored-note>#super(link(label("nw-note-"+str(i)),seq(i)))]
   }
   slots.body
   if "appendix" in slots {line(strong[附录],above:10pt);slots.appendix}
 }
 context {
   let records=query(<nw-authored-note>)
   if records.len()>0 {
     block(sticky:true,above:12pt,text(font:zh-kai,size:9pt,weight:"bold")[注释])
     set text(font:zh-kai,size:9pt,top-edge:9pt,bottom-edge:0pt)
     set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:true)
     let seen=()
     for (i,r) in records.enumerate() {
       let target=r.value.source
       [#block(width:100%,breakable:true)[#if not other-style and target!=none and target not in seen {[#metadata(none)#target]}#link(r.location(),seq(i+1))#h(.5em)#r.value.body]#label("nw-note-"+str(i+1))]
       if target!=none {seen.push(target)}
     }
   }
 }
  if other-style and slots.bib_entries.len() > 0 {
    parbreak()
    slots.bibliography
  }
}
