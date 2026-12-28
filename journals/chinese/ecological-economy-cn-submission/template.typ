#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  // Preserve any note supplied in the abstract as a parenthetical note;
  // the spanning abstract cannot retain a page-bottom footnote.
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }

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
 set heading(numbering:(..ns)=>{
   let n=ns.pos()
   if n.len()<=3 {numbering("1.1.1",..n)}else {numbering("（1）",n.last())}
 })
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
 show figure.where(kind:table):f=>{
   let t=if f.body.func()==table{f.body}else if f.body.func()==[].func(){f.body.children.find(x=>x.func()==table)}else{none}
   if t!=none and t.children.len()<=1+t.columns.len()*3{f}else{
     block(width:100%,breakable:true,{
       if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
       show block:set block(breakable:true)
       f.body
     })
   }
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
 {
   let en-title=val("title_en")
   let ae=slots.at("abstract-en",default:none)
   set par(first-line-indent:0pt,justify:false,leading:5.5pt,spacing:5.5pt)
   set text(font:latin-serif,size:9pt,lang:"en",top-edge:9pt,bottom-edge:0pt)
   if has(en-title) {line(txt(en-title,s:14pt,f:latin-serif,w:"bold"),above:7pt,below:5pt,centered:true,sticky:true)}
   if has(names(eng:true)) {line(names(eng:true),below:3pt,centered:true,sticky:true)}
   if has(addresses(eng:true)) {line(addresses(eng:true),below:5pt,centered:true,sticky:true)}
   if has(ae) {line([#strong[Abstract: ]#ae])}
   if meta.keywords_en_list.len()>0 {line([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],above:3pt)}
 }
 if named {
   row("作者简介：",val("author_biography"))
   row("基金项目：",val("funding"))
 }
 v(8pt)
 {
   show footnote:n=>context {
     let i=query(selector(<eco-authored-note>).before(here(),inclusive:false)).len()+1
     let b=n.body
     let cited=b.func()==link and repr(b.dest).starts-with("<oni-ref-")
     let actual=(body:b,source:if cited {b.dest})
     [#metadata(actual)<eco-authored-note>#super(link(label("eco-note-"+str(i)),numbering("①",i)))]
   }
   slots.body
   if "acknowledgements" in slots and named {line(txt([致谢],s:12pt,f:zh-sans),above:9pt,below:5pt,sticky:true);slots.acknowledgements}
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
     render-appendix(slots.appendix,heading-style:v=>line(txt(v,s:12pt,f:zh-sans),above:9pt,below:5pt,sticky:true))
   }
 }
 context {
   let records=query(<eco-authored-note>)
   if records.len()>0 {
     set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
     set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
     line(txt([注释],s:12pt,f:zh-sans),above:9pt,below:5pt,sticky:true)
     let seen=()
     for (i,r) in records.enumerate() {
       let target=r.value.source
       [#block(width:100%,breakable:true)[#if target!=none and target not in seen {[#metadata(none)#target]}#link(r.location(),numbering("①",i+1))#h(.5em)#r.value.body]#label("eco-note-"+str(i+1))]
       if target!=none {seen.push(target)}
     }
   }
 }
 if slots.bibliography not in (none,[],[ ]) {
   set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
   set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
   line(txt([参考文献],s:12pt,f:zh-sans),above:10pt,below:5pt,sticky:true)
   {(slots.at("bib_manual", default: none));if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}}
 }

}
