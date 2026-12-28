#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let p(v)=v!=none and v!="" and v!=[]
 let z=10.29pt
 let g=5.49pt
 let ser=(..latin-serif,..zh-serif)
 let face(t,x,font:ser,w:"regular")=text(font:font,size:x,top-edge:x,bottom-edge:0pt,weight:w,t)
 let center-line(t,x,font:ser,above:0pt,below:0pt,w:"regular")=block(width:100%,sticky:true,above:above,below:below,{
  set par(first-line-indent:0pt,leading:5.7pt,spacing:5.7pt,justify:false)
  align(center,face(t,x,font:font,w:w))
 })
 let units(x)=x.affiliation_list.map(v=>v.name).filter(p).dedup()
 let raw=a.map(x=>x.affiliation_list).flatten()
 let all=raw.map(x=>x.name).filter(p).dedup()
 let index(u)=str(all.position(x=>x==u)+1)
 let translation(u)={
  let hit=raw.find(x=>x.name==u and p(x.at("name_en",default:none)))
  if hit!=none{hit.name_en}
 }
 let authors(en:false)={
  let aus=if en{a.filter(x=>p(x.at("name_en",default:none)))}else{a}
  let used=aus.map(units).flatten().dedup()
  let shown=if en{all.filter(u=>p(translation(u)) and u in used)}else{all}
  if aus.len()>0{
   let names=aus.map(x=>{
    let nums=if all.len()>1{units(x).filter(u=>u in shown).map(index).join(",")}else{""}
    [#if en{x.name_en}else{x.name}#if p(nums){super(nums)}]
   }).join(if en{", "}else{"，"})
   center-line(names,if en{10.29pt}else{13.68pt},font:if en{latin-serif}else{zh-kai},below:8pt)
  }
  if shown.len()>0{
   let group=shown.map(u=>[#if all.len()>1{index(u)+". "}#if en{translation(u)}else{u}]).join(if en{[; ]}else{[；]})
   center-line([( #group )],8.83pt,font:if en{latin-serif}else{zh-kai},below:10pt)
  }
 }
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(width:595.2pt,height:807.72pt,margin:(inside:62.4pt,outside:79.4pt,top:79.4pt,bottom:67pt),binding:left,header:counter(footnote).update(0),footer:none,numbering:none)
 set text(font:ser,size:z,top-edge:z,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:21pt,all:true),leading:g,spacing:g,justify:true)
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:24%,stroke:.42pt),clearance:7pt,gap:5.3pt,indent:0pt)
 show footnote.entry:set text(font:ser,size:7.76pt,top-edge:7.76pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4.38pt,spacing:4.38pt)
 let lv=("一、","（一）","1.","（1）")
 set heading(numbering:(..r)=>numbering(lv.at(calc.min(r.pos().len()-1,3)),r.pos().last()))
 show heading:x=>context{
  let n=if x.numbering!=none{counter(heading).display(x.numbering)}else{[]}
  if x.level==1{center-line([#n#x.body],11.84pt,font:zh-sans,above:13pt,below:8pt,w:"bold")}
  else{block(width:100%,sticky:true,above:6pt,below:5pt,pad(left:21pt,face([#n#x.body],z,font:if x.level==2{zh-sans}else{ser},w:if x.level==2{"bold"}else{"regular"})))}
 }
 set math.equation(numbering:"（1）")
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(.7em)])
 show figure.caption:set align(center)
 show figure.caption:set text(font:zh-sans,size:8.83pt,top-edge:8.83pt,bottom-edge:0pt,weight:"bold")
 show figure.caption:set par(first-line-indent:0pt,leading:4.8pt,spacing:4.8pt)
 show figure.caption.where(position:top):set block(sticky:true)
 set table(align:center,stroke:none,inset:(x:3pt,y:2.8pt))
 show table.cell:set text(font:ser,size:7.76pt,top-edge:7.76pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:4.38pt,spacing:4.38pt,justify:false)
 show table:t=>{
  let hd=t.children.at(0,default:none)
  if hd!=none and hd.func()==table.header and not t.children.any(x=>x.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..hd.children,table.hline(stroke:.42pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 let item(label,v,en:false)=if p(v){
  block(width:100%,above:2pt,below:4pt,pad(x:21pt,{
   set par(first-line-indent:0pt,leading:if en{4.36pt}else{5.67pt},spacing:if en{4.36pt}else{5.67pt},justify:true)
   par([#face(label,8.83pt,font:if en{latin-serif}else{zh-sans},w:"bold")#h(.4em)#face(v,if en{z}else{8.83pt},font:if en{latin-serif}else{zh-fangsong})])
  }))
 }
 v(7pt)
 center-line(meta.title,25.81pt,font:zh-sans,below:14pt,w:"bold")
 authors()
 if p(s("abstract")){item([摘 要：],s("abstract"))}
 if meta.keywords_list.len()>0{item([关键词：],meta.keywords_list.join("；"))}
 if not meta.is_blind{
  let lower=((([基金项目：]),f("funding")),(([作者简介：]),f("author_profile")),(([联系方式：]),f("contact")))
  let notes=lower.filter(x=>p(x.last())).map(x=>[ #strong(x.first())#x.last() ])
  if notes.len()>0{
   footnote(numbering:_=>[],notes.join(linebreak()))
   counter(footnote).update(0)
  }
 }
 v(7pt)
 s("body")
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
   render-appendix(s("appendix"),heading-style:v=>center-line(v,11.84pt,font:zh-sans,above:9pt,below:5pt,w:"bold"))
 }
 if not meta.is_blind and p(s("acknowledgements")){s("acknowledgements")}
 if (slots.at("bibliography",default:none) not in (none,[],[ ])){
  center-line([参考文献],10.29pt,font:zh-sans,above:10pt,below:6pt,w:"bold")
  set text(size:7.76pt,top-edge:7.76pt,bottom-edge:0pt)
  ({render-bib(slots.at("bib_manual", default: none), leading:4.38pt, entry-spacing:4.38pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"flush",entries:slots.bib_entries,leading:4.38pt,entry-spacing:4.38pt)}})
 }
 if p(f("title_en")) or p(s("abstract-en")) or meta.keywords_en_list.len()>0{
  if p(f("title_en")){center-line(f("title_en"),13.68pt,font:latin-serif,above:12pt,below:10pt,w:"bold")}
  authors(en:true)
  if p(s("abstract-en")){item([Abstract: ],s("abstract-en"),en:true)}
  if meta.keywords_en_list.len()>0{item([Key words: ],meta.keywords_en_list.join("; "),en:true)}
 }
}
