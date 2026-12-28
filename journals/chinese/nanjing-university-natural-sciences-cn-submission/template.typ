#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let named=not meta.is_blind
 let authors=if named {meta.authors}else{()}
 let get(d,k)=d.at(k,default:none)
 let val(k)=get(meta,k)
 let has(x)=x!=none and x!="" and x!=[]
 let line(c,above:0pt,below:0pt,centered:false,sticky:false)=block(width:100%,above:above,below:below,breakable:true,sticky:sticky,if centered {align(center,c)}else{c})
 let txt(c,s:10.5pt,f:zh-serif,w:"regular")=text(font:f,size:s,top-edge:s,bottom-edge:0pt,weight:w,c)
 let row(k,v)=if has(v) {block(width:100%,above:0pt,below:0pt,{set par(first-line-indent:(amount:21pt,all:true),leading:5.25pt,spacing:5.25pt);set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt);[#k#v]})}
 show:oni-academic-defaults
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:(left:59.55pt,right:59.55pt,top:70.9pt,bottom:42.55pt),header:none,footer-descent:40%,footer:context {align(center,text(font:latin-serif,size:9pt,counter(page).display("1")))},numbering:none)
 set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh",hyphenate:false)
 set par(first-line-indent:(amount:21pt,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
 let units=authors.map(a=>a.at("affiliation_list",default:())).flatten()
 let unit-names=units.map(u=>get(u,"name")).filter(has).dedup()
 let indices(a)=a.at("affiliation_list",default:()).map(u=>get(u,"name")).filter(k=>k in unit-names).dedup().map(k=>unit-names.position(x=>x==k)+1)
 let tag(i)=str(i)
 let mark(a)={let ids=if unit-names.len()>1 {indices(a).map(tag).join(",")}else{""};let corr=a.at("corresponding",default:false);if ids!="" or corr {super(text(if corr {ids + "*"}else{ids},size:9.45pt))}}
 let author-en=authors.filter(a=>has(get(a,"name_en")))
 let units-cn=unit-names.enumerate().map(((i,n))=>if unit-names.len()>1 {[#tag(i + 1).#n]}else{n})
 let units-eng=unit-names.enumerate().map(((i,n))=>{
    let e=units.filter(u=>get(u,"name")==n).map(u=>get(u,"name_en")).filter(has).at(0,default:none)
    if not has(e) {none}else if unit-names.len()>1 {[#tag(i + 1).#e]}else{e}
 }).filter(has)
 let notes=if not named {()}else{
   let f=val("funding")
   let e=val("corresponding_email")
   (if has(f) {[基金项目：#f]}else{none},if has(e) {[\*通信联系人，E-mail：#e]}else{none}).filter(has)
 }
 let pn(n)=n.numbering!=none and numbering(n.numbering,1)==[]
 show footnote.entry:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 show footnote.entry:n=>if pn(n.note) {n.note.body}else{n}
 set heading(numbering:"1.1")
 show heading:hd=>context {
   let d=hd.at("depth",default:1)
   set par(first-line-indent:0pt)
   let intro=d==1 and counter(heading).get().at(0,default:0)==1 and hd.body==[引言]
   if intro {counter(heading).update(0)}
   else {
     let t=txt([#if hd.numbering!=none {counter(heading).display(hd.numbering);h(.55em)}#hd.body],s:if d==1 {12pt}else{10.5pt})
     block(sticky:true,above:if d==1 {10pt}else{6pt},below:4.5pt,t)
   }
 }
 set math.equation(numbering:"(1)",number-align:right)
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
 show figure.where(kind:table): f => {
   if f.caption != none { block(width:100%,sticky:true,below:f.gap,align(center,f.caption)) }
   set align(center)
   show block:set block(breakable:true)
   f.body
 }
 set figure.caption(separator:h(.5em))
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 show figure.caption:set align(center)
 show figure.caption:set text(size:9pt,font:zh-serif,top-edge:9pt,bottom-edge:0pt)
 show table:set text(size:9pt,font:zh-serif,top-edge:9pt,bottom-edge:0pt)
 {
   set par(first-line-indent:0pt,justify:false)
   line(txt([#meta.title#if notes.len()>0 {footnote(numbering:_=>[],notes.join(linebreak()));counter(footnote).update(n=>calc.max(0,n - 1))}],s:14pt,w:"bold"),below:6pt,centered:true)
   if authors.len()>0 {
     line(txt(authors.map(a=>[#a.name#mark(a)]).join("，"),s:10.5pt),below:5pt,centered:true)
     if unit-names.len()>0 {line(txt([（#units-cn.join("；")）]),below:7pt,centered:true)}
   }
   row("摘  要：",slots.at("abstract",default:none))
   if meta.keywords_list.len()>0 {row("关键词：",meta.keywords_list.join("，"))}
   let cls=val("classification")
   let code=val("document_code")
   let fields=(if has(cls) {[中图分类号：#cls]}else{none},if has(code) {[#strong[文献标识码：]#code]}else{none}).filter(has)
   if fields.len()>0 {line(fields.join(h(4em)),above:4pt)}
 }
 {
     set par(first-line-indent:0pt,justify:false)
     set text(font:latin-serif,lang:"en",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
     if has(val("title_en")) {line(txt(val("title_en"),s:14pt,f:latin-serif),above:10pt,below:6pt,centered:true)}
     if author-en.len()>0 {line(txt(author-en.map(a=>[#a.name_en#mark(a)]).join(", "),s:10.5pt,f:latin-serif),below:6pt,centered:true)}
     if units-eng.len()>0 {line(txt([(#units-eng.join("; "))],s:10.5pt,f:latin-serif),below:6pt,centered:true)}
     if has(slots.at("abstract-en",default:none)) {line([#txt([Abstract: ],s:10.5pt,f:latin-serif)#slots.at("abstract-en")])}
     if meta.keywords_en_list.len()>0 {line([#txt([Key words: ],s:10.5pt,f:latin-serif)#meta.keywords_en_list.join(", ")],above:5.25pt)}
 }
 v(9pt)
 slots.body
 let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
   counter(heading).update(0)
   set heading(supplement: lab, numbering: (..args) => {
     let ns = args.pos()
     if ns.len() == 1 { lab + " " + numbering("A", ns.first()) }
     else { numbering("A.1", ..ns) }
   })
   show heading.where(level: 1): h => if heading-style == none { h } else { context {
     let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
     heading-style(if n == [] { h.body } else { [#n #h.body] })
   }}
   let nodes = doc.fields().at("children", default: (doc,))
   let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
   let part(content, letter) = {
     for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
     counter(math.equation).update(0)
     let num(n) = letter + str(n)
     show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
     show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
     flow(content)
   }
   if cuts.len() == 0 {
     heading(numbering: none)[#lab A]
     counter(heading).update((1,))
     part(doc, "A")
   } else {
     for (i, start) in cuts.enumerate() {
       let stop = cuts.at(i + 1, default: nodes.len())
       nodes.at(start)
       let prefix = if i == 0 { nodes.slice(0, start) } else { () }
       part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
     }
   }
 }
 if "appendix" in slots {
   render-appendix(slots.appendix,heading-style:v=>line(txt(v,s:12pt,f:zh-sans),above:10pt,below:5pt,sticky:true))
 }
 if named and has(slots.at("acknowledgements",default:none)) {
   line(txt([致  谢],w:"bold"),above:9pt,below:4pt,sticky:true)
   slots.acknowledgements
 }
 if (slots.bibliography not in (none,[])) {
   set par(first-line-indent:0pt,justify:false,leading:5.25pt,spacing:5.25pt)
   set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
   line(txt([参考文献],s:10.5pt,w:"bold"),above:11pt,below:6pt,sticky:true)
   render-bib(slots.at("bib_manual",default:none));if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}
 }
}