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
 let row(k,v)=if has(v) {block(width:100%,above:0pt,below:0pt,{set par(first-line-indent:0pt,leading:6.6pt,spacing:6.6pt);set text(size:9pt,top-edge:9pt,bottom-edge:0pt);[#txt(k,s:10.5pt,f:zh-sans)#v]})}
 show:oni-academic-defaults
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:(left:25mm,right:25mm,top:25mm,bottom:25mm),header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh",hyphenate:false)
 set par(first-line-indent:(amount:21pt,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
 let section(c)=line(txt(c,s:12pt,f:zh-sans),above:10pt,below:5pt,sticky:true)
 let un=authors.map(a=>a.at("affiliation_list",default:())).flatten()
 let keys=un.map(u=>u.name).dedup()
 let names(eng:false)=authors.map(a=>{
   let n=get(a,if eng {"name_en"}else{"name"})
   let indices=a.at("affiliation_list",default:()).map(u=>u.name).dedup().filter(k=>k in keys and (not eng or un.any(u=>u.name==k and has(get(u,"name_en"))))).map(k=>keys.position(x=>x==k)+1)
   if has(n) {[#n#if keys.len()>1 and indices.len()>0 {super(indices.map(str).join(","))}]}
 }).filter(has).join(if eng {", "}else{"，"})
 let addresses(eng:false)=keys.enumerate().map(((i,k))=>{
   let s=if not eng {k}else {un.filter(u=>u.name==k).map(u=>get(u,"name_en")).filter(has).at(0,default:none)}
   if has(s){if keys.len()>1 {[#(i+1). #s]}else{s}}
 }).filter(has).join(if eng {"; "}else{"；"})
 set footnote.entry(separator:none)
 show footnote.entry: _ => none
 set heading(numbering:"一、1.1")
 show heading:hd=>context {
   let d=hd.at("depth",default:1)
   set par(first-line-indent:0pt)
   block(sticky:true,above:if d==1 {10pt}else{6pt},below:4pt,txt([#if hd.numbering!=none {counter(heading).display(hd.numbering);h(.55em)}#hd.body],s:if d==1 {13pt}else{10.5pt},f:if d <= 2 {zh-sans}else{zh-serif}))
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
   line(txt(meta.title,s:18pt,f:zh-sans,w:"bold"),below:7pt,centered:true,sticky:true)
   if has(val("subtitle")) {line(txt([——#val("subtitle")],s:14pt),below:6pt,centered:true)}
   if has(names()) {line(txt(names(),s:11pt),below:3pt,centered:true)}
   if has(addresses()) {line(txt(addresses(),s:9pt),below:7pt,centered:true)}
   row("摘要：",slots.at("abstract",default:none))
   if meta.keywords_list.len()>0 {row("关键词：",meta.keywords_list.join("；"))}
 }

 if named {
   row("作者简介：",val("author_biography"))
   row("基金项目：",val("funding"))
 }
 v(8pt)
 {
   show footnote:n=>context {
     let i=query(selector(<press-circles-authored-note>).before(here(),inclusive:false)).len()+1
     let b=n.body
     let cited=b.func()==link and repr(b.dest).starts-with("<oni-ref-")
     let actual=(body:b,source:if cited {b.dest})
     [#metadata(actual)<press-circles-authored-note>#super(link(label("press-circles-note-"+str(i)),numbering("①",i)))]
   }
   slots.body
   if "acknowledgements" in slots and named {line(txt([致谢],s:12pt,f:zh-sans),above:9pt,below:5pt,sticky:true);slots.acknowledgements}
   if "appendix" in slots {line(txt([附录],s:12pt,f:zh-sans),above:9pt,below:5pt,sticky:true);slots.appendix}
 }
 context {
   let records=query(<press-circles-authored-note>)
   if records.len()>0 {
     set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
     set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
     line(txt([注释],s:12pt,f:zh-sans),above:9pt,below:5pt,sticky:true)
     let seen=()
     for (i,r) in records.enumerate() {
       let target=r.value.source
       [#block(width:100%,breakable:true)[#if target!=none and target not in seen {[#metadata(none)#target]}#link(r.location(),numbering("①",i+1))#h(.5em)#r.value.body]#label("press-circles-note-"+str(i+1))]
       if target!=none {seen.push(target)}
     }
   }
 }
 if (slots.bibliography not in (none,[])) {
   set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
   set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
   line(txt([参考文献],s:12pt,f:zh-sans),above:10pt,below:5pt,sticky:true)
   render-bib((slots.at("bib_manual", default: none)));if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}
 }

 {
   let en-title=val("title_en")
   let ae=slots.at("abstract-en",default:none)
   set par(first-line-indent:0pt,justify:false,leading:5.5pt,spacing:5.5pt)
   set text(font:latin-serif,size:10.5pt,lang:"en",top-edge:10.5pt,bottom-edge:0pt)
   if has(en-title) {line(txt(en-title,s:14pt,f:latin-serif,w:"bold"),above:9pt,below:5pt,sticky:true)}
   if has(ae) {line([#strong[Abstract: ]#ae])}
   let lines=authors.filter(a=>has(get(a,"name_en"))).map(a=>{
     let aff=a.at("affiliation_list",default:()).map(u=>u.name).dedup().map(k=>un.filter(u=>u.name==k).map(u=>get(u,"name_en")).filter(has).at(0,default:none)).filter(has)
     [#a.name_en#if aff.len()>0 {[, #aff.join("; ")]}.]
   })
   let kw=if meta.keywords_en_list.len()>0 {[#strong[Keywords: ]#meta.keywords_en_list.join("; ")]}
   if has(kw) {line(kw,above:3pt,below:3pt,sticky:(lines.len() > 0))}
   for (i,x) in lines.enumerate() {line([#if i==0 {strong[Authors: ]}#x],sticky:(i < lines.len() - 1))}

 }

}
