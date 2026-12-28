#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let named=not meta.is_blind
 let au=if named {meta.authors}else{()}
 let get(o,k)={let x=o.at(k,default:"");if x==none {""}else{x}}
 let val(k)=get(meta,k)
 let has(x)=x!=none and x!="" and x!=[]
 let aff(a)=a.at("affiliation_list",default:()).filter(u=>has(get(u,"name")))
 let rec=au.map(aff).flatten()
 let units=rec.map(u=>u.name).dedup()
 let own(a)=aff(a).map(u=>u.name).dedup()
 let no(u)=units.position(n=>n==u)+1
 let en(u)={let s=rec.find(r=>r.name==u and has(get(r,"name_en")));if s==none {""}else{s.name_en}}
 let tx(s,x,font:zh-serif,weight:"regular")=text(font:font,size:s,weight:weight,top-edge:s,bottom-edge:0pt,x)
 let centerline(x,above:0pt,below:0pt)=block(width:100%,sticky:true,above:above,below:below,align(center,x))
 let byline(english:false)={
   let k=if english {"name_en"}else{"name"}
   let f=if english {latin-serif}else{zh-serif}
   let current=au.filter(a=>has(get(a,k)))
   let known=current.map(own).flatten().dedup()
   if current.len()>0 {
    let names=current.map(a=>{
     let ids=own(a).filter(u=>not english or has(en(u))).map(u=>str(no(u)))
     let signs=if units.len()>1 {ids.join(",")}else{""}
     [#get(a,k)#if signs!="" {super(size:.65em,typographic:false,signs)}]
    })
    centerline(tx(10.5pt,names.join(if english {", "}else{"，"}),font:f,weight:if english {"regular"}else{"bold"}),below:4pt)
    let rows=units.filter(u=>u in known and (not english or has(en(u)))).map(u=>[#if units.len()>1 {str(no(u));[. ]}#if english {en(u)}else{u}])
    if rows.len()>0 {centerline(tx(if english {9pt}else{10.5pt},if english {[(#rows.join("; "))]}else{[（#rows.join("；")）]},font:f),below:7pt)}
   }
 }
 let row(k,v,english:false,size:10.5pt,below:0pt,indent:0pt,inset:0pt,head:zh-sans)=if has(v) {
   let pitch=if english {14pt}else{15pt}
   set par(first-line-indent:(amount:indent,all:true),leading:pitch - size,spacing:pitch - size)
   block(width:100%,above:0pt,below:below,breakable:true,inset:(x:inset),tx(size,[#text(font:head,weight:"bold",k)#v],font:if english {latin-serif}else{zh-serif}))
 }
 show:oni-academic-defaults
 set document(title:meta.title,author:au.map(a=>a.name))
 set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),header:none,footer-descent:40%,footer:context align(center,text(font:latin-serif,size:9pt,counter(page).display("1"))))
 set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,hyphenate:false)
 set par(justify:true,first-line-indent:(amount:21pt,all:true),leading:6.5pt,spacing:6.5pt)
 set heading(numbering:(..ns)=>{
   let l=ns.pos()
   if l.len()==1 {numbering("一、",l.last())}
   else if l.len()==2 {numbering("（一）",l.last())}
   else if l.len()==3 {numbering("1.",l.last())}
   else {numbering("(1)",l.last())}
 })
 show heading:it=>context {
   let d=it.at("depth",default:1)
   let b=[#counter(heading).display(it.numbering)#it.body]
   if d>=3 {
     if d==3 {text(font:zh-sans,weight:"bold",b)}else{b}
     h(.5em)
   }
   else {
     set par(first-line-indent:0pt)
     block(sticky:true,above:if d==1 {12pt}else{7.8pt},below:if d==1 {8pt}else{7.8pt},width:100%,{
       let q=tx(if d==1 {14pt}else{12pt},b,font:zh-sans,weight:"bold")
       if d==1 {align(center,q)}else{[#h(21pt)#q]}
     })
   }
 }
 set footnote(numbering:"1")
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 let isn(n)=n.numbering!=none and numbering(n.numbering,1)==[]
 show footnote.entry:n=>if isn(n.note) {n.note.body}else{n}
 show raw:set text(font:mono-stack,size:.9em)
 show raw.where(block:true):set par(first-line-indent:0pt,justify:false,leading:.45em)
 show raw.where(block:true):oni-raw-block
 set math.equation(numbering:"(1)")
 set table(stroke:none,inset:(x:4pt,y:2pt))
 show table:set text(font:zh-kai,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 show table:t=>{
  let hd=t.children.at(0,default:none)
  if hd!=none and hd.func()==table.header and not t.children.any(c=>c.func()==table.hline or c.func()==table.vline) {
   table(columns:t.columns,align:t.at("align",default:auto),table.header(table.hline(stroke:.75pt),..hd.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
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
 show figure.where(kind:table):set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 set figure.caption(separator:h(.5em))
 show figure.caption:set align(center)
 show figure.caption:set text(font:zh-sans,size:9pt,weight:"bold",top-edge:9pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 let section(k)=block(sticky:true,above:9pt,below:4.5pt,tx(12pt,k,font:zh-sans))
 {
   set par(first-line-indent:0pt)
   centerline(tx(18pt,meta.title,font:zh-sans),below:9pt)
   byline()
   if named {
    if has(val("funding")) or has(val("author_biography")) {
      block(height:0pt,above:0pt,below:0pt,footnote(numbering:_=>[],{
       row([基金项目：],val("funding"),size:9pt,below:2pt)
       row([作者简介：],val("author_biography"),size:9pt,below:0pt)
      }))
      counter(footnote).update(0)
    }
   }
   row([摘　要：],slots.at("abstract",default:none),indent:21pt,inset:18pt)
   if meta.keywords_list.len()>0 {row([关键词：],meta.keywords_list.join("；"),indent:42pt)}
   let codes=(("中图分类号：","classification_code"),("文献标志码：","document_code"),("文章编号：","article_code"))
    .filter(((_,k))=>has(val(k))).map(((s,k))=>[#strong(s)#val(k)])
   if codes.len()>0 {row([],codes.join(h(1em)),indent:42pt)}
   if has(val("title_en")) {centerline(tx(10.5pt,val("title_en"),font:latin-serif,weight:"bold"),above:8pt,below:6pt)}
   byline(english:true)
   row([Abstract: ],slots.at("abstract-en",default:none),english:true,size:9pt,indent:15.5pt,head:latin-serif)
   if meta.keywords_en_list.len()>0 {row([Key words: ],meta.keywords_en_list.join("; "),english:true,size:9pt,indent:15.5pt,head:latin-serif)}
 }
 oni-run-in-headings(slots.body, levels: (3, 4, 5, 6))
 if named and "acknowledgements" in slots {section[致谢];slots.acknowledgements}
 if (slots.bibliography not in (none,[])) {
   block(sticky:true,above:9pt,below:4.5pt,tx(10.5pt,[参考文献：],font:zh-sans,weight:"bold"))
   set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
   render-bib(slots.at("bib_manual", default: none), leading: 6pt, entry-spacing: 6pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:6pt,entry-spacing:6pt)}
 }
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
   render-appendix(slots.appendix,heading-style:section,flow:x=>oni-run-in-headings(x,levels:(3, 4, 5, 6)))
 }
}
