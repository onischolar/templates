#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show: oni-academic-defaults
 let named=not meta.is_blind
 let a=if named{meta.authors}else{()}
 let p(x)=x!=none and x!="" and x!=[]
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let own(x)=x.affiliation_list.map(v=>v.name).filter(p).dedup()
 let us=a.map(own).flatten().dedup()
 let n(u)=str(us.position(z=>z==u)+1)
 let sz=10.5pt
 let lead=6.5pt
 let bodyfont=zh-serif
 let center-line(x,size:sz,font:bodyfont,weight:"regular",below:10pt)=block(width:100%,sticky:true,below:below,{
  set par(first-line-indent:0pt,justify:false,leading:9pt,spacing:9pt)
  align(center,text(font:font,size:size,top-edge:size,bottom-edge:0pt,weight:weight,x))
 })
 let field(t,v)=if p(v){par([#t#h(.5em)#v])}
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),header:none,footer:context align(center,text(font:latin-serif,size:9pt,counter(page).display("1"))))
 set text(lang:"zh",font:bodyfont,size:sz,top-edge:sz,bottom-edge:0pt)
 set par(leading:lead,spacing:lead,first-line-indent:(amount:2em,all:true),justify:true)
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:32%,stroke:.43pt),clearance:9pt,gap:4pt,indent:0pt)
 show footnote.entry:set text(font:bodyfont,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 set heading(numbering:"1.1")
 show heading:h=>{
  if not (h.level==1 and h.body.func()==text and h.body.text=="引言"){
   set par(first-line-indent:0pt,justify:false)
   let size=if h.level==1{12pt}else{10.5pt}
   block(width:100%,sticky:true,above:12pt,below:6.5pt,text(font:zh-sans,size:size,top-edge:size,bottom-edge:0pt,weight:"bold",h))
  }else{counter(heading).update((0,))}
 }
 set math.equation(numbering:"（1）")
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(.65em)])
 show figure.caption:set align(center)
 show figure.caption:set text(font:bodyfont,size:9pt,top-edge:9pt,bottom-edge:0pt,weight:"bold")
 show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 set table(stroke:none,align:center,inset:(x:3.5pt,y:3pt))
 show table.cell:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show table:t=>{
  let hd=t.children.at(0,default:none)
  if hd!=none and hd.func()==table.header and not t.children.any(c=>c.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.7pt),..hd.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.7pt))
  }else{t}
 }
 center-line(meta.title,size:22pt,font:bodyfont,weight:"bold",below:12pt)
 if a.len()>0{
  let names=a.map(x=>[#x.name#if us.len()>1 and own(x).len()>0{super(own(x).map(n).join(", "))}]).join("，")
  center-line(names,size:10.5pt,below:10pt)
 }
 if us.len()>0{
  let display=us.map(u=>[#if us.len()>1{n(u)+". "}#u]).join("；")
  center-line([（#display）],size:10.5pt,below:15pt)
 }
 if named{
  let note=(if p(f("bio")){[#strong[作者简介：]#f("bio")]},if p(f("corresponding_zh")){[#strong[通讯作者：]#f("corresponding_zh")]},if p(f("funding")){[#strong[基金项目：]#f("funding")]}).filter(p)
  if note.len()>0{
   footnote(numbering:_=>[],note.map(par).join())
   counter(footnote).update(0)
  }
 }
 {
  set par(first-line-indent:0pt,leading:22pt,spacing:22pt,justify:true)
  field(strong[摘要],s("abstract"))
  if meta.keywords_list.len()>0{field(strong[关键词],meta.keywords_list.join("；"))}
 }
 v(17pt)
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
 if p(s("appendix")){
   render-appendix(s("appendix"),heading-style:v=>block(sticky:true,above:12pt,text(font:zh-sans,weight:"bold",v)))
 }
 if named and p(s("acknowledgements")){s("acknowledgements")}
 let disclosure=f(if named{"gai_disclosure"}else{"gai_disclosure_blind"})
 if p(disclosure){
  block(sticky:true,above:13pt,below:7pt,text(font:zh-sans,size:14pt,weight:"bold",[【生成式人工智能（GAI）使用声明】]))
  for para in disclosure.split("\n").filter(p){par(para)}
 }
 if slots.bibliography not in (none,[],[ ]){
  block(sticky:true,above:14pt,below:7pt,text(font:bodyfont,size:9pt,top-edge:9pt,bottom-edge:0pt,weight:"bold",[参考文献]))
  set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  {slots.at("bib_manual", default: none);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:16pt,leading:7.2pt,entry-spacing:7.2pt)}}
 }
 if p(f("title_en")) or p(s("abstract-en")) or meta.keywords_en_list.len()>0{
  v(18pt)
  set text(font:latin-serif,lang:"en")
  if p(f("title_en")){center-line(f("title_en"),size:18pt,font:latin-serif,weight:"bold",below:12pt)}
  set par(first-line-indent:0pt,leading:16pt,spacing:16pt)
  if p(s("abstract-en")){block(width:100%,sticky:meta.keywords_en_list.len()>0,breakable:true,below:16pt,field(strong[Abstract],s("abstract-en")))}
  if meta.keywords_en_list.len()>0{field(strong[Keywords],meta.keywords_en_list.join("; "))}
 }
}
